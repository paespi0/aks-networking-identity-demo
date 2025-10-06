#!/bin/bash
# 01_create_overlay_cluster.sh
# Creates an AKS cluster with Azure CNI Overlay networking

set -euo pipefail

# Source utilities and environment
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source "${SCRIPT_DIR}/utils.sh"

# Prerequisites check - fail fast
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

if [[ -z "${AKS_POD_CIDR:-}" ]]; then
    read -p "Enter Pod CIDR [10.244.0.0/16]: " AKS_POD_CIDR
    AKS_POD_CIDR="${AKS_POD_CIDR:-10.244.0.0/16}"
fi

# Script variables
RESOURCE_GROUP="$AZURE_RESOURCE_GROUP"
LOCATION="$AZURE_LOCATION"
CLUSTER_NAME="$AKS_CLUSTER_NAME"
POD_CIDR="$AKS_POD_CIDR"

log_info "Starting AKS overlay cluster creation..."
log_info "Resource Group: $RESOURCE_GROUP"
log_info "Location: $LOCATION"
log_info "Cluster: $CLUSTER_NAME"
log_info "Pod CIDR: $POD_CIDR"

# Create resource group
log_info "Creating resource group: $RESOURCE_GROUP"
if ! az group show --name "$RESOURCE_GROUP" >/dev/null 2>&1; then
    az group create \
        --name "$RESOURCE_GROUP" \
        --location "$LOCATION" \
        --output table
    log_success "Resource group created"
else
    log_info "Resource group already exists"
fi

# Set default values for cluster configuration
NODE_COUNT="${AKS_NODE_COUNT:-2}"
NODE_SIZE="${AKS_NODE_SIZE:-Standard_D2s_v6}"

# Create AKS cluster with overlay networking
# Reference: https://learn.microsoft.com/en-us/azure/aks/azure-cni-overlay
log_info "Creating AKS cluster with Azure CNI Overlay networking..."
log_info "Node Size: $NODE_SIZE"
log_info "Node Count: $NODE_COUNT"
az aks create \
    --resource-group "$RESOURCE_GROUP" \
    --name "$CLUSTER_NAME" \
    --location "$LOCATION" \
    --network-plugin azure \
    --network-plugin-mode overlay \
    --pod-cidr "$POD_CIDR" \
    --network-dataplane cilium \
    --enable-oidc-issuer \
    --enable-workload-identity \
    --node-count "$NODE_COUNT" \
    --node-vm-size "$NODE_SIZE" \
    --generate-ssh-keys \
    --output table

# Azure CNI Overlay provides better IP address utilization by using an overlay network
# Cilium dataplane offers advanced networking features and better performance
# Reference: https://learn.microsoft.com/en-us/azure/aks/azure-cni-overlay#when-to-use-azure-cni-overlay
# Reference: https://learn.microsoft.com/en-us/azure/aks/azure-cni-powered-by-cilium

log_success "AKS cluster created successfully!"

# Get cluster credentials
log_info "Getting cluster credentials..."
az aks get-credentials \
    --resource-group "$RESOURCE_GROUP" \
    --name "$CLUSTER_NAME" \
    --overwrite-existing

log_success "Cluster credentials configured"

# Create demo namespace
log_info "Creating demo namespace..."
kubectl apply -f "${SCRIPT_DIR}/../k8s/ns_demo.yaml"

# Launch test pod in default namespace
log_info "Launching test pod (nginx alpine) in default namespace..."
kubectl run test-nginx \
    --image=nginx:alpine \
    --restart=Never \
    --labels="app=test-nginx,purpose=overlay-demo" \
    --namespace=default

# Wait for pod to be ready
log_info "Waiting for test pod to be ready..."
kubectl wait --for=condition=ready pod/test-nginx --timeout=60s --namespace=default

log_success "Test pod is ready!"

# Display verification information
echo ""
log_success "🎯 AKS Overlay Cluster Creation Complete!"
echo "=========================================="
log_info "Cluster: $CLUSTER_NAME"
log_info "Resource Group: $RESOURCE_GROUP"
log_info "Pod CIDR: $POD_CIDR"
log_info "Network Plugin: Azure CNI Overlay"
log_info "Network Dataplane: Cilium"
echo ""

# Verification commands with clear screenshot messages
echo "📸 SCREENSHOT THIS: Pod IP addresses showing overlay CIDR allocation"
echo "Command: kubectl get pod -o wide"
echo "Expected: Pod IPs should be from $POD_CIDR range"
echo "----------------------------------------"
kubectl get pod -o wide

echo ""
echo "📸 SCREENSHOT THIS: Node IP addresses and cluster information"
echo "Command: kubectl get nodes -o wide"
echo "Expected: Node IPs different from Pod IPs, showing overlay separation"
echo "----------------------------------------"
kubectl get nodes -o wide

echo ""
log_info "Additional verification commands:"
echo "  kubectl get pods -A                    # All pods across namespaces"
echo "  kubectl describe pod test-nginx        # Detailed pod information"
echo "  kubectl get svc                        # Service endpoints"
echo ""

log_success "AKS overlay cluster is ready for workload identity setup!"
log_info "Next step: Run ./scripts/02_workload_identity_setup.sh"