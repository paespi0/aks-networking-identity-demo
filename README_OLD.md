# AKS Networking & Identity Deep Dive Demo

## Purpose & Overview

This repository provides a comprehensive, hands-on demonstration of Azure Kubernetes Service (AKS) advanced networking and identity management features. Perfect for technical presentations, workshops, and learning sessions.

### What You'll Learn
- **Azure CNI Overlay Networking**: Modern pod networking with better IP utilization
- **Workload Identity**: Secure, credential-free Azure authentication for pods
- **Azure Key Vault Integration**: Seamless secret management without stored credentials
- **Production Best Practices**: Real-world implementation patterns

### Demo Architecture
```
┌─────────────────┐    ┌──────────────────┐    ┌─────────────────┐
│   AKS Cluster   │    │  Workload        │    │  Azure Key      │
│   (CNI Overlay) │◄──►│  Identity        │◄──►│  Vault          │
│                 │    │  (Federated)     │    │                 │
└─────────────────┘    └──────────────────┘    └─────────────────┘
```

## Prerequisites

### Required Tools
- **Azure CLI** (v2.50+): `az --version`
- **kubectl** (v1.27+): `kubectl version --client`
- **Git Bash** (for Windows): For running bash scripts

### Azure Permissions Required
- **Subscription Contributor** or equivalent permissions for:
  - Creating resource groups
  - Creating AKS clusters
  - Creating managed identities
  - Creating Key Vaults
  - Assigning RBAC roles

### Verification Commands
```bash
# Check Azure CLI login
az account show

# Check kubectl installation
kubectl version --client

# Verify Azure permissions (should list subscriptions)
az account list --output table
```

## Quick Start

### Option 1: Using VS Code Tasks (Recommended)
1. **Open VS Code** in this directory
2. **Press `Ctrl+Shift+P`** → Type "Tasks: Run Task"
3. **Choose tasks in order**:
   - "Check Prerequisites"
   - "Create AKS Overlay Cluster"
   - "Setup Workload Identity"
   - "Deploy Demo Workloads"

### Option 2: Using Scripts Directly
```bash
# 1. Configure environment
cp env/.env.example env/.env
# Edit env/.env with your Azure details

# 2. Run demo scripts in sequence
./scripts/01_create_overlay_cluster.sh
./scripts/02_workload_identity_setup.sh

# 3. Clean up when done
./scripts/99_cleanup.sh
```

## Demo 1: AKS Overlay Networking

### Objective
Demonstrate Azure CNI Overlay networking advantages over traditional kubenet.

### Steps
1. **Run the script**: `./scripts/01_create_overlay_cluster.sh`
2. **Wait for completion** (~5-10 minutes)
3. **Take screenshots** when prompted

### Screenshot Checklist
- [ ] **📸 Pod IP Allocation**: `kubectl get pod -o wide`
  - ✅ Pod IPs from overlay CIDR (10.244.x.x)
  - ✅ Multiple pods showing different IPs

- [ ] **📸 Node vs Pod IPs**: `kubectl get nodes -o wide`
  - ✅ Node IPs different from Pod IPs
  - ✅ Clear network separation visible

### Key Talking Points
- "Overlay networking provides better IP address utilization..."
- "Pod IPs are from the overlay CIDR, completely separate from node IPs..."
- "This enables larger clusters without IP exhaustion..."

### Success Criteria
- ✅ AKS cluster created with overlay networking
- ✅ Test pod running and accessible
- ✅ Pod IPs allocated from overlay CIDR
- ✅ Network separation clearly visible

## Demo 2: Workload Identity with Key Vault

### Objective
Show credential-free authentication from Kubernetes pods to Azure services.

### Steps
1. **Run the script**: `./scripts/02_workload_identity_setup.sh`
2. **Wait for pod startup** (~2-3 minutes)
3. **Take screenshots** when prompted

### Screenshot Checklist
- [ ] **📸 Workload Identity Token**: Pod environment variables
  - ✅ `AZURE_CLIENT_ID` populated
  - ✅ `AZURE_TENANT_ID` populated
  - ✅ `AZURE_FEDERATED_TOKEN_FILE` path visible

- [ ] **📸 Key Vault Access**: `kubectl logs kv-reader-pod -n demo --tail=10`
  - ✅ "Successfully authenticated using Workload Identity"
  - ✅ "🔐 SECRET VALUE: Hello from Azure Key Vault..."
  - ✅ No credential errors in logs

### Key Talking Points
- "No secrets stored in Kubernetes - everything is federated..."
- "The pod authenticates using a projected service account token..."
- "Azure trusts the Kubernetes OIDC issuer through federated credentials..."

### Success Criteria
- ✅ Managed identity created and configured
- ✅ Federated credential established
- ✅ Key Vault created with demo secret
- ✅ Pod successfully authenticates and reads secret
- ✅ No stored credentials anywhere

## Troubleshooting

### Common Azure CLI Issues

**Problem**: `az: command not found`
```bash
# Solution: Install Azure CLI
# Windows: Download from https://aka.ms/installazurecliwindows
# Linux/Mac: curl -sL https://aka.ms/InstallAzureCLIDeb | sudo bash
```

**Problem**: "Please run 'az login' to setup account"
```bash
# Solution: Login to Azure
az login
# Or for service principal:
az login --service-principal -u <app-id> -p <password> --tenant <tenant>
```

**Problem**: "Insufficient privileges to complete the operation"
```bash
# Solution: Check your role assignments
az role assignment list --assignee $(az account show --query user.name -o tsv)
# You need at least Contributor on the subscription or resource group
```

### Common kubectl Issues

**Problem**: `kubectl: command not found`
```bash
# Solution: Install kubectl
az aks install-cli
# Or download directly:
curl -LO "https://dl.k8s.io/release/$(curl -L -s https://dl.k8s.io/release/stable.txt)/bin/linux/amd64/kubectl"
```

**Problem**: "The connection to the server localhost:8080 was refused"
```bash
# Solution: Get cluster credentials
az aks get-credentials --resource-group <rg-name> --name <cluster-name>
```

**Problem**: "error: You must be logged in to the server (Unauthorized)"
```bash
# Solution: Check cluster access
az aks get-credentials --resource-group <rg-name> --name <cluster-name> --overwrite-existing
kubectl auth can-i get pods
```

### Common Workload Identity Issues

**Problem**: Pod logs show "Failed to retrieve secret from Key Vault"
```bash
# Check federated credential
az identity federated-credential list --identity-name mi-aks-workload --resource-group <rg-name>

# Check Key Vault access policy
az keyvault show --name <kv-name> --query properties.accessPolicies

# Check pod service account
kubectl get serviceaccount wi-sa -n demo -o yaml
```

**Problem**: "OIDC issuer is not enabled on cluster"
```bash
# Solution: Enable OIDC issuer
az aks update --resource-group <rg-name> --name <cluster-name> --enable-oidc-issuer
```

### Debugging Commands
```bash
# Check cluster configuration
az aks show --resource-group <rg-name> --name <cluster-name>

# Check workload identity webhook
kubectl get pods -n azure-workload-identity-system

# Check pod identity injection
kubectl describe pod kv-reader-pod -n demo

# Check service account token
kubectl exec kv-reader-pod -n demo -- cat $AZURE_FEDERATED_TOKEN_FILE
```

## Cleanup

### Quick Cleanup
```bash
# Using VS Code task
Ctrl+Shift+P → "Tasks: Run Task" → "Cleanup Demo Resources"

# Or directly
./scripts/99_cleanup.sh
```

### Manual Cleanup (if script fails)
```bash
# Delete AKS cluster
az aks delete --name <cluster-name> --resource-group <rg-name> --yes

# Delete managed identity
az identity delete --name mi-aks-workload --resource-group <rg-name>

# Delete Key Vault
az keyvault delete --name <kv-name>
az keyvault purge --name <kv-name>

# Optional: Delete resource group
az group delete --name <rg-name> --yes
```

### Verification
```bash
# Verify cleanup completed
az resource list --resource-group <rg-name> --output table
az keyvault list-deleted --output table
kubectl config get-contexts
```

## Directory Structure

```
├── README.md                           # This comprehensive guide
├── docs/
│   ├── session-blueprint.md           # Detailed session planning
│   └── references.md                  # Links and resources
├── scripts/
│   ├── 01_create_overlay_cluster.sh   # Demo 1: Overlay networking
│   ├── 02_workload_identity_setup.sh  # Demo 2: Workload identity
│   ├── 99_cleanup.sh                  # Complete cleanup
│   └── utils.sh                       # Common functions
├── k8s/
│   ├── ns_demo.yaml                   # Demo namespace
│   ├── sa_workload_identity.yaml      # Service account config
│   └── pod_kv_reader.yaml             # Key Vault reader pod
├── env/
│   ├── .env.example                   # Configuration template
│   └── .gitignore                     # Git ignore patterns
├── .vscode/
│   ├── tasks.json                     # VS Code automation
│   └── extensions.json                # Recommended extensions
└── .github/workflows/
    └── validate-yaml.yml              # CI/CD validation
```

## Contributing

This is a demonstration repository. When adapting for production:
- Review security configurations
- Adjust resource sizing for your needs
- Test thoroughly in non-production environments
- Follow your organization's deployment practices

## Support

For issues with this demo:
1. Check the troubleshooting section above
2. Review the Azure documentation links in `docs/references.md`
3. Verify your Azure permissions and tool versions

---

**Ready to start?** Press `Ctrl+Shift+P` → "Tasks: Run Task" → "Check Prerequisites"