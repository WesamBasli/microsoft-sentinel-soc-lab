# Phase 11 - SOC Monitoring and Security Workbooks

## 1. Objective

Design, deploy, validate, and export a custom Microsoft Sentinel
security operations workbook that provides centralized visibility
into incident activity, endpoint security telemetry, Azure
control-plane operations, cross-source correlations, and telemetry
ingestion performance.

The workbook translates detection engineering and investigation
capabilities developed in earlier phases into a consolidated SOC
monitoring interface.

## 2. Deployment Configuration

| Component | Configuration |
|---|---|
| Workbook | SOC Operations and Detection Monitoring |
| Platform | Microsoft Azure Workbooks |
| SIEM | Microsoft Sentinel |
| Workspace | law-sentinel-lab |
| Resource Group | rg-sentinel-lab |
| Deployment Region | West US 2 |
| Query Language | Kusto Query Language (KQL) |
| Default Monitoring Period | Last 7 days |
| Query Visualizations | 14 |
| Total Workbook Items | 16 |

The workbook uses a shared TimeRange parameter to dynamically
control the monitoring period across its query visualizations.

Resource tags:

- Environment: Lab
- Project: Microsoft-Sentinel-Lab
- Purpose: Cybersecurity-Training

## 3. Workbook Architecture

The workbook integrates five principal Log Analytics tables:

- SecurityIncident: Sentinel incident records and classifications.
- SecurityAlert: Historical security alert activity.
- SecurityEvent: Windows authentication, privileged group
  membership, and audit integrity events.
- Event: Sysmon endpoint process creation telemetry.
- AzureActivity: Azure subscription control-plane operations.

The workbook organizes these sources into five monitoring areas:

1. SOC incident and detection monitoring.
2. Windows authentication and endpoint monitoring.
3. Azure cloud security monitoring.
4. Cross-source security correlation.
5. Telemetry ingestion and detection activity monitoring.

## 4. Workbook Visualization Inventory

| Panel | Visualization | Purpose |
|---|---|---|
| SOC Incident Overview | Tiles | Incident and associated alert counts |
| Associated Alerts by Detection | Categorical bar chart | Alert distribution across detections |
| Incident Severity Distribution | Pie chart | Incident severity breakdown |
| Historical Alert Activity Trend | Line chart | Historical security alert activity |
| Authentication Activity | Line chart | Successful and failed Windows logons |
| Top Accounts by Failed Logons | Grid | Authentication failure investigation |
| Suspicious PowerShell Process Monitor | Grid | Suspicious Sysmon process activity |
| Local Administrators Membership Monitor | Grid | Privileged group membership changes |
| Windows Audit Integrity Monitor | Tiles | Selected audit integrity events |
| Azure NSG Security Rule Modification Monitor | Grid | Successful NSG security rule changes |
| Azure VM Management Activity Monitor | Grid | VM management operation activity |
| Cloud-to-Endpoint Correlation Monitor | Grid | Temporal cloud and endpoint correlation |
| Telemetry Ingestion Health | Grid | Telemetry volume and ingestion latency |
| Detection Coverage and Activity Monitor | Grid | Historical activity across the detection inventory |

## 5. SOC Incident Monitoring Results

The seven-day monitoring period produced the following observed
incident metrics:

| Metric | Result |
|---|---:|
| Total incidents | 7 |
| Associated alerts | 14 |
| Open incidents | 0 |
| Closed incidents | 7 |
| Medium severity | 6 |
| Informational severity | 1 |

Incident records were deduplicated using the latest available
record for each IncidentNumber within the selected monitoring period.

Associated alert totals were calculated from incident AlertIds.

These metrics describe incidents represented within the selected
record window. They are not an independent measurement of the
complete live incident queue.

## 6. Detection Activity Results

| Detection | Observed Incidents | Associated Alerts |
|---|---:|---:|
| DET-001 | 1 | 1 |
| DET-002 | 2 | 8 |
| DET-003 | 1 | 1 |
| DET-004 | 1 | 1 |
| DET-005 | 1 | 2 |
| DET-006 | 0 | 0 |
| TEST-DET-006 | 1 | 1 |
| Total | 7 | 14 |

The workbook explicitly separates the temporary synthetic
DET-006 validation rule from the permanent detection inventory.

The actual Windows security log was not cleared during validation.

The detection inventory is manually defined and uses a left outer
join to retain detections without observed incident activity.

Zero observed incidents do not establish whether an analytics
rule is enabled, healthy, or functioning correctly.

## 7. Windows Authentication Monitoring

Observed authentication activity:

| Metric | Result |
|---|---:|
| Successful logon events | 43 |
| Failed logon events | 42 |

Authentication monitoring uses Windows Security Event IDs 4624
and 4625 with selected interactive, network, and remote interactive
logon types.

The workbook also identifies accounts with repeated failed
authentication attempts and includes:

- Target account.
- Endpoint hostname.
- Failed logon count.
- Observed logon types.
- Distinct recorded source IP addresses.
- Missing source IP event count.
- First and last observed failure timestamps.

Missing source IP addresses are explicitly represented and are
not interpreted as evidence of external attacks.

## 8. Endpoint Process Monitoring

Sysmon Event ID 1 process creation records are parsed using KQL
XML processing and dynamic property extraction.

Suspicious PowerShell indicators include:

- Encoded command arguments.
- Execution policy bypass combined with hidden window execution.
- Combined suspicious command-line indicators.

The monitoring query deduplicates process records using the
endpoint hostname and Sysmon ProcessGuid.

It exposes process identifiers, account context, parent process
names, integrity levels, detection reasons, and raw record counts.

Raw command lines are not displayed in the workbook visualization.

These indicators require investigative context and do not
independently establish malicious intent.

## 9. Privileged Group Membership Monitoring

The workbook monitors Windows local Administrators group
membership using Security Event IDs 4732 and 4733.

The built-in Administrators group is identified using its
well-known Windows security identifier.

Account creation events provide additional identity context
for temporary test accounts where matching records are available.

The panel distinguishes between:

- Added to Administrators.
- Removed from Administrators.

Observed test account additions and subsequent removals were
consistent with the controlled threat emulation and cleanup
performed during earlier project phases.

## 10. Windows Audit Integrity Monitoring

| Monitored Activity | Observed Events |
|---|---:|
| Security log clearing | 0 |
| Audit policy changes | 0 |
| Logging service shutdown | 0 |

The workbook monitors Security Event IDs 1102, 4719, and 1100.

No matching events were observed during the selected period.

The absence of these events does not prove that an endpoint
has not been compromised or that its audit configuration is intact.

## 11. Azure NSG Security Monitoring

The NSG monitor queries successful Azure Activity operations
associated with individual network security group rule writes
and deletions.

| Operation | Observed Count |
|---|---:|
| Rule creation or modification | 4 |
| Rule deletion | 2 |
| Total successful operations | 6 |

The visualization extracts NSG and security rule names from
Azure resource paths and deduplicates matching activity records.

Azure caller identities are pseudonymized using truncated
SHA256 hashes to reduce direct exposure of personal identifiers.

Hash-based pseudonymization is not equivalent to complete
anonymization.

The observed results match the historical NSG investigation
conducted during Phase 10.

## 12. Azure VM Management Monitoring

The VM management panel monitors Azure Run Command and
Serial Console operations.

Related activity records are grouped using correlation IDs
where available.

The panel provides:

- First and last observed activity timestamps.
- VM name.
- Management operation category.
- Pseudonymized actor identity.
- Observed operation statuses.
- Observed activity duration.
- Raw record count.

Successful Serial Console operations displayed corresponding
Start and Success records.

Administrative actions are not inherently malicious and must be
evaluated in context.

## 13. Cloud-to-Endpoint Correlation Monitoring

The workbook implements historical cross-source correlation
between successful Azure VM management operations and
suspicious endpoint PowerShell process execution.

Correlation requirements:

- Matching Azure VM resource identifier.
- Successful Azure management operation.
- Suspicious Sysmon PowerShell process.
- Endpoint process timestamp within five minutes of the cloud
  operation timestamp.

Observed correlation results:

| Metric | Result |
|---|---:|
| Unique correlated processes | 6 |
| Candidate operation-process pairs | 9 |
| Correlation window | 5 minutes |
| Shortest observed correlation | 8.998 seconds |
| Confirmed Phase 10 investigation interval | 14.677 seconds |

The 14.677-second interval corresponds to the previously
investigated PowerShell process with Process ID 4716.

The workbook selects the nearest preceding matching cloud
operation for each unique endpoint process while retaining
the candidate operation count.

Unlike the scheduled DET-005 analytics rule, the historical
monitor does not apply the scheduled detection ingestion
freshness gate.

Consequently, historical candidate counts may exceed the
number of actual generated incidents.

Temporal correlation does not independently establish causation.

## 14. Telemetry Ingestion Monitoring

The telemetry health panel uses ingestion_time() and
TimeGenerated to measure observed ingestion latency.

| Data Source | Event Records | Median Delay (s) | P95 Delay (s) |
|---|---:|---:|---:|
| Azure Activity Logs | 260 | 380.15 | 611.04 |
| Sysmon Endpoint Telemetry | 20741 | 45.04 | 940.01 |
| Windows Security Events | 2846 | 151.87 | 1054.32 |
| Total | 23847 | - | - |

All 23,847 records had measurable non-negative ingestion delay
values at the recorded validation checkpoint.

The results demonstrate substantial variation in telemetry
ingestion latency and reinforce the importance of ingestion-aware
scheduled detection logic.

The P95 Windows Security Event delay was approximately
17 minutes and 34 seconds.

This visualization measures historical telemetry availability
and ingestion behavior. It does not independently establish
connector or analytics rule execution health.

Endpoint inactivity may be expected when the lab VM is
intentionally deallocated.

## 15. Workbook Functional Validation

The shared TimeRange parameter was changed from Last 7 days
to Last 24 hours.

| Metric | Last 7 Days | Last 24 Hours |
|---|---:|---:|
| Historical alert activity | 14 | 1 |
| Successful logons | 43 | 4 |
| Failed logons | 42 | 0 |

The alert trend automatically adjusted its displayed time axis
to the narrower monitoring period.

The failed logon, suspicious PowerShell, and privileged group
membership grids returned no matching results within the
24-hour window.

These results validated the dynamic filtering behavior.

Incident snapshot counts remained unchanged because incident
records can be updated after original incident creation.
SecurityIncident TimeGenerated represents record activity
rather than exclusively the incident creation timestamp.

The seven-day monitoring period was restored for normal use.

## 16. Workbook Configuration Export

The original workbook configuration was exported using the
Azure Workbook Advanced Editor.

Export format: Workbook Template.

| Configuration Property | Result |
|---|---|
| Workbook schema | Notebook/1.0 |
| Original export size | 30653 bytes |
| Sanitized export size | 48203 bytes |
| Total items | 16 |
| KQL query items | 14 |
| Markdown text items | 1 |
| Parameter items | 1 |
| Workspace references replaced | 15 |
| Original subscription identifier removed | Passed |
| Original backup integrity | Passed |
| Independent saved-file reference verification | 15/15 |

The original JSON backup is retained outside the public
project repository.

PowerShell was used to:

1. Parse and validate the exported JSON.
2. Inspect potential identifier locations.
3. Generate the original SHA256 integrity hash.
4. Replace environment-specific workspace resource references.
5. Preserve all 14 KQL queries without modification.
6. Validate the sanitized JSON structure.
7. Verify that the original backup remained unchanged.
8. Generate the sanitized configuration SHA256 hash.
9. Independently reread and verify the saved configuration.

Internal workbook parameter GUIDs were intentionally preserved.

The cross-source KQL resource path extraction pattern was
also preserved.

The sanitized file uses placeholder Azure subscription,
resource group, and workspace values.

The sanitized export has been structurally validated but has
not been imported into a separate Azure environment.

Users must configure their own workspace resource references
and ensure that the required data sources and permissions exist.

## 17. Deliverables

### Workbook Configuration

- 04-Configuration-Exports/SOC-Operations-and-Detection-Monitoring.json

### Technical Documentation

- 02-Documentation/Phase-11-SOC-Monitoring-and-Security-Workbooks.md

### Supporting Evidence

Screenshots 364-385 document workbook creation, visualization
configuration, monitoring results, functional testing,
configuration export, and integrity validation.

## 18. Technical Limitations

- Monitoring results depend on the available lab telemetry.
- Monitoring totals change with the selected time range.
- Incident snapshot queries do not independently represent the
  entire current incident queue.
- Historical correlation does not prove causation.
- Detection activity monitoring is not live rule execution
  health monitoring.
- Some queries intentionally limit displayed results.
- Missing telemetry does not prove absence of malicious activity.
- Caller pseudonymization reduces direct identity exposure
  but is not complete anonymization.
- The exported workbook requires environment-specific
  configuration before use elsewhere.
- A project-wide sanitization review remains necessary
  before public repository publication.

## 19. Phase Completion Summary

Phase 11 successfully delivered a custom Microsoft Sentinel
SOC monitoring workbook integrating Windows authentication,
Sysmon process telemetry, privileged group monitoring, Azure
control-plane activity, cross-source correlations, incident
metrics, and ingestion latency measurements.

All 14 visualization queries were executed and their observed
results reviewed.

Dynamic time range filtering was validated using historical
security and endpoint telemetry.

The workbook configuration was exported, structurally validated,
sanitized, and independently checked without modifying the
original deployed configuration.

Phase 11 status: COMPLETE

Next phase:

Phase 12 - Automated Incident Response and Logic Apps

