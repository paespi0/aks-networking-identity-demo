#!/bin/bash
# 02_workload_identity_setup.sh
# Configures workload identity for AKS cluster

set -euo pipefail

# Source utilities and environment
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/utils.sh"

# Prerequisites check
log_info "Checking prerequisites..."
check_prerequisites

# Try to source environment file
ENV_FILE="${SCRIPT_DIR}/../env/.env"
if [[ -f "$ENV_FILE" ]]; then
    log_info "Loading environment variables from .env file"
    set -a
    source "$ENV_FILE"
    set +a
else
    log_warning ".env file not found at $ENV_FILE"
fi

# Interactive prompts for missing variables
if [[ -z "${AZURE_RESOURCE_GROUP:-}" ]]; then
    read -p "Enter Resource Group name: " AZURE_RESOURCE_GROUP
    [[ -z "$AZURE_RESOURCE_GROUP" ]] && error_exit "Resource Group name is required"
fi

if [[ -z "${AZURE_LOCATION:-}" ]]; then
    read -p "Enter Azure Location (e.g., eastus): " AZURE_LOCATION
    [[ -z "$AZURE_LOCATION" ]] && error_exit "Azure Location is required"
fi

if [[ -z "${AKS_CLUSTER_NAME:-}" ]]; then
    read -p "Enter AKS Cluster name: " AKS_CLUSTER_NAME
    [[ -z "$AKS_CLUSTER_NAME" ]] && error_exit "AKS Cluster name is required"
fi

# Script variables
RESOURCE_GROUP="$AZURE_RESOURCE_GROUP"
LOCATION="$AZURE_LOCATION"
CLUSTER_NAME="$AKS_CLUSTER_NAME"
IDENTITY_NAME="mi-aks-workload"
SERVICE_ACCOUNT_NAME="wi-sa"
SERVICE_ACCOUNT_NAMESPACE="demo"
KEY_VAULT_NAME="kv-aks-demo-$(generate_random_suffix)"

log_info "Starting workload identity setup..."
log_info "Resource Group: $RESOURCE_GROUP"
log_info "Cluster: $CLUSTER_NAME"
log_info "Identity: $IDENTITY_NAME"
log_info "Key Vault: $KEY_VAULT_NAME"

# Verify cluster has workload identity enabled
log_info "Verifying workload identity is enabled on cluster..."
if ! az aks show --resource-group "$RESOURCE_GROUP" --name "$CLUSTER_NAME" --query 'securityProfile.workloadIdentity.enabled' -o tsv | grep -q "true"; then
    error_exit "Workload identity is not enabled on cluster $CLUSTER_NAME"
fi
log_success "Workload identity is enabled on cluster"

# Create user-assigned managed identity (UAI)
# Reference: https://learn.microsoft.com/en-us/azure/aks/workload-identity-overview
log_info "Creating user-assigned managed identity: $IDENTITY_NAME"
if ! az identity show --name "$IDENTITY_NAME" --resource-group "$RESOURCE_GROUP" >/dev/null 2>&1; then
    az identity create \
        --name "$IDENTITY_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --location "$LOCATION" \
        --output table
    log_success "Managed identity created"
else
    log_info "Managed identity already exists"
fi

# Capture clientId and principalId
log_info "Getting managed identity details..."
UAI_CLIENT_ID=$(az identity show --name "$IDENTITY_NAME" --resource-group "$RESOURCE_GROUP" --query 'clientId' -o tsv)
UAI_PRINCIPAL_ID=$(az identity show --name "$IDENTITY_NAME" --resource-group "$RESOURCE_GROUP" --query 'principalId' -o tsv)

log_info "UAI Client ID: $UAI_CLIENT_ID"
log_info "UAI Principal ID: $UAI_PRINCIPAL_ID"

# Create Key Vault
log_info "Creating Key Vault: $KEY_VAULT_NAME"
if ! az keyvault show --name "$KEY_VAULT_NAME" >/dev/null 2>&1; then
    az keyvault create \
        --name "$KEY_VAULT_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --location "$LOCATION" \
        --enable-rbac-authorization false \
        --output table
    log_success "Key Vault created"
else
    log_info "Key Vault already exists"
fi

# Set demo secret in Key Vault
log_info "Setting demo secret in Key Vault..."
az keyvault secret set \
    --vault-name "$KEY_VAULT_NAME" \
    --name "demo-secret" \
    --value "Hello from Azure Key Vault via Workload Identity! $(date)" \
    --output table

# Set Key Vault access policy for UAI
log_info "Setting Key Vault access policy for managed identity..."
az keyvault set-policy \
    --name "$KEY_VAULT_NAME" \
    --object-id "$UAI_PRINCIPAL_ID" \
    --secret-permissions get list \
    --output table

log_success "Key Vault access policy configured"

# Query AKS for OIDC issuer URL
# Reference: https://learn.microsoft.com/en-us/azure/aks/workload-identity-deploy-cluster
log_info "Getting OIDC issuer URL from AKS cluster..."
ISSUER_URL=$(az aks show --resource-group "$RESOURCE_GROUP" --name "$CLUSTER_NAME" --query 'oidcIssuerProfile.issuerUrl' -o tsv)

if [[ -z "$ISSUER_URL" || "$ISSUER_URL" == "null" ]]; then
    error_exit "OIDC issuer is not enabled on cluster $CLUSTER_NAME"
fi

log_info "OIDC Issuer URL: $ISSUER_URL"

# Create federated credential on UAI
# This establishes trust between Azure AD and the Kubernetes service account
# Reference: https://learn.microsoft.com/en-us/azure/active-directory/develop/workload-identity-federation
log_info "Creating federated credential..."
FED_CRED_NAME="aks-federated-credential"
SUBJECT="system:serviceaccount:$SERVICE_ACCOUNT_NAMESPACE:$SERVICE_ACCOUNT_NAME"

if ! az identity federated-credential show --name "$FED_CRED_NAME" --identity-name "$IDENTITY_NAME" --resource-group "$RESOURCE_GROUP" >/dev/null 2>&1; then
    az identity federated-credential create \
        --name "$FED_CRED_NAME" \
        --identity-name "$IDENTITY_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --issuer "$ISSUER_URL" \
        --subject "$SUBJECT" \
        --output table
    log_success "Federated credential created"
else
    log_info "Federated credential already exists"
fi

# Update Kubernetes manifests with actual values
log_info "Updating Kubernetes manifests with UAI client ID..."

# Update service account manifest
sed -i "s/PLACEHOLDER_CLIENT_ID/$UAI_CLIENT_ID/g" "${SCRIPT_DIR}/../k8s/sa_workload_identity.yaml"
sed -i "s/PLACEHOLDER_TENANT_ID/$(az account show --query tenantId -o tsv)/g" "${SCRIPT_DIR}/../k8s/sa_workload_identity.yaml"

# Update pod manifest  
sed -i "s/PLACEHOLDER_KEY_VAULT_NAME/$KEY_VAULT_NAME/g" "${SCRIPT_DIR}/../k8s/pod_kv_reader.yaml"
sed -i "s/PLACEHOLDER_CLIENT_ID/$UAI_CLIENT_ID/g" "${SCRIPT_DIR}/../k8s/pod_kv_reader.yaml"
sed -i "s/PLACEHOLDER_TENANT_ID/$(az account show --query tenantId -o tsv)/g" "${SCRIPT_DIR}/../k8s/pod_kv_reader.yaml"
sed -i "s/PLACEHOLDER_SUBSCRIPTION_ID/$(az account show --query id -o tsv)/g" "${SCRIPT_DIR}/../k8s/pod_kv_reader.yaml"

# Apply Kubernetes manifests
log_info "Applying Kubernetes manifests..."
kubectl apply -f "${SCRIPT_DIR}/../k8s/ns_demo.yaml"
kubectl apply -f "${SCRIPT_DIR}/../k8s/sa_workload_identity.yaml"
kubectl apply -f "${SCRIPT_DIR}/../k8s/pod_kv_reader.yaml"

# Wait for pod to be ready
log_info "Waiting for Key Vault reader pod to start..."
kubectl wait --for=condition=ready pod/kv-reader-pod -n demo --timeout=120s

# Give it a moment to execute and log
sleep 10

log_success "🎯 Workload Identity Setup Complete!"
echo "=========================================="
log_info "Managed Identity: $IDENTITY_NAME"
log_info "Client ID: $UAI_CLIENT_ID"
log_info "Service Account: $SERVICE_ACCOUNT_NAMESPACE/$SERVICE_ACCOUNT_NAME"
log_info "Key Vault: $KEY_VAULT_NAME"
log_info "OIDC Issuer: $ISSUER_URL"
echo ""

# Print pod logs with highlight for screenshot
echo "📸 SCREENSHOT THIS: Key Vault secret retrieval via Workload Identity"
echo "Command: kubectl logs kv-reader-pod -n demo --tail=10"
echo "Expected: Secret value should be visible in logs"
echo "----------------------------------------"
kubectl logs kv-reader-pod -n demo --tail=10
echo "----------------------------------------"
echo ""

log_info "Additional verification commands:"
echo "  kubectl describe pod kv-reader-pod -n demo    # Pod details and events"
echo "  kubectl get serviceaccount wi-sa -n demo -o yaml   # Service account config"
echo "  az identity federated-credential list --identity-name $IDENTITY_NAME --resource-group $RESOURCE_GROUP"
echo ""

log_success "Workload identity is ready for demo workload deployment!"
log_info "Next step: Run 'kubectl apply -f k8s/' to deploy additional workloads"