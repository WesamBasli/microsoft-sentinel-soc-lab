# INV-004 - Azure NSG Security Rule Modification Investigation

## 1. Investigation Overview

- Analyst: Wesam Basli
- Investigation date: 2026-12-31
- Detection: DET-004
- Sentinel incident: 4
- Severity: Medium
- MITRE ATT&CK: T1686.001 - Cloud Firewall
- Legacy mapping: T1562.007
- Resource group: rg-sentinel-lab
- Target NSG: nsg-det004-test-013c0122
- Target rule: deny-det004-e2e-824d983a
- Data sources: SecurityIncident, SecurityAlert, AzureActivity
- Final classification: Benign Positive
- Final status: Closed

## 2. Executive Summary

Microsoft Sentinel detected a successful Azure Network
Security Group security rule modification.

The investigation correlated the generated alert with
original Azure control-plane activity, reconstructed
the temporary NSG lifecycle, and recovered historical
firewall configuration from operation request metadata.

Twenty-nine Azure Activity records were consolidated into
12 distinct observed operations, including 11 successful
operations and one failed operation.

The investigated rule requested denial of inbound TCP
traffic from a documentation address range.

The temporary NSG was subsequently deleted successfully.

An independent historical threat hunt identified six
successful individual security rule operations. Five
unmatched operations preceded the first observed successful
DET-004 analytics rule write.

The subsequent end-to-end test generated a matching alert.

## 3. Investigation Objectives

- Identify the actor and affected Azure resources.
- Correlate Sentinel alert evidence with Azure Activity.
- Reconstruct the NSG lifecycle.
- Consolidate multi-status Azure operation records.
- Investigate the firewall configuration and security impact.
- Verify temporary infrastructure cleanup.
- Hunt for additional security rule modifications.
- Evaluate detection coverage against deployment history.
- Quantify cloud telemetry and alert latency.
- Document incident disposition.

## 4. Alert Evidence

- Detection: DET-004
- Incident number: 4
- Activity status: Success
- Operation type: Rule creation or modification
- NSG: nsg-det004-test-013c0122
- Rule: deny-det004-e2e-824d983a
- Resource group: RG-SENTINEL-LAB
- Event time: 2026-12-30 22:49:58.325 UTC
- Alert time: 2026-12-30 22:58:35.144 UTC

The alert included EventDataId and CorrelationId values
supporting reliable correlation with original Azure logs.

The investigated operations were associated with the
authorized laboratory Azure account.

Personal account identifiers and public IP addresses
are intentionally excluded from this report.

## 5. Azure Operation Correlation

Azure Activity records were grouped using correlation
identifiers, operation types, and affected resource names.

This preserved operation status history while reducing
redundant investigation rows.

| Metric | Result |
|--------|--------|
| Raw Azure Activity records | 29 |
| Distinct observed operations | 12 |
| Successful operations | 11 |
| Failed operations | 1 |
| Investigation row reduction | 58.6 percent |

| Operation Type | Successful | Failed |
|----------------|------------|--------|
| NSG creation/update | 4 | 1 |
| Security rule creation/update | 4 | 0 |
| Security rule deletion | 2 | 0 |
| NSG deletion | 1 | 0 |
| Total | 11 | 1 |

## 6. Correlated NSG Operation Timeline

All timestamps are UTC on 2026-12-30.
Times represent the first observed record per operation.

| Time | Operation | Outcome | Records | Duration |
|------|-----------|---------|---------|----------|
| 21:46:09.836 | NSG create/update | Success | 3 | 3093 ms |
| 21:52:22.439 | Validation rule write | Success | 3 | 1074 ms |
| 21:58:48.688 | Validation rule write | Success | 3 | 2103 ms |
| 21:59:33.869 | Validation rule delete | Success | 3 | 2194 ms |
| 22:02:09.172 | NSG create/update | Failure | 2 | 31 ms |
| 22:14:18.778 | NSG create/update | Success | 1 | Unavailable |
| 22:18:44.546 | Scheduled test rule write | Success | 3 | 1101 ms |
| 22:19:42.131 | Scheduled test rule delete | Success | 3 | 1947 ms |
| 22:29:16.322 | NSG create/update | Success | 1 | Unavailable |
| 22:49:56.108 | End-to-end rule write | Success | 3 | 2217 ms |
| 23:00:27.966 | NSG create/update | Success | 1 | Unavailable |
| 23:06:25.750 | NSG deletion | Success | 3 | 1920 ms |

Operations containing only a success record did not
provide sufficient evidence to calculate execution duration.

The final NSG deletion succeeded at approximately
23:06:27.670 UTC, confirming temporary resource cleanup.

The final rule did not have an independently observed
child-rule deletion event.

Its exact lifetime could not be established because a
subsequent parent NSG update may have altered its configuration.

## 7. Firewall Configuration Analysis

Historical Azure Activity request metadata contained
the configuration of the investigated security rule.

| Property | Observed Value |
|----------|----------------|
| Access | Deny |
| Direction | Inbound |
| Protocol | TCP |
| Source address prefix | 192.0.2.0/24 |
| Destination port | 65000 |
| Priority | 4000 |

The source address prefix belongs to TEST-NET-1,
reserved for documentation under RFC 5737.

The requested configuration denied traffic rather than
granting inbound access.

The corresponding write operation completed successfully.

The parent NSG rule list was not available in the inspected
request and response metadata.

The investigation did not independently reconstruct all
effective security rules, resource associations, or actual
network traffic impact.

Consequently, the security impact assessment is limited
to the recovered rule configuration and operation evidence.

## 8. Proactive Cloud Firewall Modification Hunt

Scope:

- Workspace AzureActivity telemetry
- Date: 2026-12-30 UTC
- Successful NSG security rule write/delete operations
- Correlation with historical DET-004 alerts using EventDataId

| Time UTC | Rule | Operation | Alerts |
|----------|------|-----------|--------|
| 21:52:23.513 | Validation | Write | 0 |
| 21:58:50.791 | Validation | Write | 0 |
| 21:59:36.063 | Validation | Delete | 0 |
| 22:18:45.647 | Scheduled test | Write | 0 |
| 22:19:44.078 | Scheduled test | Delete | 0 |
| 22:49:58.325 | End-to-end test | Write | 1 |

Six unique successful individual security rule operations
were identified within the available workspace telemetry.

Every operation had one matching raw success record.

One operation had a matching DET-004 alert.

All six operations affected the temporary laboratory NSG.

The initial historical alert association rate was 16.7 percent.

## 9. Analytics Rule Deployment Investigation

The DET-004 analytics rule identifier was extracted from
historical alert metadata and correlated with Azure Activity
control-plane resource identifiers.

Two successful matching analytics rule writes were observed.

| Time UTC | Operation | Status |
|----------|-----------|--------|
| 22:49:12.393 | Analytics rule write | Success |
| 22:52:29.325 | Analytics rule write | Success |

All five unmatched firewall rule operations occurred before
the first observed DET-004 analytics rule write.

The detected end-to-end operation occurred approximately
46 seconds after that write.

The second analytics rule write occurred between the
detected firewall operation and alert generation.

The evidence supports a development-stage explanation
for the earlier unmatched operations.

The complete historical enabled state and exact configuration
responsible for evaluating the final event were not
independently established.

The earlier unmatched operations are not classified as
confirmed false negatives.

## 10. Deployment-Aware Detection Coverage

| Scope | Matched | Total | Coverage |
|-------|---------|-------|----------|
| Before first observed rule write | 0 | 5 | 0 percent |
| After first observed rule write | 1 | 1 | 100 percent |
| Entire historical window | 1 | 6 | 16.7 percent |

These results apply only to the observed operations and
available telemetry within the selected investigation window.

The post-write sample contained one qualifying operation.

Universal detection effectiveness cannot be concluded
from this limited sample.

## 11. Cloud Telemetry Latency Analysis

| Metric | Observed Result |
|--------|-----------------|
| Event time | 22:49:58.325 UTC |
| Ingestion time | 22:52:10.003 UTC |
| Alert time | 22:58:35.144 UTC |
| Ingestion delay | 131.678 seconds |
| Post-ingestion alert latency | 385.141 seconds |
| Total alert latency | 516.819 seconds |
| Event timestamp matches | True |

The original Azure Activity event timestamp matched
the timestamp recorded in the corresponding alert.

The successful EventDataId correlation validated
the specific operation responsible for the alert.

## 12. Cross-Source Latency Comparison

Comparison with the Windows Security telemetry
observed in INV-003:

| Metric | DET-003 | DET-004 |
|--------|---------|---------|
| Ingestion delay | 18 sec | 131.678 sec |
| Post-ingestion latency | 549 sec | 385.141 sec |
| Total alert latency | 567 sec | 516.819 sec |

The observed Azure Activity ingestion delay was approximately
7.3 times longer than the Windows Security ingestion delay.

Despite this difference, the DET-004 total alert latency
was approximately 50.2 seconds shorter.

These measurements demonstrate the value of separating
telemetry ingestion latency from post-ingestion alert latency.

The results represent individual controlled observations,
not statistically representative data-source benchmarks.

## 13. Detection Engineering Validation

The current DET-004 scheduled detection implements:

- Azure Administrative activity filtering.
- Security rule write and delete operation matching.
- Successful operation status validation.
- Resource path fallback extraction.
- NSG and security rule name extraction.
- EventDataId-based deduplication.
- Hash-based fallback deduplication.
- Ingestion-time freshness filtering.
- Structured detection reasons and entity fields.

The current detection passed all 12 synthetic regression
test cases and successfully executed during live
production query validation.

## 14. Incident Classification and Disposition

- Incident: 4
- Status: Closed
- Classification: Benign Positive
- Classification reason: Suspicious but expected

The observed activity was consistent with authorized
Azure laboratory firewall modification testing.

The recovered rule configuration requested a traffic deny.

Successful deletion of the temporary NSG was confirmed.

No additional containment action was required for the
investigated controlled activity.

## 15. Recommendations

- Monitor successful cloud firewall modification operations.
- Correlate operation lifecycle records before counting changes.
- Preserve operation and event identifiers in alert metadata.
- Review analytics rule deployment history when investigating
  apparent detection coverage gaps.
- Measure cloud telemetry ingestion latency independently.
- Maintain regression tests covering duplicates, failed
  operations, resource extraction, and ingestion freshness.
- Where available, collect additional configuration history
  for effective network security impact investigations.
- Sanitize personal identifiers before public evidence sharing.

## 16. Evidence References

- Screenshot 345: Incident alert evidence
- Screenshot 346: NSG operation lifecycle
- Screenshot 347: Correlated Azure operations
- Screenshot 348: Firewall configuration evidence
- Screenshot 349: Proactive NSG modification threat hunt
- Screenshot 350: Analytics rule deployment history
- Screenshot 351: Cloud telemetry and detection latency
- Screenshot 352: Incident 4 closure

Supporting artifacts:

- detections/kql/DET-004-Scheduled.kql
- validation/test-cases/DET-004-Regression.kql

## 17. Final Conclusion

The investigation successfully correlated a Microsoft
Sentinel alert with its original Azure control-plane
operation and reconstructed the temporary NSG lifecycle.

Historical configuration metadata established the
requested firewall rule behavior.

Independent threat hunting, deployment history correlation,
operation deduplication, cleanup verification, and
quantitative latency measurements were completed.

The investigated incident was closed as Benign Positive,
with historical detection coverage limitations documented.

Investigation status: COMPLETE
