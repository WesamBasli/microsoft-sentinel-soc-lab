# INV-002 - Suspicious PowerShell Execution Investigation

## 1. Investigation Overview

- Analyst: Wesam Basli
- Investigation date: 2026-12-31
- Detection: DET-002
- Sentinel incidents: 2 and 5
- Severity: Medium
- MITRE ATT&CK: T1059.001 - PowerShell
- Data sources: SecurityIncident, SecurityAlert, Event (Sysmon)
- Endpoint: vm-sentinel-win
- Account: vm-sentinel-win\labadmin
- Final classification: Benign Positive
- Final status: Closed

## 2. Executive Summary

Microsoft Sentinel identified suspicious PowerShell execution
associated with encoded commands, execution policy bypass,
and hidden window indicators.

Eight alert records across two incidents were correlated with
six unique PowerShell process creation events.

The investigation confirmed that the observed activity was
consistent with authorized laboratory simulations.

Two processes generated repeated alerts. An independent
threat hunt found no additional unalerted matching processes
within the investigated host and time windows.

## 3. Investigation Objectives

- Identify the processes responsible for each alert.
- Correlate Sentinel alerts with original Sysmon telemetry.
- Validate PowerShell command-line detection indicators.
- Distinguish unique executions from repeated alerts.
- Analyze ingestion and alert-generation latency.
- Investigate historical alert duplication.
- Independently evaluate scoped detection coverage.
- Document incident classification and closure.

## 4. Alert and Process Inventory

| Incident | Unique Processes | Alerts | Excess Alerts |
|----------|------------------|--------|---------------|
| 2        | 1                | 1      | 0             |
| 5        | 5                | 7      | 2             |
| Total    | 6                | 8      | 2             |

All six investigated processes were correlated with
Sysmon Event ID 1 process creation telemetry.

Each investigated process had one matching raw Sysmon record
within the queried time windows.

All six processes executed under the labadmin account
on vm-sentinel-win. Both the process and parent process
images were powershell.exe.

## 5. Detection Indicator Analysis

| Indicator Combination | Unique Processes | Alerts |
|-----------------------|------------------|--------|
| Encoded command only  | 3                | 3      |
| Bypass and hidden     | 2                | 3      |
| Combined indicators   | 1                | 2      |

Encoded PowerShell commands and concealed execution indicators
are suspicious behaviors but do not independently establish
malicious intent.

The observed processes were consistent with controlled
laboratory detection simulations.

## 6. Process Timeline

All timestamps are UTC.

| Process Time | Incident | Detection Reason | Alerts |
|--------------|----------|------------------|--------|
| 2026-12-30 02:13:51.609 | 2 | Bypass and hidden window | 1 |
| 2026-12-30 23:30:07.474 | 5 | Encoded command | 1 |
| 2026-12-30 23:30:51.521 | 5 | Bypass and hidden window | 2 |
| 2026-12-30 23:30:52.555 | 5 | Combined indicators | 2 |
| 2026-12-30 23:38:06.382 | 5 | Encoded command | 1 |
| 2026-12-31 00:02:39.733 | 5 | Encoded command | 1 |

## 7. Duplicate Alert Analysis

Two unique processes generated two alerts each.

The repeated alerts represented the same ProcessGuid values
rather than separate observed process executions.

- Total alerts: 8
- Unique processes: 6
- Excess alerts: 2
- Excess alert proportion: 25 percent
- Processes affected by duplication: 2 of 6

The raw telemetry investigation identified one matching
Sysmon process creation record for each affected process.

This finding did not support raw telemetry duplication
as the explanation for the repeated alerts.

## 8. Ingestion and Alert Latency

| Measurement | Process A | Process B |
|-------------|-----------|-----------|
| Ingestion delay | 42 seconds | 41 seconds |
| First alert after ingestion | 323 seconds | 323 seconds |
| Second alert after ingestion | 630 seconds | 630 seconds |
| Interval between alerts | 307 seconds | 307 seconds |

The observed 307-second interval was consistent with
approximately five-minute scheduled analytics evaluations.

Historical alert metadata indicated a 15-minute query period.

The exact ingestion freshness expression used in the current
DET-002 query was not identified in the archived query metadata.

These findings suggest overlapping scheduled evaluations as
a possible explanation for historical repeated alerts.

The precise historical root cause was not conclusively verified.

## 9. Detection Engineering Improvements

The current DET-002 scheduled query implements:

- A 15-minute event lookback.
- A five-minute rule frequency.
- Ingestion-time freshness filtering.
- ProcessGuid-based deduplication within each host.
- Explicit PowerShell execution indicator matching.
- Structured detection reasons.

The current detection passed all 13 synthetic regression cases,
including duplicate process handling and old ingestion exclusion.

The production query also executed successfully during live
query validation.

These results validate the tested query behavior but do not
independently establish elimination of every possible duplicate
across future scheduled executions.

## 10. Proactive Threat Hunting

An independent historical Sysmon hunt was performed against
vm-sentinel-win using the DET-002 indicator combinations.

Investigation windows (UTC):

- 2026-12-30 02:10 through 02:18
- 2026-12-30 23:25 through 2026-12-31 00:08

The hunt correlated matching process creation events
with historical Microsoft Sentinel alerts.

| Coverage Metric | Result |
|-----------------|--------|
| Unique matching processes | 6 |
| Processes with observed alerts | 6 |
| Unalerted matching processes | 0 |
| Scoped detection coverage | 100 percent |

Coverage applies only to the investigated host, time windows,
available telemetry, and selected detection indicators.

It does not represent universal PowerShell threat detection
coverage or coverage against unknown evasion techniques.

## 11. Incident Disposition

Incident 2:
- Status: Closed
- Classification: Benign Positive
- One unique process and one corresponding alert.

Incident 5:
- Status: Closed
- Classification: Benign Positive
- Five unique processes and seven corresponding alerts.
- Two excess alerts identified and investigated.

Both incidents were associated with authorized laboratory
testing. No additional containment action was required
for the investigated simulations.

## 12. Recommendations

- Continue monitoring alert frequency and duplication.
- Maintain ingestion-aware detection logic.
- Retain ProcessGuid as a process correlation identifier.
- Re-run regression tests following detection modifications.
- Validate scheduled alert behavior with controlled simulations.
- Review PowerShell script block logging as an additional
  source of investigation context.

## 13. Evidence References

- Screenshot 330: PowerShell incident alert inventory
- Screenshot 331: Unique process and repeated alert analysis
- Screenshot 332: Raw Sysmon process correlation
- Screenshot 333: Ingestion and alert latency analysis
- Screenshot 334: Historical analytics query metadata
- Screenshot 335: Proactive PowerShell threat hunt
- Screenshot 336: Incident 2 closure
- Screenshot 337: Incident 5 closure

Supporting artifacts:

- detections/kql/DET-002-Scheduled.kql
- validation/test-cases/DET-002-Regression.kql

## 14. Final Conclusion

The investigation successfully correlated eight Sentinel
alerts with six unique PowerShell executions, identified
historical alert duplication, measured ingestion latency,
and confirmed complete detection coverage within the
defined threat-hunting scope.

Both incidents were closed as Benign Positive following
investigation of the authorized laboratory activity.

Investigation status: COMPLETE
