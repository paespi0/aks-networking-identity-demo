# AKS Networking & Identity Deep Dive Session Blueprint

## Session Overview

**Duration**: 75-90 minutes  
**Format**: Technical demonstration with hands-on elements  
**Audience**: DevOps Engineers, Kubernetes Administrators, Cloud Architects, Platform Engineers  
**Prerequisites**: Basic Kubernetes concepts, Azure familiarity  
**Delivery Mode**: In-person or virtual with screen sharing capability

## Objectives

### Primary Learning Objectives
By the end of this session, participants will be able to:
1. **Explain** the advantages of Azure CNI Overlay networking over traditional kubenet
2. **Implement** AKS Workload Identity for credential-free pod authentication
3. **Configure** Azure Key Vault integration using federated credentials
4. **Demonstrate** end-to-end secure communication patterns
5. **Troubleshoot** common networking and identity issues in AKS

### Secondary Objectives
- Understand modern AKS security best practices
- Recognize when to use overlay networking vs. alternatives
- Identify production-ready identity management patterns

## Agenda

### Pre-Session Setup (5 minutes)
- [ ] Environment verification (`Check Prerequisites` task)
- [ ] Azure CLI authentication confirmed
- [ ] VS Code workspace opened with tasks ready
- [ ] Screen sharing optimized for terminal output

### Part 1: Introduction & Context (10 minutes)
**Objective**: Set the stage and explain the demo architecture

- Welcome and introductions
- Session objectives overview
- Architecture diagram walkthrough
- Demo environment explanation
- Q&A expectations

**Key Messages**:
- "Modern AKS moves beyond basic networking and identity"
- "These patterns are production-ready, not just demos"

### Part 2: Azure CNI Overlay Networking (25 minutes)
**Objective**: Demonstrate advanced networking capabilities

**Theory (8 minutes)**:
- CNI plugins landscape
- Overlay vs. kubenet comparison
- IP address management benefits
- Cilium dataplane advantages

**Demo (15 minutes)**:
- Run `Create AKS Overlay Cluster` task
- Explain script output during execution
- Highlight networking configuration choices
- **Screenshot moments**: Pod and node IP allocation

**Wrap-up (2 minutes)**:
- Key benefits summary
- When to choose overlay networking

**Success Criteria**:
- [ ] Cluster created with overlay networking
- [ ] Pod IPs clearly from overlay CIDR
- [ ] Network separation demonstrated

### Part 3: Workload Identity Implementation (30 minutes)
**Objective**: Show credential-free Azure authentication

**Theory (10 minutes)**:
- Traditional vs. modern identity approaches
- OIDC and federated credential concepts
- Security benefits of workload identity
- Comparison with AAD Pod Identity (deprecated)

**Demo (18 minutes)**:
- Run `Setup Workload Identity` task
- Explain each step during execution:
  - Managed identity creation
  - Key Vault setup
  - Federated credential establishment
  - Pod deployment and authentication
- **Screenshot moments**: Pod logs showing successful Key Vault access

**Wrap-up (2 minutes)**:
- Zero-credential architecture achieved
- Production readiness discussion

**Success Criteria**:
- [ ] Managed identity configured
- [ ] Federated credentials established
- [ ] Pod successfully reads Key Vault secrets
- [ ] No stored credentials anywhere

### Part 4: Architecture & Best Practices (10 minutes)
**Objective**: Discuss production implementation

- Security considerations
- Scaling and performance implications
- Integration with CI/CD pipelines
- Monitoring and observability
- Cost optimization tips

### Part 5: Q&A and Troubleshooting (15 minutes)
**Objective**: Address questions and show debugging techniques

- Open floor for questions
- Common troubleshooting scenarios
- Debug command demonstrations
- Resource cleanup (`Cleanup Demo Resources` task)

### Closing (5 minutes)
- Key takeaways summary
- Next steps and resources
- Contact information
- Feedback collection

## Demo Scripts & Components

### Demo 1: Overlay Networking
- **Script**: `scripts/01_create_overlay_cluster.sh`
- **Duration**: ~8 minutes execution
- **Key Screenshots**: 
  - `kubectl get pod -o wide` (overlay IP allocation)
  - `kubectl get nodes -o wide` (network separation)

### Demo 2: Workload Identity
- **Script**: `scripts/02_workload_identity_setup.sh`
- **Duration**: ~5 minutes execution
- **Key Screenshots**:
  - Pod environment variables
  - Key Vault secret retrieval logs

### Supporting Materials
- **Manifests**: `k8s/` directory
- **Environment**: `env/.env.example`
- **Cleanup**: `scripts/99_cleanup.sh`

## Success Criteria

### Technical Success
- [ ] AKS cluster with overlay networking operational
- [ ] Workload identity authentication successful
- [ ] Key Vault integration working
- [ ] All demo scripts execute without errors
- [ ] Screenshots captured for documentation

### Learning Success
- [ ] Participants can explain overlay networking benefits
- [ ] Audience understands workload identity concepts
- [ ] Questions about production implementation addressed
- [ ] Troubleshooting techniques demonstrated

### Engagement Success
- [ ] Interactive Q&A throughout session
- [ ] Participants actively asking questions
- [ ] Positive feedback on relevance and clarity

## Risks & Fallbacks

### High-Risk Scenarios

**Risk**: Azure CLI authentication fails during demo
- **Probability**: Medium
- **Impact**: High (blocks entire demo)
- **Mitigation**: Pre-authenticate and test before session
- **Fallback**: Use pre-recorded demo videos for this section

**Risk**: AKS cluster creation takes longer than expected
- **Probability**: Medium
- **Impact**: Medium (timing issues)
- **Mitigation**: Start cluster creation early, use --no-wait where possible
- **Fallback**: Continue with theory while cluster creates in background

**Risk**: Network connectivity issues prevent Key Vault access
- **Probability**: Low
- **Impact**: Medium (affects demo 2)
- **Mitigation**: Test from demo environment beforehand
- **Fallback**: Show pre-captured logs and explain the process

### Medium-Risk Scenarios

**Risk**: kubectl commands fail due to context issues
- **Mitigation**: Verify context before session, have backup kubeconfig
- **Fallback**: Manually switch contexts or use Azure portal

**Risk**: VS Code tasks don't work in demo environment
- **Mitigation**: Test all tasks beforehand
- **Fallback**: Run scripts directly from terminal

### Low-Risk Scenarios

**Risk**: Questions exceed allocated time
- **Mitigation**: Set expectations upfront, offer follow-up sessions
- **Fallback**: Provide contact information for offline questions

## Owners & Timeline

### Session Owner
- **Primary**: [Demo Presenter Name]
- **Backup**: [Backup Presenter Name]
- **Technical Support**: [Support Contact]

### Preparation Timeline

**2 weeks before**:
- [ ] Session content finalized
- [ ] Demo environment tested end-to-end
- [ ] Backup scenarios prepared

**1 week before**:
- [ ] Participant list confirmed
- [ ] Prerequisites communicated
- [ ] Demo run-through completed

**1 day before**:
- [ ] Final environment test
- [ ] Backup materials ready
- [ ] Screen sharing setup tested

**Day of session**:
- [ ] Environment verified 30 minutes prior
- [ ] All scripts tested
- [ ] Backup plans reviewed

### Post-Session Actions
- [ ] Feedback collected and analyzed
- [ ] Demo environment cleaned up
- [ ] Follow-up materials sent to participants
- [ ] Session recording shared (if applicable)
- [ ] Lessons learned documented

## Resources Required

### Technical Requirements
- Azure subscription with contributor access
- VS Code with recommended extensions
- Stable internet connection (minimum 10 Mbps up/down)
- Screen sharing capability
- Terminal/PowerShell access

### Backup Materials
- Pre-recorded demo videos (critical sections)
- Screenshot gallery of expected outputs
- Alternative demo environment (if primary fails)
- Slide deck with key concepts (fallback for technical issues)

### Support Contacts
- Azure support escalation path
- Internal technical support team
- Session coordinator contact information

---

**Note**: This blueprint should be reviewed and updated after each session to incorporate lessons learned and improve future deliveries.