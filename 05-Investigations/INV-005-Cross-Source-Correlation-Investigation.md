# INV-005 - Cloud-to-Endpoint Activity Correlation Investigation

## 1. Investigation Overview

- Analyst: Wesam Basli
- Investigation date: 2026-12-31
- Detection: DET-005
- Sentinel incident: 6
- Severity: Medium
- Investigation type: Cross-source cloud and endpoint correlation
- Azure VM: vm-sentinel-win01
- Endpoint: vm-sentinel-win
- Endpoint account: vm-sentinel-win\labadmin
- Management operation: Azure Serial Console
- Data sources: SecurityIncident, SecurityAlert, AzureActivity, Event
- Final classification: Benign Positive
- Final status: Closed

## 2. Executive Summary

Microsoft Sentinel generated two alerts associated with
suspicious PowerShell execution temporally correlated with
an Azure Serial Console connection.

The investigation independently verified the original Azure
management operation, exact Azure VM resource identity,
cloud correlation identifier, and Sysmon process creation event.

Both alerts corresponded to one unique endpoint process
and one cloud operation correlation pair.

Extended process ancestry analysis recovered three
independent process creation records.

The investigation identified substantial cloud telemetry
ingestion latency and measured the time at which both
required telemetry sources became available.

A proactive historical hunt identified seven qualifying
candidate correlations across four unique suspicious
PowerShell processes.

Three unmatched processes preceded the observed successful
DET-005 analytics rule write.

The investigated incident was consistent with authorized
laboratory activity and was closed as Benign Positive.

Temporal association does not independently establish causation.

## 3. Investigation Objectives

- Identify associated Azure management operations.
- Validate original cloud and endpoint telemetry.
- Verify exact Azure VM resource identity.
- Verify the cloud operation correlation identifier.
- Reconstruct the endpoint process ancestry.
- Investigate overlapping candidate operations.
- Quantify cross-source telemetry arrival differences.
- Measure correlation readiness and alert latency.
- Investigate historical repeated alerts.
- Evaluate coverage against analytics deployment history.
- Document incident classification and closure.

## 4. Incident Alert Inventory

| Metric | Result |
|--------|--------|
| Incident number | 6 |
| Total alerts | 2 |
| Unique endpoint processes | 1 |
| Unique cloud correlation identifiers | 1 |
| Unique detected correlation pairs | 1 |
| Management type | SerialConsole |

Both alerts referenced the same ProcessGuid and
Azure management operation CorrelationId.

The first alert was generated at 00:15:03.506 UTC.

The second alert was generated at 00:20:08.646 UTC.

Both alerts referenced the process creation event
at 00:02:39.733 UTC on 2026-12-31.

## 5. Azure Management Operation Reconstruction

All timestamps are UTC on 2026-12-31.

| Time | Operation Status |
|------|------------------|
| 00:02:21.228 | Serial Console connection started |
| 00:02:25.056 | Serial Console connection succeeded |
| 00:10:23.118 | Cloud telemetry ingested |

| Measurement | Result |
|-------------|--------|
| Operation duration | 3.828 seconds |
| Start event ingestion delay | 481.890 seconds |
| Success event ingestion delay | 478.062 seconds |

The original Azure Activity records confirmed that the
Serial Console connection operation succeeded.

The cloud operation was associated with the authorized
laboratory Azure account.

Personal account identifiers and public IP addresses
are intentionally excluded from this report.

## 6. Original Endpoint Telemetry Validation

The detected process was independently retrieved from
Sysmon Event ID 1 telemetry.

| Property | Observed Value |
|----------|----------------|
| Endpoint | vm-sentinel-win |
| Azure VM | vm-sentinel-win01 |
| Account | vm-sentinel-win\labadmin |
| Image | powershell.exe |
| Process ID | 4716 |
| Parent image | powershell.exe |
| Parent process ID | 5032 |
| Encoded command | True |
| Execution policy bypass | False |
| Hidden window | False |
| Integrity level | High |
| Terminal session ID | 0 |
| Matching raw records | 1 |

Process creation time: 00:02:39.733 UTC.

Endpoint ingestion time: 00:03:31.596 UTC.

Calculated endpoint ingestion delay: 51.863 seconds.

High integrity was consistent with elevated execution.

The encoded command indicator was validated directly
against the original process command-line telemetry.

## 7. Resource Identity and Correlation Validation

The Azure VM resource identifier was independently extracted
from both the cloud management and endpoint process records.

Both resource identifiers were normalized to lowercase
before comparison.

| Validation | Result |
|------------|--------|
| Exact Azure VM resource ID match | True |
| Alert cloud correlation ID match | True |
| Unique matching raw endpoint records | 1 |
| Cloud-to-process interval | 14.677 seconds |

The correlation satisfied the detection's five-minute
temporal association window.

Exact resource identity matching is more reliable than
correlating solely by computer or virtual machine names.

The verified relationship establishes temporal association
on the same Azure VM but does not independently prove
that the management operation caused the process execution.

## 8. Cross-Source Ingestion Analysis

| Telemetry Source | Ingestion Delay |
|------------------|-----------------|
| Sysmon process creation | 51.863 seconds |
| Azure Serial Console success | 478.062 seconds |

The cloud success telemetry took approximately 9.2 times
longer to arrive than the endpoint process telemetry
in this controlled observation.

Endpoint telemetry was available at 00:03:31.596 UTC.

The required cloud telemetry became available
at 00:10:23.118 UTC.

The pair-specific telemetry readiness timestamp was
therefore 00:10:23.118 UTC.

The endpoint evidence was available approximately
411.522 seconds before the cloud correlation evidence.

This demonstrates the importance of accounting for
asynchronous telemetry arrival in cross-source detections.

## 9. Quantitative Alert Latency

| Measurement | First Alert | Second Alert |
|-------------|-------------|--------------|
| Alert time UTC | 00:15:03.506 | 00:20:08.646 |
| Alert after pair readiness | 280.388 sec | 585.528 sec |
| Total process-to-alert latency | 743.773 sec | 1048.913 sec |

First alert latency breakdown:

- Endpoint ingestion: 51.863 seconds
- Waiting for cloud evidence: 411.522 seconds
- Alert latency after pair readiness: 280.388 seconds
- Total: 743.773 seconds

These measurements distinguish telemetry availability
from subsequent alert-generation latency.

They represent individual observations rather than
general platform performance benchmarks.

## 10. Extended Process Ancestry Investigation

The initial process ancestry search did not recover
independent parent or grandparent creation records.

The historical search window was expanded to include
2026-12-29 through 2026-12-31 00:10 UTC.

The expanded search successfully recovered both records.

| Time UTC | Process | PID | Parent |
|----------|---------|-----|--------|
| 2026-12-30 20:37:44.769 | cmd.exe | 1428 | sacsess.exe |
| 2026-12-30 20:38:11.501 | powershell.exe | 5032 | cmd.exe |
| 2026-12-31 00:02:39.733 | powershell.exe | 4716 | powershell.exe |

The reported sacsess.exe process had PID 232.

Its identity was obtained from the cmd.exe child event;
its own independent process creation record was not
retrieved in the investigated ancestry chain.

All three independently retrieved process creation records:

- Executed under vm-sentinel-win\labadmin.
- Reported High integrity.
- Reported terminal session ID 0.

Only the detected child PowerShell process contained
the encoded command indicator.

The parent PowerShell instance existed more than three
hours before the detected child execution.

The ancestry provides additional context consistent with
the console-related investigation, but does not establish
that the specific later Serial Console connection caused
the child process execution.

## 11. Historical Cross-Source Threat Hunt

Endpoint hunting window:

- 2026-12-30 23:00 UTC
- Through 2026-12-31 00:15 UTC

Cloud operations were searched using an expanded window
to accommodate correlation boundaries and operation completion.

The hunt independently identified qualifying PowerShell
processes and successful Azure management operations.

The following correlation conditions were applied:

- Matching normalized Azure VM resource identity.
- Successful Azure Run Command or Serial Console operation.
- Appropriate operation start or success anchor.
- Suspicious PowerShell execution indicators.
- Process creation within the five-minute correlation window.

The historical hunt intentionally excluded the current
scheduled ingestion freshness gate.

Seven candidate pairs were identified across four unique
suspicious endpoint processes.

All observed candidate pairs involved SerialConsole operations.

| Process Time UTC | Candidate Operations | Alerts |
|------------------|----------------------|--------|
| 2026-12-30 23:30:07.474 | 2 | 0 |
| 2026-12-30 23:30:51.521 | 2 | 0 |
| 2026-12-30 23:30:52.555 | 2 | 0 |
| 2026-12-31 00:02:39.733 | 1 | 2 |
| Total | 7 | 2 |

Four unique endpoint processes were identified.

One process had matching incident-linked DET-005 alerts.

Three processes had no matching incident-linked alerts
within the investigated alert inventory.

The initial historical process-level association rate was
1 of 4, or 25 percent.

The candidate-pair association rate was 1 of 7, or 14.3 percent.

Candidate-pair coverage is not the current detection's
intended output granularity because multiple eligible cloud
operations are consolidated per endpoint process.

## 12. Overlapping Candidate Operation Analysis

Three earlier PowerShell processes each correlated with
two eligible Serial Console management operations.

This finding demonstrates that temporal proximity alone
can produce multiple candidate cloud-to-endpoint associations.

The current DET-005 scheduled query consolidates qualifying
candidate operations per Azure VM resource ID and ProcessGuid.

It also preserves the candidate operation count and selects
a representative association using the latest cloud anchor.

The earliest correlation readiness timestamp is retained
for ingestion-aware freshness filtering.

This design reduces multiple output records attributable
to overlapping qualifying candidate operations.

It does not establish causation between an individual
cloud operation and endpoint execution.

## 13. Historical Analytics Rule Deployment Investigation

The historical DET-005 analytics rule identifier was
retrieved through the alerts associated with Incident 6.

Azure Activity control-plane records were then searched
for the matching analytics rule resource identifier.

Observed successful rule write:

- Operation: Microsoft.SecurityInsights/alertRules/write
- Status: Success
- Time: 2026-12-30 23:59:15.592 UTC

All three earlier unmatched suspicious processes
occurred before this observed analytics rule write.

The successfully detected process occurred approximately
204.141 seconds after the observed rule write.

| Investigation Scope | Matched Processes | Total |
|---------------------|-------------------|-------|
| Before observed rule write | 0 | 3 |
| After observed rule write | 1 | 1 |
| Entire historical window | 1 | 4 |

The findings support a development-stage explanation
for the earlier unmatched processes.

The complete historical analytics rule enabled state
was not independently established.

The unmatched processes are not classified as
confirmed false negatives.

Post-write coverage of 100 percent represents a sample
of one process and is not a general effectiveness measure.

## 14. Historical Duplicate Alert Analysis

| Metric | Result |
|--------|--------|
| Unique detected correlation pairs | 1 |
| Generated alerts | 2 |
| Excess alerts | 1 |
| Excess alert proportion | 50 percent |
| Interval between alerts | 305.140 seconds |
| Historical query period | 30 minutes |

Both alerts were associated with one original Sysmon
process creation record and the same cloud operation.

The observed interval was consistent with approximately
five-minute scheduled evaluations.

The exact current correlation freshness expression
was not identified in the archived query metadata.

An equivalent historical freshness expression may
have existed in a different form.

Overlapping scheduled evaluations remain a plausible
explanation for the historical repeated alerts.

The precise historical root cause was not conclusively
established.

## 15. Current Detection Engineering Validation

The current DET-005 scheduled detection implements:

- A 30-minute event lookback.
- Five-minute scheduled rule frequency.
- Five-minute temporal correlation window.
- Successful cloud operation lifecycle validation.
- Exclusion of observed failed cloud operations.
- Azure VM resource identity normalization.
- Sysmon process creation parsing.
- Suspicious PowerShell indicator matching.
- ProcessGuid-based endpoint deduplication.
- Multiple candidate operation consolidation.
- Cross-source ingestion readiness calculation.
- Earliest qualifying correlation readiness filtering.
- Structured alert details and entity fields.

The current query passed all 16 synthetic regression cases,
including delayed cloud and endpoint ingestion,
overlapping operations, duplicate endpoint records,
and previously available correlation readiness.

The production query executed successfully during
live query validation.

These results establish the tested query behavior but
do not prove elimination of every future duplicate alert.

## 16. Incident Classification and Disposition

- Incident: 6
- Status: Closed
- Classification: Benign Positive
- Classification reason: Suspicious but expected

The investigated activity was consistent with
authorized laboratory simulations.

The original cloud management operation, endpoint process,
resource identity, timing, and process ancestry were
independently investigated.

No additional containment action was required for the
investigated controlled activity.

## 17. Recommendations

- Continue monitoring cross-source telemetry ingestion latency.
- Preserve Azure VM resource identity in correlation queries.
- Retain process GUID and cloud correlation identifiers.
- Consolidate multiple qualifying management operations.
- Monitor repeated alerts across scheduled evaluations.
- Validate ingestion-aware logic with synthetic delayed events.
- Re-run regression tests following detection modifications.
- Preserve candidate operation information for investigations.
- Avoid treating temporal association as conclusive causation.
- Consider additional session attribution telemetry when
  stronger causal evidence is required.

## 18. Evidence References

- Screenshot 353: Cross-source incident alert evidence
- Screenshot 354: Azure Serial Console operation lifecycle
- Screenshot 355: Original endpoint telemetry verification
- Screenshot 356: Resource identity and correlation latency
- Screenshot 357: Initial PowerShell process ancestry
- Screenshot 358: Extended process ancestry hunt
- Screenshot 359: Proactive cross-source threat hunt
- Screenshot 360: Analytics rule deployment history
- Screenshot 361: Historical duplicate alert analysis
- Screenshot 362: Incident 6 closure

Supporting artifacts:

- detections/kql/DET-005-Scheduled.kql
- validation/test-cases/DET-005-Regression.kql

## 19. Final Conclusion

The investigation successfully correlated Azure management
activity with suspicious Windows PowerShell execution.

Exact VM resource identity and cloud operation identifiers
were independently verified.

The investigation quantified asynchronous cloud and endpoint
telemetry arrival, reconstructed endpoint process ancestry,
evaluated overlapping management operations, investigated
historical repeated alerts, and assessed deployment-aware
detection coverage.

The incident was classified and closed as Benign Positive.

The correlation establishes verified temporal association,
not conclusive causation.

Investigation status: COMPLETE
