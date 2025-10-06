#!/bin/bash
# 99_cleanup.sh
# Cleans up all resources created during the AKS demo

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
    read -p "Enter Resource Group name to clean up: " AZURE_RESOURCE_GROUP
    [[ -z "$AZURE_RESOURCE_GROUP" ]] && error_exit "Resource Group name is required"
fi

if [[ -z "${AKS_CLUSTER_NAME:-}" ]]; then
    read -p "Enter AKS Cluster name to delete: " AKS_CLUSTER_NAME
    [[ -z "$AKS_CLUSTER_NAME" ]] && error_exit "AKS Cluster name is required"
fi

# Script variables
RESOURCE_GROUP="$AZURE_RESOURCE_GROUP"
CLUSTER_NAME="$AKS_CLUSTER_NAME"
IDENTITY_NAME="mi-aks-workload"

# Try to discover Key Vault name if not provided
KEY_VAULT_NAME=""
if [[ -n "${KEY_VAULT_NAME:-}" ]]; then
    KEY_VAULT_NAME="$KEY_VAULT_NAME"
else
    log_info "Discovering Key Vault created for this demo..."
    # Look for Key Vaults with our naming pattern in the resource group
    KEY_VAULT_NAME=$(az keyvault list --resource-group "$RESOURCE_GROUP" --query "[?starts_with(name, 'kv-aks-demo-')].name" -o tsv | head -1)
fi

log_warning "🚨 DESTRUCTIVE OPERATION WARNING 🚨"
log_warning "This will permanently delete the following resources:"
echo ""
log_info "Resource Group: $RESOURCE_GROUP"
log_info "AKS Cluster: $CLUSTER_NAME"
log_info "Managed Identity: $IDENTITY_NAME"
if [[ -n "$KEY_VAULT_NAME" ]]; then
    log_info "Key Vault: $KEY_VAULT_NAME"
else
    log_warning "Key Vault: Not found or already deleted"
fi
echo ""
log_warning "⚠️  This action CANNOT be undone!"
echo ""

# Confirmation prompt
if [[ "${SKIP_CONFIRMATION:-false}" != "true" ]]; then
    read -p "Are you absolutely sure you want to DELETE these resources? (yes/N): " -r
    if [[ ! $REPLY == "yes" ]]; then
        log_info "Cleanup cancelled - you must type 'yes' to confirm deletion."
        exit 0
    fi
    echo ""
fi

log_info "Starting cleanup of AKS demo resources..."

# Track what gets cleaned up
CLEANED_UP=()

# Clean up Kubernetes resources first (if cluster is accessible)
log_info "Cleaning up Kubernetes resources..."
if kubectl cluster-info >/dev/null 2>&1; then
    if kubectl get namespace demo >/dev/null 2>&1; then
        log_info "Deleting demo namespace and all resources within it..."
        kubectl delete namespace demo --ignore-not-found=true
        CLEANED_UP+=("Kubernetes demo namespace and pods")
    fi
    
    # Clean up test pod from default namespace
    if kubectl get pod test-nginx >/dev/null 2>&1; then
        log_info "Deleting test nginx pod..."
        kubectl delete pod test-nginx --ignore-not-found=true
        CLEANED_UP+=("Test nginx pod")
    fi
else
    log_warning "Cannot access Kubernetes cluster - skipping K8s resource cleanup"
fi

# Delete Key Vault (if found)
if [[ -n "$KEY_VAULT_NAME" ]]; then
    log_info "Deleting Key Vault: $KEY_VAULT_NAME"
    if az keyvault show --name "$KEY_VAULT_NAME" >/dev/null 2>&1; then
        # Delete the Key Vault
        az keyvault delete --name "$KEY_VAULT_NAME" --resource-group "$RESOURCE_GROUP" --output table
        
        # Purge the Key Vault to completely remove it
        log_info "Purging Key Vault to completely remove it..."
        az keyvault purge --name "$KEY_VAULT_NAME" --no-wait
        
        CLEANED_UP+=("Key Vault: $KEY_VAULT_NAME (deleted and purged)")
        log_success "Key Vault deletion initiated"
    else
        log_info "Key Vault $KEY_VAULT_NAME not found or already deleted"
    fi
fi

# Delete managed identity
log_info "Deleting managed identity: $IDENTITY_NAME"
if az identity show --name "$IDENTITY_NAME" --resource-group "$RESOURCE_GROUP" >/dev/null 2>&1; then
    # First, list and delete any federated credentials
    log_info "Cleaning up federated credentials..."
    FEDERATED_CREDS=$(az identity federated-credential list --identity-name "$IDENTITY_NAME" --resource-group "$RESOURCE_GROUP" --query "[].name" -o tsv)
    
    if [[ -n "$FEDERATED_CREDS" ]]; then
        for cred in $FEDERATED_CREDS; do
            log_info "Deleting federated credential: $cred"
            az identity federated-credential delete \
                --name "$cred" \
                --identity-name "$IDENTITY_NAME" \
                --resource-group "$RESOURCE_GROUP" \
                --yes
        done
        CLEANED_UP+=("Federated credentials for $IDENTITY_NAME")
    fi
    
    # Delete the managed identity
    az identity delete --name "$IDENTITY_NAME" --resource-group "$RESOURCE_GROUP"
    CLEANED_UP+=("Managed Identity: $IDENTITY_NAME")
    log_success "Managed identity deleted"
else
    log_info "Managed identity $IDENTITY_NAME not found or already deleted"
fi

# Delete AKS cluster
log_info "Deleting AKS cluster: $CLUSTER_NAME"
log_warning "This may take 10-15 minutes to complete..."

if az aks show --name "$CLUSTER_NAME" --resource-group "$RESOURCE_GROUP" >/dev/null 2>&1; then
    az aks delete \
        --name "$CLUSTER_NAME" \
        --resource-group "$RESOURCE_GROUP" \
        --yes \
        --no-wait
    
    CLEANED_UP+=("AKS Cluster: $CLUSTER_NAME (deletion initiated)")
    log_success "AKS cluster deletion initiated"
else
    log_info "AKS cluster $CLUSTER_NAME not found or already deleted"
fi

# Clean up local kubectl context
log_info "Cleaning up local kubectl context..."
if kubectl config get-contexts "$CLUSTER_NAME" >/dev/null 2>&1; then
    kubectl config delete-context "$CLUSTER_NAME" 2>/dev/null || true
    CLEANED_UP+=("Local kubectl context for $CLUSTER_NAME")
fi

if kubectl config get-clusters "$CLUSTER_NAME" >/dev/null 2>&1; then
    kubectl config delete-cluster "$CLUSTER_NAME" 2>/dev/null || true
    CLEANED_UP+=("Local kubectl cluster config for $CLUSTER_NAME")
fi

# Optional: Offer to delete the entire resource group
echo ""
log_info "Checking if resource group has other resources..."
OTHER_RESOURCES=$(az resource list --resource-group "$RESOURCE_GROUP" --query "length([?type != 'Microsoft.ContainerService/managedClusters' && type != 'Microsoft.ManagedIdentity/userAssignedIdentities' && type != 'Microsoft.KeyVault/vaults'])" -o tsv)

if [[ "$OTHER_RESOURCES" -eq 0 ]]; then
    log_info "Resource group appears to contain only demo resources."
    if [[ "${DELETE_RESOURCE_GROUP:-false}" == "true" ]]; then
        log_warning "Deleting entire resource group: $RESOURCE_GROUP"
        az group delete --name "$RESOURCE_GROUP" --yes --no-wait
        CLEANED_UP+=("Entire Resource Group: $RESOURCE_GROUP")
    else
        read -p "Would you like to delete the entire resource group '$RESOURCE_GROUP'? (y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            log_warning "Deleting entire resource group: $RESOURCE_GROUP"
            az group delete --name "$RESOURCE_GROUP" --yes --no-wait
            CLEANED_UP+=("Entire Resource Group: $RESOURCE_GROUP")
        else
            log_info "Resource group $RESOURCE_GROUP will be retained"
        fi
    fi
else
    log_info "Resource group contains other resources - will not delete resource group"
fi

# Summary of cleanup
echo ""
log_success "🧹 CLEANUP SUMMARY"
echo "==========================================="
if [[ ${#CLEANED_UP[@]} -eq 0 ]]; then
    log_info "No resources were found to clean up"
else
    log_info "The following resources have been cleaned up:"
    for item in "${CLEANED_UP[@]}"; do
        echo "  ✅ $item"
    done
fi
echo ""

log_info "📋 IMPORTANT NOTES:"
echo "  • AKS cluster deletion may take 10-15 minutes to complete"
echo "  • Key Vault purge may take up to 90 days (soft delete protection)"
echo "  • Check Azure portal to verify all resources are deleted"
echo ""

log_info "🔍 VERIFICATION COMMANDS:"
echo "  az aks list --resource-group $RESOURCE_GROUP --output table"
echo "  az identity list --resource-group $RESOURCE_GROUP --output table"
if [[ -n "$KEY_VAULT_NAME" ]]; then
    echo "  az keyvault list-deleted --output table  # Check purged Key Vaults"
fi
echo "  az resource list --resource-group $RESOURCE_GROUP --output table"
echo ""

log_success "🎉 Demo cleanup completed successfully!"
log_info "Thank you for using the AKS Networking & Identity Deep Dive demo!"