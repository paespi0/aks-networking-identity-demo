# AKS Networking & Identity References

## PUBLIC DOCUMENTATION

### Azure Kubernetes Service (AKS) - Core
- [AKS Overview](https://learn.microsoft.com/en-us/azure/aks/)
- [AKS Networking Concepts](https://learn.microsoft.com/en-us/azure/aks/concepts-network)
- [AKS Best Practices](https://learn.microsoft.com/en-us/azure/aks/best-practices)
- [AKS Roadmap](https://github.com/Azure/AKS/projects/1)

### Azure CNI Overlay Networking
- [Configure Azure CNI Overlay Networking](https://learn.microsoft.com/en-us/azure/aks/azure-cni-overlay)
- [Azure CNI Powered by Cilium](https://learn.microsoft.com/en-us/azure/aks/azure-cni-powered-by-cilium)
- [Network Plugin Comparison](https://learn.microsoft.com/en-us/azure/aks/concepts-network#compare-network-models)
- [IP Address Planning for AKS](https://learn.microsoft.com/en-us/azure/aks/configure-azure-cni#plan-ip-addressing-for-your-cluster)

### Workload Identity
- [Workload Identity Overview](https://learn.microsoft.com/en-us/azure/aks/workload-identity-overview)
- [Deploy and Configure Workload Identity](https://learn.microsoft.com/en-us/azure/aks/workload-identity-deploy-cluster)
- [Workload Identity Federation](https://learn.microsoft.com/en-us/azure/active-directory/develop/workload-identity-federation)
- [Migrate from AAD Pod Identity](https://learn.microsoft.com/en-us/azure/aks/workload-identity-migrate-from-aad-pod-identity)

### Azure Key Vault Integration
- [Azure Key Vault Provider for Secrets Store CSI Driver](https://learn.microsoft.com/en-us/azure/aks/csi-secrets-store-driver)
- [Use CSI Secrets Store Driver with Workload Identity](https://learn.microsoft.com/en-us/azure/aks/csi-secrets-store-identity-access)
- [Azure Key Vault Best Practices](https://learn.microsoft.com/en-us/azure/key-vault/general/best-practices)
- [Key Vault Security Features](https://learn.microsoft.com/en-us/azure/key-vault/general/security-features)

### Network Security
- [Network Policies in AKS](https://learn.microsoft.com/en-us/azure/aks/use-network-policies)
- [Azure Network Policy vs Calico](https://learn.microsoft.com/en-us/azure/aks/use-network-policies#differences-between-azure-network-policy-and-calico-network-policy)
- [Secure Network Access to AKS](https://learn.microsoft.com/en-us/azure/aks/limit-egress-traffic)
- [Private AKS Clusters](https://learn.microsoft.com/en-us/azure/aks/private-clusters)

## COMMUNITY & OPEN SOURCE

### GitHub Repositories
- [Azure Workload Identity](https://github.com/Azure/azure-workload-identity)
- [Secrets Store CSI Driver](https://github.com/kubernetes-sigs/secrets-store-csi-driver)
- [Azure Key Vault Provider](https://github.com/Azure/secrets-store-csi-driver-provider-azure)
- [AKS Baseline Reference Architecture](https://github.com/mspnp/aks-baseline)
- [AKS Landing Zone Accelerator](https://github.com/Azure/AKS-Landing-Zone-Accelerator)

### Helm Charts
- [Azure Workload Identity Webhook](https://github.com/Azure/azure-workload-identity/tree/main/charts/workload-identity-webhook)
- [Secrets Store CSI Driver](https://secrets-store-csi-driver.sigs.k8s.io/getting-started/installation.html#deployment-using-helm)
- [Azure Key Vault Provider](https://github.com/Azure/secrets-store-csi-driver-provider-azure/tree/master/charts)

### Terraform Modules
- [Azure AKS Terraform Module](https://registry.terraform.io/modules/Azure/aks/azurerm/latest)
- [AKS with Workload Identity Example](https://registry.terraform.io/modules/Azure/aks/azurerm/latest/examples/workload_identity)
- [AKS Baseline Terraform](https://github.com/Azure/terraform-azurerm-aks)

## TOOLS & UTILITIES

### Azure CLI Extensions
```bash
# AKS preview features
az extension add --name aks-preview
az extension update --name aks-preview

# Key Vault integration
az extension add --name keyvault-preview

# Azure Developer CLI (optional)
az extension add --name azure-devops
```

### kubectl Plugins & Tools
- [kubectl-aks](https://github.com/Azure/kubectl-aks) - AKS-specific kubectl commands
- [kubectl-view-secret](https://github.com/elsesiy/kubectl-view-secret) - Decode Kubernetes secrets
- [kubectx/kubens](https://github.com/ahmetb/kubectx) - Context and namespace switching
- [k9s](https://k9scli.io/) - Terminal UI for Kubernetes
- [Lens](https://k8slens.dev/) - Kubernetes IDE

### Monitoring & Observability
- [Azure Monitor for Containers](https://learn.microsoft.com/en-us/azure/azure-monitor/containers/container-insights-overview)
- [Prometheus and Grafana on AKS](https://learn.microsoft.com/en-us/azure/aks/monitor-aks-reference)
- [Azure Managed Grafana](https://learn.microsoft.com/en-us/azure/managed-grafana/overview)
- [Azure Managed Prometheus](https://learn.microsoft.com/en-us/azure/azure-monitor/essentials/prometheus-metrics-overview)

## TROUBLESHOOTING RESOURCES

### Official Troubleshooting
- [AKS Troubleshooting Guide](https://learn.microsoft.com/en-us/azure/aks/troubleshooting)
- [Workload Identity Troubleshooting](https://azure.github.io/azure-workload-identity/docs/troubleshooting.html)
- [CSI Driver Troubleshooting](https://secrets-store-csi-driver.sigs.k8s.io/troubleshooting.html)
- [Azure Support: AKS Issues](https://learn.microsoft.com/en-us/azure/aks/aks-support-policies)

### Diagnostic Tools
```bash
# AKS diagnostics
az aks check-acr --name <cluster-name> --resource-group <rg-name>

# Network troubleshooting pod
kubectl run tmp-shell --rm -i --tty --image nicolaka/netshoot

# Identity troubleshooting
kubectl run debug --rm -i --tty --image busybox --serviceaccount=<sa-name>

# Cluster health check
kubectl get componentstatuses
kubectl get nodes -o wide
kubectl top nodes
```

### Debug Commands Reference
```bash
# OIDC issuer verification
kubectl get --raw /.well-known/openid-configuration

# Workload identity webhook logs
kubectl logs -n azure-workload-identity-system -l app.kubernetes.io/name=workload-identity-webhook

# CSI driver logs
kubectl logs -n kube-system -l app=secrets-store-csi-driver

# Service account token inspection
kubectl get serviceaccount <sa-name> -o yaml
kubectl describe pod <pod-name>
```

## TRAINING & CERTIFICATION

### Microsoft Learn Paths
- [Introduction to Azure Kubernetes Service](https://learn.microsoft.com/en-us/training/modules/intro-to-azure-kubernetes-service/)
- [Secure your cluster with network policies](https://learn.microsoft.com/en-us/training/modules/secure-kubernetes-cluster-network-policies/)
- [Configure security for workloads](https://learn.microsoft.com/en-us/training/modules/aks-workload-identity/)

### Certification Paths
- [Azure Solutions Architect Expert (AZ-305)](https://learn.microsoft.com/en-us/certifications/azure-solutions-architect/)
- [Azure DevOps Engineer Expert (AZ-400)](https://learn.microsoft.com/en-us/certifications/devops-engineer/)
- [Certified Kubernetes Administrator (CKA)](https://www.cncf.io/certification/cka/)
- [Certified Kubernetes Security Specialist (CKS)](https://www.cncf.io/certification/cks/)

### Conferences & Events
- [KubeCon + CloudNativeCon](https://events.linuxfoundation.org/kubecon-cloudnativecon-north-america/)
- [Microsoft Build](https://mybuild.microsoft.com/)
- [Azure Friday](https://azure.microsoft.com/en-us/resources/videos/azure-friday/)

## INTERNAL RESOURCES

### Internal Documentation
<!-- Replace with your organization's internal links -->
- [Internal AKS Standards & Guidelines](#)
- [Azure Landing Zone Documentation](#)
- [Security & Compliance Requirements](#)
- [Internal Azure Subscription Management](#)
- [Cost Management & Optimization Guides](#)

### Internal Tools & Automation
<!-- Replace with your organization's internal tools -->
- [Internal Terraform Modules Repository](#)
- [CI/CD Pipeline Templates](#)
- [Internal Container Registry](#)
- [Monitoring & Alerting Dashboards](#)
- [Internal Support Channels](#)

### Internal Training & Support
<!-- Replace with your organization's internal resources -->
- [Internal Kubernetes Training Program](#)
- [Azure Center of Excellence](#)
- [Internal Technical Support Channels](#)
- [Architecture Review Board Process](#)
- [Internal Security Guidelines](#)

### Approval & Governance
<!-- Replace with your organization's governance processes -->
- [AKS Cluster Request Process](#)
- [Security Review Requirements](#)
- [Cost Approval Workflows](#)
- [Production Deployment Checklist](#)
- [Incident Response Procedures](#)

## VERSION INFORMATION

### Current as of October 2025
- **AKS API Version**: 2024-02-01
- **Kubernetes Versions Supported**: 1.27, 1.28, 1.29
- **Azure CLI Minimum Version**: 2.50.0
- **kubectl Minimum Version**: 1.27.0
- **Workload Identity Version**: v1.1.0
- **CSI Secrets Store Driver**: v1.4.0

### Feature Availability
- **Azure CNI Overlay**: GA (Generally Available)
- **Workload Identity**: GA
- **Cilium Dataplane**: GA
- **Key Vault CSI Driver**: GA
- **Network Policies**: GA

### Regional Availability
All features demonstrated are available in:
- All Azure Public Cloud regions
- Azure Government (limited preview)
- Azure China (limited availability)

---

**Note**: Links marked with `#` are placeholders for internal organizational resources. Replace these with your actual internal documentation and tool links before using this reference guide.