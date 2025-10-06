# AKS Networking & Identity Deep Dive Demo

A comprehensive demonstration showcasing Azure Kubernetes Service (AKS) with Azure CNI Overlay networking and Azure Workload Identity integration. This repository provides a complete end-to-end example of modern Kubernetes security and networking patterns on Azure.

## 🚀 Features Demonstrated

### Azure CNI Overlay Networking
- **Modern pod networking** with Azure CNI Overlay mode
- **Cilium dataplane** for high-performance networking
- **Pod CIDR isolation** with `10.244.0.0/16` range
- **Cross-node communication** demonstration

### Azure Workload Identity
- **Zero-credential authentication** to Azure services
- **OIDC federation** with federated credentials
- **Pod-to-Azure Key Vault** access without secrets
- **Managed identity integration** with Kubernetes service accounts

## 🏗️ Architecture

```
┌─────────────────────────────────────────────────────────────────┐
│                        AKS Cluster                             │
│  ┌─────────────┐                           ┌─────────────┐    │
│  │    Node 1   │ ←─── Azure CNI Overlay ──→ │    Node 2   │    │
│  │10.224.0.4   │                           │10.224.0.5   │    │
│  │             │                           │             │    │
│  │ ┌─────────┐ │                           │ ┌─────────┐ │    │
│  │ │Pod      │ │                           │ │Pod      │ │    │
│  │ │10.244.x │ │                           │ │10.244.y │ │    │
│  │ └─────────┘ │                           │ └─────────┘ │    │
│  └─────────────┘                           └─────────────┘    │
└─────────────────────────────────────────────────────────────────┘
                              │
                              │ Workload Identity (OIDC)
                              ▼
┌─────────────────────────────────────────────────────────────────┐
│                    Azure Services                               │
│  ┌──────────────────┐    ┌─────────────────────────────────┐   │
│  │ Managed Identity │    │        Azure Key Vault         │   │
│  │                  │────│                                 │   │
│  │  • Client ID     │    │  • demo-secret                  │   │
│  │  • Principal ID  │    │  • Access policies              │   │
│  └──────────────────┘    └─────────────────────────────────┘   │
└─────────────────────────────────────────────────────────────────┘
```

## 📋 Prerequisites

- Azure CLI (`az`) installed and authenticated
- kubectl installed
- Bash shell environment
- Active Azure subscription with appropriate permissions

### Required Azure Permissions
- Contributor or Owner on the subscription/resource group
- Ability to create AKS clusters, managed identities, and Key Vaults
- Permission to create federated credentials

## 🚀 Quick Start

### 1. Clone and Setup
```bash
git clone https://github.com/paespi0/aks-networking-identity-demo.git
cd aks-networking-identity-demo

# Check prerequisites
bash -c "source scripts/utils.sh && check_prerequisites"
```

### 2. Deploy Infrastructure
```bash
# Create AKS cluster with overlay networking (6-8 minutes)
bash ./scripts/01_create_overlay_cluster.sh

# Setup workload identity and Key Vault (2-3 minutes)  
bash ./scripts/02_workload_identity_setup.sh

# Deploy demo workloads (30 seconds)
kubectl apply -f k8s/
```

### 3. Verify Deployment
```bash
# Check overlay networking
kubectl get pods -n demo -o wide
kubectl get nodes -o wide

# Verify workload identity
kubectl logs pod/kv-reader-pod -n demo
```

## 📁 Repository Structure

```
├── README.md                          # This file
├── docs/                              # Documentation
│   ├── references.md                  # Useful links and references
│   ├── session-blueprint.md           # Demo session guide
│   └── img/                           # Architecture diagrams
├── scripts/                           # Automation scripts
│   ├── 01_create_overlay_cluster.sh   # AKS cluster creation
│   ├── 02_workload_identity_setup.sh  # Workload identity setup
│   ├── 99_cleanup.sh                  # Resource cleanup
│   └── utils.sh                       # Helper functions
├── k8s/                               # Kubernetes manifests
│   ├── ns_demo.yaml                   # Demo namespace
│   ├── sa_workload_identity.yaml      # Service account with WI
│   └── pod_kv_reader.yaml             # Demo pod for Key Vault access
├── demo-templates/                    # Template files for presentations
│   ├── pod_kv_reader_template.yaml    # Sanitized pod template
│   └── sa_workload_identity_template.yaml # Sanitized SA template
└── env/                               # Environment configuration
```

## 🔧 Configuration

The scripts use environment variables for customization. Key settings:

```bash
# Resource naming
RESOURCE_GROUP="rg-aks-demo"
CLUSTER_NAME="aks-overlay-demo"
LOCATION="southcentralus"

# Networking
POD_CIDR="10.244.0.0/16"
NODE_VM_SIZE="Standard_D2s_v6"
```

## 🛡️ Security Features

### Zero-Credential Architecture
- **No secrets in containers**: Uses OIDC federation
- **No credential mounting**: Leverages Azure Workload Identity
- **Scoped access**: Managed identity limited to specific Key Vault
- **Automatic rotation**: Azure handles token lifecycle

### Network Security
- **Pod-to-pod encryption**: Cilium provides secure networking
- **Network policies**: Ready for Kubernetes Network Policies  
- **Overlay isolation**: Pods use separate IP space from nodes

## 🎯 Demo Scenarios

### Scenario 1: Overlay Networking
1. Show pod and node IP addresses
2. Demonstrate cross-node pod communication
3. Explain overlay vs. traditional networking benefits

### Scenario 2: Workload Identity
1. Show service account configuration
2. Demonstrate pod authentication to Azure
3. Retrieve secret from Key Vault without credentials

### Scenario 3: Security Benefits
1. No credentials in container images
2. No mounted secrets or certificates
3. Automatic credential rotation and management

## 📊 Performance Characteristics

- **Cluster Creation**: 6-8 minutes
- **Workload Identity Setup**: 2-3 minutes
- **Pod Startup**: 30-45 seconds
- **Azure Authentication**: <2 seconds
- **Key Vault Access**: <1 second

## 🧪 Testing

Use VS Code tasks or run commands directly:

```bash
# Prerequisites check
bash -c "source scripts/utils.sh && check_prerequisites"

# YAML validation
kubectl apply --dry-run=client -f k8s/

# Full deployment test
kubectl apply -f k8s/
kubectl logs pod/kv-reader-pod -n demo
```

## 🧹 Cleanup

```bash
# Clean up all resources (with safety prompts)
bash ./scripts/99_cleanup.sh
```

⚠️ **Note**: This will delete the entire resource group and all contained resources.

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📚 Additional Resources

- [Azure CNI Overlay Documentation](https://docs.microsoft.com/en-us/azure/aks/configure-azure-cni-overlay)
- [Azure Workload Identity Documentation](https://docs.microsoft.com/en-us/azure/aks/workload-identity-overview)
- [Cilium Documentation](https://docs.cilium.io/)
- [Azure Key Vault Documentation](https://docs.microsoft.com/en-us/azure/key-vault/)

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙋 Support

If you encounter any issues:

1. Check the [troubleshooting guide](docs/references.md)
2. Review the script logs for detailed error messages
3. Ensure all prerequisites are met
4. Open an issue with detailed information

---

**Built with ❤️ for the Azure Kubernetes Service community**