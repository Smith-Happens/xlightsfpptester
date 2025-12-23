# Compliance Framework Control Mapping

Quick reference for compliance-discovery-agent. Maps common frameworks to implementation requirements.

## Framework Overview

| Framework | Domain | Levels | Key Focus |
|-----------|--------|--------|-----------|
| NIST 800-53 | Federal | Low/Moderate/High | Comprehensive security controls |
| CMMC 2.0 | Defense contractors | L1/L2/L3 | Protecting CUI |
| FedRAMP | Federal cloud | Low/Moderate/High | Cloud security authorization |
| RMF | DoD | N/A | Risk management lifecycle |
| HIPAA | Healthcare | N/A | PHI protection |
| SOC2 | SaaS/Tech | Type I/II | Trust service criteria |
| PCI-DSS | Payments | v4.0 | Cardholder data security |

---

## CMMC 2.0 Control Mapping

### Level 1 (17 Practices) - Basic Cyber Hygiene

| Practice ID | Practice | Implementation |
|-------------|----------|----------------|
| AC.L1-3.1.1 | Limit system access to authorized users | User authentication required |
| AC.L1-3.1.2 | Limit system access to authorized functions | Role-based access control |
| AC.L1-3.1.20 | Verify identity before granting access | Strong authentication |
| AC.L1-3.1.22 | Control information posted on public systems | Content review before publish |
| IA.L1-3.5.1 | Identify system users | User identity management |
| IA.L1-3.5.2 | Authenticate users before granting access | Auth before access |
| MP.L1-3.8.3 | Sanitize media before disposal | Secure deletion |
| PE.L1-3.10.1 | Limit physical access | Physical security |
| PE.L1-3.10.3 | Escort visitors | Visitor management |
| PE.L1-3.10.4 | Maintain audit logs of physical access | Physical access logs |
| PE.L1-3.10.5 | Control physical access to devices | Device security |
| SC.L1-3.13.1 | Monitor communications at boundaries | Network monitoring |
| SC.L1-3.13.5 | Implement subnetworks for public systems | Network segmentation |
| SI.L1-3.14.1 | Identify and fix flaws in timely manner | Vulnerability management |
| SI.L1-3.14.2 | Provide malware protection | Antimalware |
| SI.L1-3.14.4 | Update malware protection | Keep AV current |
| SI.L1-3.14.5 | Perform periodic system scans | Regular scanning |

### Level 2 (110 Practices) - Key Software-Relevant Controls

| Practice ID | Practice | Implementation Requirement |
|-------------|----------|---------------------------|
| **Access Control** | | |
| AC.L2-3.1.1 | Limit access to authorized users | RBAC, session management |
| AC.L2-3.1.3 | Control flow per authorizations | Data flow controls |
| AC.L2-3.1.5 | Employ least privilege | Minimal permissions |
| AC.L2-3.1.7 | Prevent non-privileged from executing | Privilege separation |
| AC.L2-3.1.12 | Monitor remote access | Remote session logging |
| AC.L2-3.1.18 | Control connection to external systems | API gateway, firewall rules |
| **Audit & Accountability** | | |
| AU.L2-3.3.1 | Create audit logs | Structured logging (JSON) |
| AU.L2-3.3.2 | Attribute actions to users | User ID in all logs |
| AU.L2-3.3.4 | Alert on audit failures | Log monitoring alerts |
| AU.L2-3.3.5 | Correlate audit records | SIEM integration |
| AU.L2-3.3.6 | Reduce/report audit info | Log aggregation |
| AU.L2-3.3.8 | Protect audit info | Immutable logs |
| AU.L2-3.3.9 | Limit audit management | Audit admin separation |
| **Configuration Management** | | |
| CM.L2-3.4.1 | Establish baseline configs | Infrastructure as Code |
| CM.L2-3.4.2 | Enforce security config settings | Policy as Code (OPA) |
| CM.L2-3.4.5 | Define/document/approve changes | Change management |
| CM.L2-3.4.6 | Analyze security impact | Security review in CI/CD |
| CM.L2-3.4.7 | Restrict/disable nonessential programs | Minimal container images |
| CM.L2-3.4.8 | Apply deny-by-exception | Default deny policies |
| CM.L2-3.4.9 | Control user-installed software | App allowlisting |
| **Identification & Authentication** | | |
| IA.L2-3.5.3 | Use MFA for local/network access | MFA everywhere |
| IA.L2-3.5.4 | Employ replay-resistant auth | Modern auth protocols |
| IA.L2-3.5.5 | Prevent identifier reuse | Unique user IDs |
| IA.L2-3.5.6 | Disable identifiers after inactivity | Inactive account disable |
| IA.L2-3.5.7 | Enforce password complexity | Password policy |
| IA.L2-3.5.8 | Prohibit password reuse | Password history |
| IA.L2-3.5.9 | Allow temp passwords for one-time use | Temp password expiry |
| IA.L2-3.5.10 | Store/transmit protected passwords | Password hashing (bcrypt/argon2) |
| IA.L2-3.5.11 | Obscure feedback for auth info | Masked password input |
| **System & Communications Protection** | | |
| SC.L2-3.13.1 | Monitor communications at boundaries | IDS/IPS, WAF |
| SC.L2-3.13.2 | Employ architecture with subnets | Network segmentation |
| SC.L2-3.13.4 | Apply deny-by-default | Firewall default deny |
| SC.L2-3.13.6 | Deny network traffic by default | Zero Trust networking |
| SC.L2-3.13.8 | Implement crypto for CUI transit | TLS 1.2+/1.3 |
| SC.L2-3.13.10 | Establish/manage crypto keys | Key management (KMS) |
| SC.L2-3.13.11 | Employ FIPS-validated crypto | FIPS 140-2 modules |
| SC.L2-3.13.15 | Protect session authenticity | Session tokens |
| SC.L2-3.13.16 | Protect CUI at rest | AES-256 encryption |
| **System & Information Integrity** | | |
| SI.L2-3.14.1 | Flaw remediation in timely manner | Vulnerability SLAs |
| SI.L2-3.14.3 | Monitor security alerts | CVE monitoring |
| SI.L2-3.14.6 | Monitor system to detect attacks | Runtime security |
| SI.L2-3.14.7 | Identify unauthorized use | Anomaly detection |

---

## NIST 800-53 Key Controls for Software

### Access Control (AC)

| Control | Moderate | Implementation |
|---------|----------|----------------|
| AC-2 | Required | Account management lifecycle |
| AC-3 | Required | Access enforcement via RBAC |
| AC-4 | Required | Information flow enforcement |
| AC-5 | Required | Separation of duties |
| AC-6 | Required | Least privilege |
| AC-7 | Required | Unsuccessful logon attempts lockout |
| AC-8 | Required | System use notification (banner) |
| AC-14 | Required | Permitted actions without auth |
| AC-17 | Required | Remote access controls |
| AC-18 | Required | Wireless access restrictions |
| AC-19 | Required | Mobile device access |
| AC-20 | Required | Use of external systems |

### Audit and Accountability (AU)

| Control | Moderate | Implementation |
|---------|----------|----------------|
| AU-2 | Required | Audit event types defined |
| AU-3 | Required | Content of audit records |
| AU-4 | Required | Audit log storage capacity |
| AU-5 | Required | Response to audit failures |
| AU-6 | Required | Audit record review/analysis |
| AU-7 | Required | Audit reduction/report generation |
| AU-8 | Required | Time stamps (NTP sync) |
| AU-9 | Required | Protection of audit info |
| AU-11 | Required | Audit record retention |
| AU-12 | Required | Audit record generation |

### System and Communications Protection (SC)

| Control | Moderate | Implementation |
|---------|----------|----------------|
| SC-7 | Required | Boundary protection |
| SC-8 | Required | Transmission confidentiality |
| SC-12 | Required | Cryptographic key management |
| SC-13 | Required | Cryptographic protection |
| SC-28 | Required | Protection at rest |
| SC-39 | Required | Process isolation |

---

## SonarQube Quality Gates

### Defense-Strict Profile (Recommended for CMMC/NIST)

```yaml
quality_gate: defense-strict
conditions:
  - metric: new_security_hotspots_reviewed
    operator: LESS_THAN
    error: 100
  - metric: new_security_rating
    operator: GREATER_THAN
    error: 1  # Must be A
  - metric: new_reliability_rating
    operator: GREATER_THAN
    error: 1  # Must be A
  - metric: new_maintainability_rating
    operator: GREATER_THAN
    error: 1  # Must be A
  - metric: new_coverage
    operator: LESS_THAN
    error: 80  # Min 80% coverage
  - metric: new_duplicated_lines_density
    operator: GREATER_THAN
    error: 3  # Max 3% duplication
  - metric: new_blocker_violations
    operator: GREATER_THAN
    error: 0
  - metric: new_critical_violations
    operator: GREATER_THAN
    error: 0
```

### HIPAA Profile

```yaml
quality_gate: hipaa-compliant
conditions:
  - metric: new_security_hotspots_reviewed
    operator: LESS_THAN
    error: 100
  - metric: new_security_rating
    operator: GREATER_THAN
    error: 1
  - metric: new_blocker_violations
    operator: GREATER_THAN
    error: 0
  - metric: new_critical_violations
    operator: GREATER_THAN
    error: 0

custom_rules:
  - pii_logging_check
  - phi_encryption_check
  - audit_logging_check
```

---

## Architecture Standards

### MOSA (DoD Instruction 5000.88)

| Requirement | Verification |
|-------------|--------------|
| Use open interface standards | Architecture review: no proprietary protocols |
| Document all interfaces per MIL-STD-31000 | Interface documentation exists |
| Enable component substitution | Substitutability analysis |
| Avoid vendor lock-in | Technology inventory review |
| Modular design | Component coupling analysis |

**Interface Standards for MOSA:**
- REST APIs: OpenAPI 3.1
- Async: AsyncAPI 2.6
- Data: JSON Schema
- Documentation: MIL-STD-31000 / IEEE 830

### FACE (Future Airborne Capability Environment)

| Conformance Level | Requirements |
|-------------------|--------------|
| Level 1 | Uses FACE Data Model |
| Level 2 | Level 1 + POSIX/ARINC 653 APIs |
| Level 3 | Level 2 + Documented interfaces |

**Segments:**
- Operating System Segment (OSS)
- I/O Services Segment (IOSS)
- Platform-Specific Services Segment (PSSS)
- Transport Services Segment (TSS)
- Portable Components Segment (PCS)

---

## Security Architecture Patterns

### Zero Trust (NIST SP 800-207)

| Tenet | Implementation |
|-------|----------------|
| All data sources are resources | Asset inventory |
| All communication is secured | mTLS everywhere |
| Access is per-session | No persistent connections |
| Access is determined by dynamic policy | Real-time policy evaluation |
| Monitor and measure | Continuous monitoring |
| Authentication is dynamic and strict | Strong MFA |
| Collect info about asset state | Device posture checking |

### Container Security Stack

| Layer | Tool Options | Purpose |
|-------|--------------|---------|
| Runtime | gVisor, Kata Containers, Firecracker | Isolation |
| Policy | OPA/Gatekeeper, Kyverno | Admission control |
| Monitoring | Falco, Sysdig, Aqua | Runtime detection |
| Scanning | Trivy, Anchore, Snyk | Image vulnerability |
| Registry | Harbor, Nexus | Secure image storage |
| Signing | Sigstore, Notary | Image verification |

---

## Safety Standards

### DO-178C Design Assurance Levels

| DAL | Failure Condition | Rigor |
|-----|-------------------|-------|
| A | Catastrophic | Most rigorous |
| B | Hazardous | Very rigorous |
| C | Major | Moderate |
| D | Minor | Low |
| E | No effect | Minimal |

**Key Objectives:**
- Requirements traceability
- Design documentation
- Code standards compliance
- Verification coverage
- Configuration management

### ISO 26262 ASIL Levels

| ASIL | Severity | Exposure | Controllability |
|------|----------|----------|-----------------|
| D | Highest | Highest | Lowest |
| C | High | High | Low |
| B | Moderate | Moderate | Moderate |
| A | Low | Low | High |

---

## Quick Reference: Control to Phase Mapping

| Control Type | Phase 8 | Phase 10 | Phase 11 |
|--------------|---------|----------|----------|
| SAST findings | Block on Critical/High | - | - |
| SCA vulnerabilities | Block on Critical | - | - |
| Code coverage | Min threshold | - | - |
| Security hotspots | 100% reviewed | - | - |
| Penetration test | - | Required (if mandated) | - |
| Compliance evidence | - | Collected | Verified |
| DAST scan | - | Required (if mandated) | - |
| Security sign-off | - | Required | Required |
