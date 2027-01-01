# Phase 10 - SOC Investigations and Threat Hunting

## 1. Phase Overview

- Project: Microsoft Azure and Sentinel Threat Detection Lab
- Analyst: Wesam Basli
- Completion date: 2026-12-31
- Phase: 10 of 13
- Objective: Evidence-driven SOC investigations,
  proactive threat hunting, and incident disposition.

This phase extended the detection engineering and automated
validation work completed in earlier project phases.

Five formal investigations were performed across six
laboratory-generated Microsoft Sentinel incidents.

A separate synthetic DET-006 incident was retained as
evidence of incident-generation validation.

## 2. Final Incident Inventory

| Incident | Detection | Alerts | Status | Classification |
|----------|-----------|--------|--------|----------------|
| 1 | DET-001 | 1 | Closed | BenignPositive |
| 2 | DET-002 | 1 | Closed | BenignPositive |
| 3 | DET-003 | 1 | Closed | BenignPositive |
| 4 | DET-004 | 1 | Closed | BenignPositive |
| 5 | DET-002 | 7 | Closed | BenignPositive |
| 6 | DET-005 | 2 | Closed | BenignPositive |
| 7 | TEST-DET-006 | 1 | Closed | BenignPositive |

Final validation metrics:

- Original laboratory incidents investigated: 6
- Original associated alerts investigated: 13
- Separate synthetic incident: 1
- Total incidents closed: 7 of 7
- Total associated alert records: 14
- Remaining open incidents in the investigated set: 0
- Formal investigation reports: 5

## 3. Investigation Report Inventory

| Investigation | Detection | Incident Numbers |
|---------------|-----------|------------------|
| INV-001 | DET-001 | 1 |
| INV-002 | DET-002 | 2 and 5 |
| INV-003 | DET-003 | 3 |
| INV-004 | DET-004 | 4 |
| INV-005 | DET-005 | 6 |

Reports are maintained under the 05-Investigations directory.

## 4. INV-001 - Authentication Investigation

Key findings:

- Five failed interactive logons followed by success.
- Independent negative test with four failed logons.
- Successful authentication event correlation.
- Detection threshold behavior validated.
- Both temporary accounts had account deletion evidence.
- No source IP was available for the observed interactive
  authentication events.

Investigation outcome: Benign Positive.

## 5. INV-002 - PowerShell Investigation

Key findings:

- Eight alerts across two incidents.
- Six unique suspicious PowerShell processes.
- Two excess alert records.
- Six of six matching processes had observed alerts within
  the selected proactive hunting scope.
- Raw Sysmon process creation events independently verified.
- Repeated alert timing and historical query metadata analyzed.

The precise historical duplicate alert cause was not
conclusively established.

Investigation outcome: Benign Positive.

## 6. INV-003 - Privileged Membership Investigation

Key findings:

- Complete account creation and deletion lifecycle reconstructed.
- Administrative group membership addition and removal verified.
- Detected account membership duration: 12 milliseconds.
- Detected account lifetime: 49 milliseconds.
- Six historical privileged group additions identified.
- Cleanup verified for all six investigated accounts.
- Five unmatched events preceded the observed successful
  DET-003 analytics rule write.
- Subsequent controlled test generated a matching alert.

The historical enabled state was not independently established.

Earlier unmatched events were not classified as confirmed
false negatives.

Investigation outcome: Benign Positive.

## 7. INV-004 - Azure NSG Modification Investigation

Key findings:

- Twenty-nine Azure Activity records correlated into
  12 distinct observed operations.
- Eleven successful operations and one failure identified.
- Original firewall configuration recovered.
- Requested access behavior: Deny.
- Protocol and direction: Inbound TCP.
- Source range: 192.0.2.0/24.
- Destination port: 65000.
- Priority: 4000.
- Temporary NSG deletion verified.
- Six successful individual security rule operations identified.
- Five unmatched operations preceded the first observed
  successful DET-004 analytics rule write.

The complete effective firewall configuration and actual
network traffic impact were not independently established.

Investigation outcome: Benign Positive.

## 8. INV-005 - Cloud-to-Endpoint Correlation Investigation

Key findings:

- Two alerts associated with one unique cloud-operation
  and endpoint-process correlation pair.
- Successful Azure Serial Console operation verified.
- Suspicious encoded PowerShell execution followed
  connection success by 14.677 seconds.
- Exact VM resource identity match confirmed.
- Cloud correlation identifier match confirmed.
- Three independent process creation records reconstructed.
- High-integrity execution and terminal session ID 0 observed.
- Cross-source telemetry arrival gap: 411.522 seconds.
- Seven candidate correlations across four unique processes.
- Three unmatched processes preceded the observed
  successful DET-005 analytics rule write.

Temporal association and process ancestry provide
investigative context but do not independently establish
causation.

Investigation outcome: Benign Positive.

## 9. Consolidated Detection Latency Measurements

| Detection | Ingestion Delay | Total First Alert Latency |
|-----------|-----------------|---------------------------|
| DET-002 repeated processes | 41-42 sec | Approx. 365 sec |
| DET-003 | 18 sec | 567 sec |
| DET-004 | 131.678 sec | 516.819 sec |
| DET-005 endpoint | 51.863 sec | 743.773 sec |
| DET-005 cloud success | 478.062 sec | Same correlated alert |

DET-005 required both endpoint and cloud telemetry.

Its first alert was generated 280.388 seconds after
the investigated correlation pair became available.

These measurements represent individual controlled
observations and are not general platform benchmarks.

## 10. Alert Quality and Duplication Analysis

| Detection | Alerts | Unique Output Entities | Excess Alerts |
|-----------|--------|------------------------|---------------|
| DET-002 | 8 | 6 processes | 2 |
| DET-005 | 2 | 1 correlation pair | 1 |

Three excess alert records were identified across these
two investigated detections.

Repeated alert intervals were consistent with scheduled
analytics evaluations.

Raw telemetry correlation and historical query metadata
were investigated.

The precise historical duplication causes were not
conclusively established.

Current ingestion-aware detection logic and regression
tests provide supporting validation for the revised queries.

## 11. Deployment-Aware Threat Hunting

| Detection | Historical Match Result | Post-Write Match Result |
|-----------|-------------------------|-------------------------|
| DET-002 | 6/6 processes | Not separately measured |
| DET-003 | 1/6 additions | 1/1 addition |
| DET-004 | 1/6 rule operations | 1/1 rule operation |
| DET-005 | 1/4 processes | 1/1 process |

Historical hunting scopes differed by detection.

The figures must not be aggregated into a universal
detection coverage percentage.

The successful analytics rule writes found through
Azure Activity support a development-stage explanation
for earlier unmatched events.

Rule write records alone do not prove the complete
historical enabled state.

Post-write samples contained one observed qualifying
event or process per relevant detection.

## 12. Data Sources and Investigative Techniques

Data sources:

- SecurityIncident
- SecurityAlert
- SecurityEvent
- Event - Windows Sysmon
- AzureActivity

Investigative techniques:

- Incident and alert correlation.
- Dynamic alert metadata extraction.
- Windows event lifecycle reconstruction.
- Sysmon XML parsing.
- ProcessGuid-based process ancestry analysis.
- Azure resource identity normalization.
- Cloud control-plane operation correlation.
- Operation status aggregation and deduplication.
- Historical firewall configuration analysis.
- Ingestion latency measurement.
- Independent proactive threat hunting.
- Deployment-aware detection coverage assessment.
- Evidence-based incident classification.

## 13. DET-006 Validation Boundary

DET-006 detects Windows Security Event ID 1102,
associated with security audit log clearing.

The production detection query passed automated validation.

Synthetic regression testing and a separate synthetic
incident-generation validation were completed.

Actual Windows Security log clearing was not performed.

The synthetic TEST-DET-006 incident must not be represented
as an observed production audit log clearing incident.

## 14. Evidence and Documentation

Phase 10 evidence references: screenshots 323 through 363.

Formal investigation reports:

- INV-001-Authentication-Investigation.md
- INV-002-PowerShell-Investigation.md
- INV-003-Privileged-Membership-Investigation.md
- INV-004-Azure-NSG-Investigation.md
- INV-005-Cross-Source-Correlation-Investigation.md

Final incident closure verification:

- Screenshot 363
- All seven investigated and synthetic incidents closed.
- All seven classified BenignPositive.

## 15. Limitations and Lessons Learned

- Suspicious indicators do not independently prove malicious intent.
- Temporal association does not establish causal relationships.
- Missing matching alerts do not automatically establish
  detection failures.
- Historical deployment state must be considered.
- Multiple raw activity records can represent one operation.
- Cloud telemetry may arrive significantly later than endpoint
  telemetry.
- Detection readiness should account for asynchronous sources.
- Regression tests do not prove universal detection effectiveness.
- Individual latency observations are not platform benchmarks.
- Authorized laboratory activity must be distinguished from
  genuine malicious incidents.

## 16. Phase Completion Statement

Phase 10 successfully completed five formal investigations
covering six laboratory-generated Microsoft Sentinel incidents.

All related laboratory incidents were investigated,
classified, documented, and closed.

The separate synthetic DET-006 validation incident was
also verified as closed.

The project now contains documented evidence of SOC
investigations, advanced KQL threat hunting, cloud and
endpoint correlation, alert quality analysis, and
quantitative detection latency assessment.

Phase 10 status: COMPLETE

Next phase:
Phase 11 - SOC Monitoring and Security Workbooks
