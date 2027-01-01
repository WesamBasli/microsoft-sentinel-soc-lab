# INV-003 - Local Administrators Group Membership Investigation

## 1. Investigation Overview

- Analyst: Wesam Basli
- Investigation date: 2026-12-31
- Detection: DET-003
- Sentinel incident: 3
- Severity: Medium
- MITRE ATT&CK: T1098.007 - Additional Local or Domain Groups
- Endpoint: vm-sentinel-win
- Actor: vm-sentinel-win\labadmin
- Target account: det003-ep-a70bc292
- Target group: Administrators
- Target group SID: S-1-5-32-544
- Final classification: Benign Positive
- Final status: Closed

## 2. Executive Summary

Microsoft Sentinel detected the addition of a temporary
local account to the Windows Administrators group.

The investigation reconstructed the complete account lifecycle,
including account creation, administrative group membership
addition, membership removal, and account deletion.

An independent historical threat hunt identified six unique
administrative group additions. Five did not have matching
historical DET-003 alerts.

Azure Activity audit records established that all five
unmatched events preceded the observed successful DET-003
analytics rule write.

The subsequent test generated a corresponding Sentinel alert.

All six investigated accounts had verified membership removal
and account deletion evidence.

## 3. Investigation Objectives

- Identify the actor and affected account.
- Validate the targeted privileged group.
- Correlate alert details with raw Windows Security telemetry.
- Reconstruct the complete account lifecycle.
- Quantify membership duration and detection latency.
- Independently hunt for additional privileged group changes.
- Investigate historical unmatched events.
- Correlate endpoint activity with cloud control-plane auditing.
- Verify simulation cleanup and document incident closure.

## 4. Evidence Sources

| Data Source | Investigative Purpose |
|-------------|-----------------------|
| SecurityIncident | Incident identification and disposition |
| SecurityAlert | Alert evidence and analytics rule identity |
| SecurityEvent | Windows account and group management telemetry |
| AzureActivity | Historical analytics rule deployment activity |

## 5. Alert Evidence

- Incident number: 3
- Detection: DET-003
- Alert severity: Medium
- Actor: vm-sentinel-win\labadmin
- Resolved member: det003-ep-a70bc292
- Group: Administrators
- Group SID: S-1-5-32-544
- Identity source: Account creation event
- Account creation record ID: 11178
- Group membership record ID: 11183
- Event time: 2026-12-30 21:27:19.890 UTC
- Alert time: 2026-12-30 21:36:46.675 UTC

The detection successfully enriched the group membership event
with identity information from the account creation event.

## 6. Account Lifecycle Reconstruction

All timestamps are UTC on 2026-12-30.

| Time | Event ID | Record ID | Description |
|------|----------|-----------|-------------|
| 21:27:19.861 | 4720 | 11178 | Account created |
| 21:27:19.890 | 4732 | 11183 | Added to Administrators |
| 21:27:19.902 | 4733 | 11184 | Removed from Administrators |
| 21:27:19.910 | 4726 | 11186 | Account deleted |

All four operations were associated with the labadmin actor.

The observed sequence verified that the temporary account
was removed from the privileged group before deletion.

## 7. Quantitative Investigation Metrics

| Metric | Observed Result |
|--------|-----------------|
| Account lifecycle events | 4 |
| Time from creation to group addition | 29 ms |
| Observed group membership duration | 12 ms |
| Total account lifetime | 49 ms |
| Telemetry ingestion delay | 18 seconds |
| Alert latency after ingestion | 549 seconds |
| Total alert latency | 567 seconds |
| Cleanup verified | True |

Approximately 3.2 percent of the measured alert latency
occurred before ingestion, while 96.8 percent occurred
after ingestion.

The precise cause of the post-ingestion latency was not
independently established.

Membership durations represent recorded event timestamp
differences and do not measure effective access-token lifetime.

## 8. Proactive Privileged Group Membership Hunt

Scope:

- Endpoint: vm-sentinel-win
- Date: 2026-12-30 UTC
- Event ID: 4732
- Target group SID: S-1-5-32-544

Six unique administrative group additions were identified.

| Record ID | Addition Time UTC | Matching Alerts |
|-----------|-------------------|-----------------|
| 11048 | 20:44:21.249 | 0 |
| 11064 | 20:53:21.691 | 0 |
| 11074 | 20:53:21.752 | 0 |
| 11108 | 21:02:44.466 | 0 |
| 11129 | 21:03:15.440 | 0 |
| 11183 | 21:27:19.890 | 1 |

Each addition had one matching raw source record.

The initial historical alert association rate was 1 of 6,
or approximately 16.7 percent.

Further investigation was required before treating the five
unmatched additions as detection failures.

## 9. Historical Test Account Lifecycle Analysis

| Account | Membership Duration | Cleanup Verified |
|---------|---------------------|------------------|
| det003-p01-21ce7e7f | 38 ms | True |
| det003-p02-de8d744d | 23 ms | True |
| det003-p03-05f61680 | 23 ms | True |
| det003-sp-66f60d77 | 22 ms | True |
| det003-sp-6a0f0c97 | 21 ms | True |
| det003-ep-a70bc292 | 12 ms | True |

All six accounts followed the DET-003 laboratory naming
pattern and were associated with the labadmin actor.

All six had account creation, group addition, group removal,
and account deletion evidence.

Average observed group membership duration: 23.2 ms.

Cleanup verification rate: 6 of 6.

## 10. Cloud Control-Plane Correlation

AzureActivity was queried for historical Microsoft Sentinel
analytics rule write and delete operations.

The analytics rule identifier was extracted from the
historical DET-003 alert metadata and correlated with the
Azure control-plane resource identifier.

A successful matching operation was identified:

- Operation: Microsoft.SecurityInsights/alertRules/write
- Status: Success
- Time: 2026-12-30 21:25:37.661 UTC

All five unmatched privileged group additions occurred
before this observed rule write.

The final controlled membership addition occurred
approximately 102 seconds after the rule write and
generated a corresponding Sentinel alert.

This evidence supports a development-stage explanation
for the earlier unmatched events.

A successful rule write does not independently establish
the complete historical enabled state of the analytics rule.

The five earlier unmatched events are therefore not
classified as confirmed false negatives.

## 11. Deployment-Aware Coverage Analysis

| Investigation Scope | Matched | Total | Coverage |
|---------------------|---------|-------|----------|
| Before observed rule write | 0 | 5 | 0 percent |
| After observed rule write | 1 | 1 | 100 percent |
| Entire historical window | 1 | 6 | 16.7 percent |

These measurements represent historical alert association
within the selected investigation scope.

The post-write sample contained only one event and does
not establish universal detection effectiveness.

## 12. Detection Engineering Validation

The current DET-003 scheduled detection implements:

- Privileged group identification using a well-known SID.
- Detection of Windows Security Event ID 4732.
- Member identity enrichment using account creation events.
- MemberName and SID-only fallback identity resolution.
- Ingestion-aware freshness filtering.
- Event deduplication.
- Structured detection reasons.

The current detection passed all nine synthetic regression
test cases and successfully executed during live production
query validation.

## 13. Incident Classification and Disposition

- Incident: 3
- Status: Closed
- Classification: Benign Positive
- Classification reason: Suspicious but expected

The observed activity was consistent with authorized
laboratory simulations.

Explicit group membership removal and account deletion
events confirmed cleanup of all six investigated accounts.

No additional containment action was required for these
investigated simulations.

## 14. Recommendations

- Review rule deployment history when assessing detection gaps.
- Distinguish unmatched historical events from confirmed
  false negatives.
- Maintain stable analytics rule identifiers.
- Use SID-based privileged group identification.
- Monitor scheduled rule execution health.
- Retain regression tests for identity enrichment,
  duplicate events, and negative detection cases.
- Periodically verify detection coverage with controlled tests.

## 15. Evidence References

- Screenshot 338: Incident alert evidence
- Screenshot 339: Account lifecycle reconstruction
- Screenshot 340: Membership duration and detection latency
- Screenshot 341: Proactive privileged membership threat hunt
- Screenshot 342: Unmatched membership lifecycle analysis
- Screenshot 343: Analytics rule deployment history
- Screenshot 344: Incident 3 closure

Supporting artifacts:

- detections/kql/DET-003-Scheduled.kql
- validation/test-cases/DET-003-Regression.kql

## 16. Final Conclusion

The investigation reconstructed the complete account
lifecycle, quantified detection latency, verified cleanup,
and investigated historical unmatched privileged group
additions using Azure control-plane audit evidence.

The observed analytics rule write provides a supported
explanation for the historical alert coverage discrepancy,
subject to the documented rule-state limitations.

The investigated incident was closed as Benign Positive.

Investigation status: COMPLETE
