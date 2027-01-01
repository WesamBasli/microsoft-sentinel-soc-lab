# Microsoft Azure and Sentinel
# Threat Detection and Incident Response

## Final Technical Report

**Author:** Wesam Basli
**Completion date:** January 1, 2027
**Project type:** Independent cybersecurity home laboratory
**Environment:** Authorized Azure security operations laboratory

## 1. Executive Summary

This project implemented an integrated cloud security
operations environment using Microsoft Azure, Microsoft
Sentinel, Azure Monitor, Terraform, Kusto Query Language,
PowerShell, and Azure Logic Apps.

The laboratory demonstrates the security operations
lifecycle from telemetry collection and detection
engineering through incident investigation, security
monitoring, and automated incident triage.

The implementation emphasizes infrastructure as code,
repeatable detection validation, cross-source correlation,
least-privilege authorization, and human-controlled
incident response.

## 2. Technical Achievements

| Deliverable | Result |
|---|---|
| Custom Microsoft Sentinel analytics rules | 6 |
| Detection KQL query files | 12 |
| Analytics rule JSON configurations | 6 |
| Detection metadata YAML files | 6 |
| Automated detection validation checks | 139/139 passed |
| Synthetic regression test cases | 67/67 passed |
| Controlled integrity failure test | Passed |
| PowerShell validation framework scripts | 4 |
| Authorized threat emulation scripts | 6 |
| Documented SOC investigations | 5 |
| SOC workbook query panels | 14 |
| SOAR validation scenarios | 3/3 passed |
| Successful Logic App executions | 2/2 |
| Sanitized configuration exports | 3 |

## 3. Cloud Infrastructure and Telemetry

The laboratory was hosted in Microsoft Azure using a
Windows Server 2022 virtual machine, Azure networking,
Log Analytics, and Microsoft Sentinel.

Terraform was used to configure portions of the environment,
with additional configuration performed through Azure
management interfaces.

Azure Monitor Agent and Data Collection Rules supported
centralized endpoint telemetry collection.

Three principal detection telemetry tables were used:

| Table | Security telemetry |
|---|---|
| SecurityEvent | Windows security auditing |
| Event | Sysmon operational events |
| AzureActivity | Azure control-plane activity |

This architecture supported investigation of both endpoint
security events and cloud resource management operations.

See Project-Architecture.md for the logical architecture.

## 4. Detection Engineering

Six custom detection rules were developed using KQL.

| ID | Detection capability |
|---|---|
| DET-001 | Repeated authentication failures followed by success |
| DET-002 | Suspicious PowerShell process execution |
| DET-003 | Local administrator membership modifications |
| DET-004 | Azure NSG security rule modifications |
| DET-005 | Cloud-to-endpoint activity correlation |
| DET-006 | Windows security audit log clearing |

Detection artifacts were organized into investigation
queries, scheduled analytics queries, JSON analytics rule
configurations, and YAML detection metadata.

The detection logic incorporates event correlation,
time-window constraints, entity extraction, structured
event parsing, and detection-specific filtering.

DET-005 provides cross-source correlation between Azure
VM management operations and suspicious endpoint
PowerShell execution.

## 5. Automated Detection Validation

A repeatable PowerShell validation framework was developed
to test detection artifacts and execute KQL queries through
the Azure Monitor Logs API.

The framework uses Azure CLI authentication without
embedding credentials or access tokens.

### Validation Results

| Validation stage | Passed | Total |
|---|---:|---:|
| SHA-256 regression integrity verification | 12 | 12 |
| Static artifact validation | 54 | 54 |
| Synthetic regression testing | 67 | 67 |
| Live production-query execution | 6 | 6 |
| Total | 139 | 139 |

### Regression Coverage

| Detection | Passed | Total |
|---|---:|---:|
| DET-001 | 8 | 8 |
| DET-002 | 13 | 13 |
| DET-003 | 9 | 9 |
| DET-004 | 12 | 12 |
| DET-005 | 16 | 16 |
| DET-006 | 9 | 9 |
| Total | 67 | 67 |

The regression suites evaluate positive and negative
scenarios, temporal boundaries, duplicate events,
ingestion delays, event parsing, identity enrichment,
resource extraction, and multi-source correlation.

### Controlled Failure Handling

A separate negative test intentionally introduced an
integrity mismatch into an isolated regression artifact.

The framework detected the mismatch, stopped the
validation pipeline, skipped subsequent stages, and
returned a nonzero exit code.

The original detection artifacts and Azure environment
remained unchanged.

This test was separate from the 139 successful master
validation checks.

## 6. Controlled Threat Emulation

Authorized laboratory scripts were created to generate
security-relevant activity and evaluate detection behavior.

The scripts supported validation of authentication
correlation, PowerShell execution, privileged membership
changes, NSG modifications, and cross-source correlation.

No external systems were targeted.

DET-006 was evaluated using synthetic regression fixtures
and a temporary test analytics configuration.

Actual Windows audit log clearing was intentionally
not performed.

Live Event ID 1102 ingestion and execution of the
permanent DET-006 scheduled rule against a corresponding
positive event remain unverified.

## 7. SOC Investigations

Five detailed investigation reports were produced.

| Investigation | Subject |
|---|---|
| INV-001 | Authentication activity |
| INV-002 | Suspicious PowerShell |
| INV-003 | Privileged membership changes |
| INV-004 | Azure NSG security modifications |
| INV-005 | Cloud-to-endpoint correlation |

Investigations incorporated security telemetry analysis,
event timelines, entity context, detection validation,
risk assessment, and documented incident disposition.

The cross-source investigation identified a temporal
association of approximately 14.677 seconds between
the investigated cloud and endpoint activities.

This observation establishes temporal correlation,
not independent proof of causation.

The controlled laboratory incidents were classified
and closed by a human analyst.

## 8. SOC Monitoring Workbook

A centralized Azure Workbook was developed to provide
security operations visibility.

The workbook contains 14 query panels, a descriptive
header, and a configurable time-range parameter.

Monitoring capabilities include:

- Incident and alert metrics.
- Incident severity distribution.
- Historical alert activity.
- Successful and failed authentication.
- Top accounts by failed authentication.
- Suspicious PowerShell execution.
- Local administrator membership modifications.
- Windows audit integrity monitoring.
- Azure NSG rule modifications.
- Azure VM management operations.
- Cross-source correlation.
- Telemetry ingestion health.
- Detection coverage inventory.

The workbook was validated with multiple time-range
selections.

At the recorded Phase 11 validation snapshot, the
incident overview reported seven incidents and
14 associated alerts, with no open incidents.

These figures represent a historical laboratory
snapshot rather than production SOC activity.

## 9. Automated Incident Response

The SOAR implementation integrates Microsoft Sentinel
with an Azure Logic Apps Consumption playbook.

| Component | Configuration |
|---|---|
| Automation rule | AUTO-001 |
| Playbook | pb-sentinel-incident-triage |
| Authentication | System-assigned managed identity |
| Incident authorization | Microsoft Sentinel Responder |
| Trigger | Newly created incident |
| Final scope | Six custom analytics rules |

The playbook dynamically collects incident context,
creates an investigation comment, evaluates severity,
and creates an analyst investigation task.

High and Medium severity incidents are routed to a
priority investigation task. Other severity values
are routed to a standard investigation task.

The workflow does not automatically contain resources,
disable accounts, or close incidents.

### SOAR Test Results

| Scenario | Expected outcome | Observed outcome | Result |
|---|---|---|---|
| Medium severity | Priority task | Priority task | PASS |
| Informational severity | Standard task | Standard task | PASS |
| Negative control | No execution | No execution observed | PASS |

The two positive workflow executions succeeded in
1.17 seconds and 1.04 seconds respectively.

Mean successful workflow execution time: 1.105 seconds.

These measurements represent workflow runtime only,
not total detection-to-response latency.

The negative control confirmed the temporary
title-based scope during the observation period.

After validation, the automation rule was configured
to cover the six custom analytics rules.

The final scope was verified through configuration
inspection and export, but not through another
newly generated analytics incident.

## 10. Incident Lifecycle Summary

Before SOAR validation, seven laboratory incidents
had been recorded, including the temporary DET-006
validation incident.

The three manual SOAR validation incidents contained
no associated detection alerts.

Across the recorded laboratory lifecycle:

| Metric | Result |
|---|---:|
| Pre-SOAR incidents | 7 |
| SOAR validation incidents | 3 |
| Total recorded laboratory incidents | 10 |
| Associated alerts before SOAR | 14 |
| Associated alerts added by SOAR tests | 0 |
| Open incidents at final closure checkpoint | 0 |

These results reflect authorized laboratory testing,
not ten confirmed real-world security compromises.

## 11. Security and Configuration Management

The laboratory incorporated the following safeguards:

- Scoped Azure role-based access control.
- Managed identity authentication.
- Explicit playbook invocation permission.
- Human-controlled containment and closure.
- Restricted automation scope during validation.
- Terraform state and credential exclusion.
- SHA-256 artifact integrity verification.
- Private preservation of original configuration exports.
- Sanitization of public configuration references.

Three configuration exports were prepared:

- SOC-Operations-and-Detection-Monitoring.json
- pb-sentinel-incident-triage.json
- AUTO-001-SOC-Incident-Triage.json

The automation rule export uses parameterized
environment-specific resource references.

The Logic App and workbook exports use example
environment identifiers where applicable.

Configuration exports were structurally validated
but were not redeployed into another Azure environment.

## 12. Limitations

This is an independent laboratory rather than a
production enterprise SOC deployment.

The following limitations remain:

- Synthetic regression tests do not independently prove
  semantic equivalence with production detection logic.
- Static validation is not full ARM or YAML schema
  validation.
- Successful live-query execution does not establish
  positive scheduled detection for every analytics rule.
- Actual Windows audit log clearing was not performed.
- High and Low SOAR severity routes were not tested
  independently during controlled validation.
- The final permanent automation scope was not
  exercised by a newly generated analytics incident.
- Cross-source temporal correlation does not establish
  causation by itself.
- SOAR runtime measurements exclude upstream detection
  and incident creation latency.
- External CI/CD orchestration was not deployed.
- Sanitized configuration exports were not independently
  redeployed into a new environment.

## 13. Future Enhancements

Potential extensions include:

- GitHub Actions-based detection validation.
- Expanded identity and cloud security telemetry.
- Additional multi-stage correlation detections.
- Independent production-like regression deployments.
- SOAR error handling and duplicate task prevention.
- Approval-based containment workflows.
- Operational detection and response latency metrics.
- Validation of sanitized deployment templates in a
  separate Azure environment.

## 14. Supporting Documentation

- Project-Architecture.md
- DET-001-Live-Validation.md
- DET-002-Live-Validation.md
- DET-003-Live-Validation.md
- DET-004-Live-Validation.md
- DET-005-Live-Validation.md
- DET-006-Validation.md
- Phase-09-Automated-Detection-Validation.md
- Phase-10-SOC-Investigations-and-Threat-Hunting.md
- Phase-11-SOC-Monitoring-and-Security-Workbooks.md
- Phase-12-SOAR-and-Automated-Incident-Response.md

Additional evidence is organized under the detections,
infrastructure, threat-emulation, validation,
configuration export, and investigation directories.

## 15. Conclusion

The project demonstrates an integrated cloud security
operations workflow combining infrastructure engineering,
centralized security telemetry, custom detection
engineering, automated validation, SOC investigations,
monitoring dashboards, and automated incident triage.

All 139 checks in the recorded master detection
validation run passed. The controlled integrity failure
test and all three SOAR validation scenarios also
produced their expected outcomes.

The implementation provides practical experience with
Microsoft Sentinel, Azure infrastructure, KQL, Terraform,
PowerShell, managed identity, Azure RBAC, and Azure
Logic Apps.

Human authority over incident investigation,
classification, containment, and closure was maintained
throughout the automated response design.