# DET-001 - Live Detection Validation

## Detection Overview

- Detection: Repeated Logon Failures Followed by Success
- Author: Wesam Basli
- Validation date: December 29, 2026 (EST)
- MITRE ATT&CK: T1110.001 - Password Guessing
- Platform: Microsoft Sentinel
- Data source: Windows SecurityEvent
- Event IDs: 4625 and 4624
- Failure threshold: 5
- Correlation window: 10 minutes
- Query lookback: 20 minutes

## Test Methodology

Controlled authentication sequences were executed against
unique temporary local accounts on an isolated Azure VM.

Each test generated a predetermined number of failed
interactive logons followed by one successful logon.

The original KQL detection was executed without modification
and its results were compared against the expected outcomes.

## Live Test Results

| Test | Failures | Successes | Expected | Actual | Result |
|---|---:|---:|---|---|---|
| P01 | 5 | 1 | Positive | Positive | PASS |
| P02 | 6 | 1 | Positive | Positive | PASS |
| P03 | 7 | 1 | Positive | Positive | PASS |
| N01 | 4 | 1 | Negative | Negative | PASS |
| N02 | 1 | 1 | Negative | Negative | PASS |
| N03 | 0 | 1 | Negative | Negative | PASS |

## Detection Performance

- True positives: 3
- True negatives: 3
- False positives: 0
- False negatives: 0
- Accuracy: 100%
- Precision: 100%
- Recall: 100%
- F1 score: 1.00

## Telemetry Validation

- Expected authentication events: 29
- Observed authentication events: 29
- Failed logon events: 23
- Successful logon events: 6
- Telemetry completeness: 100%
- Mean ingestion delay: approximately 32.45 seconds

## Cleanup Verification

Temporary accounts remaining after testing: 0

No permanent test accounts or account lockout policy
changes were required for these authentication tests.

## Limitations

- Performance metrics apply only to the six controlled tests.
- Live testing covered local interactive logon type 2.
- Network and remote interactive logon types require
  separate validation.
- Distributed password spraying was not evaluated.
- Source IP addresses were unavailable in the local tests.
- Production false-positive rates have not been established.
- Scheduled analytics rule and incident generation
  require separate validation.

## Supporting Evidence

- Screenshots 168 through 177
- Canonical detection: detections/kql/DET-001.kql
- Emulation script: threat-emulation/scripts/Test-DET001.ps1
- Parameterized test script:
  threat-emulation/scripts/Test-DET001-Parameterized.ps1

## Conclusion

DET-001 successfully passed all six controlled live
authentication tests using real Windows security telemetry
ingested into Microsoft Sentinel.

Live KQL validation status: PASSED
Scheduled analytics rule validation: PENDING

## Scheduled Detection Validation

The scheduled KQL implementation was independently tested
using fresh positive and negative authentication sequences.

- Expected events: 11
- Observed events: 11
- Positive test: PASS
- Negative test: PASS
- Ingestion-window expiration test: PASS

Previously detected events remained within the query
lookback window but were excluded after expiration of
their ingestion eligibility window.

This reduces repeated matches but does not guarantee
exactly-once alert delivery.

## Analytics Rule Deployment

- Rule type: Scheduled
- Deployment status: Enabled
- Query frequency: 5 minutes
- Query lookback: 20 minutes
- Severity: Medium
- Entity mappings: Account and Host
- Custom alert details: 8
- Incident creation: Enabled
- Incident grouping: Matching entities within 1 hour
- Alert suppression: Disabled

## End-to-End Automated Detection Test

| Test | Failures | Successes | Expected | Observed |
|---|---:|---:|---|---|
| Positive | 5 | 1 | Alert and incident | Alert and incident |
| Negative | 4 | 1 | No alert | No alert observed |

- Expected authentication events: 11
- Observed authentication events: 11
- Telemetry completeness: 100%
- Automatically generated alerts: 1
- Automatically generated incidents: 1
- Incident number: 1
- Positive account: det001-f71b3263
- Negative account: det001-e2cf0dd6
- Affected host: vm-sentinel-win

## Detection Timeline (UTC)

- First failed logon: 2026-12-30 00:50:58.066
- Last failed logon: 2026-12-30 00:51:02.085
- Successful logon: 2026-12-30 00:51:03.100
- Latest telemetry ingestion: 2026-12-30 00:51:41.066
- Alert generation: 2026-12-30 01:00:10.640
- Success-to-alert latency: approximately 547.54 seconds
- Latest-ingestion-to-alert latency: approximately 509.57 seconds
- Successful logon event record ID: 9312

## Alert Enrichment Verification

- Account entity: PASS
- Host entity: PASS
- Dynamic alert description: PASS
- Custom details: 8 of 8 verified
- Severity: PASS
- Credential Access tactic: PASS

## Deployment Artifacts

- detections/kql/DET-001-Scheduled.kql
- detections/analytics-rules/DET-001-Scheduled-Analytics-Rule.json

## Additional Supporting Evidence

Screenshots 178 through 191 document scheduled query
validation, duplicate-match prevention, analytics rule
deployment, automated incident generation, and alert enrichment.

## Final Status

- Live KQL validation: PASSED
- Scheduled detection validation: PASSED
- Analytics rule deployment: PASSED
- Automated alert generation: PASSED
- Automated incident creation: PASSED
- Alert enrichment: PASSED
- Incident investigation and response: PENDING

All performance results apply to the controlled lab tests.
Production detection performance has not been established.
