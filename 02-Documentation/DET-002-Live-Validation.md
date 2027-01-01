# DET-002 - Live Detection Validation

## Detection Overview

- Detection: Suspicious PowerShell Execution
- Author: Wesam Basli
- Validation date: December 29, 2026 (EST)
- MITRE ATT&CK: T1059.001 - PowerShell
- Severity: Medium
- Primary data source: Sysmon Event ID 1
- Query lookback: 15 minutes

## Detection Logic

Detect PowerShell process execution containing an encoded
command, or an execution policy override combined with
a hidden window.

NoProfile and NonInteractive are contextual indicators
and do not independently trigger detections.

## Telemetry Baseline

- PowerShell module logging events: 371
- PowerShell script block logging events: 693
- Windows Security process creation events: 1325
- Windows Security command-line coverage: 89.06%
- Sysmon process events at extraction validation: 999
- Eight selected Sysmon fields successfully extracted
- Selected field occurrences: 7992
- Populated selected field occurrences: 7992

## Behavioral Baseline

- PowerShell executions: 15
- EncodedCommand: 0
- ExecutionPolicy Bypass: 0
- HiddenWindow: 0
- NoProfile: 5
- NonInteractive: 0

## Live Test Results

| Test | PID | Encoded | Bypass | Hidden | Expected | Actual |
|---|---:|---|---|---|---|---|
| P01 | 428 | Yes | No | No | Positive | Positive |
| P02 | 4212 | No | Yes | Yes | Positive | Positive |
| P03 | 5964 | Yes | Yes | Yes | Positive | Positive |
| N01 | 5516 | No | No | No | Negative | Negative |
| N02 | 940 | No | Yes | No | Negative | Negative |
| N03 | 752 | No | No | Yes | Negative | Negative |

## Detection Performance

- True positives: 3
- True negatives: 3
- False positives: 0
- False negatives: 0
- Accuracy: 100%
- Precision: 100%
- Recall: 100%
- F1 score: 1.00

## Telemetry Completeness and Latency

- Expected process creation events: 6
- Observed process creation events: 6
- Telemetry completeness: 100%
- Minimum ingestion delay: 30 seconds
- Maximum ingestion delay: 47 seconds
- Mean ingestion delay: 35.5 seconds

## Test Safety

All controlled processes executed harmless text-output
commands. No malicious payloads, external downloads,
persistent policy modifications, or permanent test
accounts were required.

## Limitations

- Metrics apply only to the six controlled test cases.
- The initial behavioral baseline contains only 15
  observed PowerShell executions.
- Command-line characteristics do not prove malicious
  intent.
- Not all PowerShell argument aliases are covered.
- PowerShell script content is supporting evidence rather
  than a required detection condition.
- Production false-positive rates remain unverified.
- Historical validation adjusted the time window and
  test-process filtering without changing detection logic.

## Supporting Evidence

- Screenshots 192 through 200
- Canonical KQL: detections/kql/DET-002.kql

## Final Status

Live KQL validation: PASSED
Scheduled analytics rule deployment: PENDING
Automated incident generation: PENDING

## Scheduled Detection Validation

- Positive test: PASS
- Negative test: PASS
- Expected process events: 2
- Observed process events: 2
- Ingestion-window expiration test: PASS
- Process deduplication key: Host and ProcessGuid

The scheduled implementation reduces repeated matches
within overlapping query windows but does not guarantee
exactly-once alert delivery.

## Analytics Rule Deployment

- Status: Enabled
- Query frequency: 5 minutes
- Query lookback: 15 minutes
- Entity mappings: Account and Host
- Custom details: 10
- Dynamic alert description: Verified
- Incident creation: Enabled
- Incident grouping: Matching entities within 1 hour

## End-to-End Automated Detection Test

| Test | PID | Policy Bypass | Hidden | Observed |
|---|---:|---|---|---|
| Positive | 428 | Yes | Yes | Alert and incident |
| Negative | 5656 | Yes | No | No alert observed |

- Expected process events: 2
- Observed process events: 2
- Alerts generated: 1
- Incidents generated: 1
- Incident number: 2
- Account: vm-sentinel-win\labadmin
- Host: vm-sentinel-win
- Custom details verified: 10 of 10

## Automated Detection Timeline (UTC)

- Positive process creation: 2026-12-30 02:13:51.609
- Telemetry ingestion: 2026-12-30 02:14:27.172
- Alert generation: 2026-12-30 02:22:04.510
- Process-to-alert latency: 492.90 seconds
- Ingestion-to-alert latency: 457.34 seconds

The positive process reused PID 428 from an earlier test.
The unique ProcessGuid and timestamp confirmed that the
generated alert corresponded to the correct process instance.

## Repeatable Test Script

- Artifact: threat-emulation/scripts/Test-DET002.ps1
- PowerShell syntax validation: PASSED
- Packaged script runtime validation: PENDING
- Manual equivalent test sequences: PASSED

## Deployment Artifacts

- detections/kql/DET-002-Scheduled.kql
- detections/analytics-rules/DET-002-Scheduled-Analytics-Rule.json

## Additional Supporting Evidence

Screenshots 201 through 213.

## Final Deployment Status

- Live KQL validation: PASSED
- Scheduled detection validation: PASSED
- Analytics rule deployment: PASSED
- Automated alert generation: PASSED
- Automated incident creation: PASSED
- Alert enrichment: PASSED
- Incident investigation and response: PENDING

All reported performance results apply only to the
controlled lab test scenarios.
