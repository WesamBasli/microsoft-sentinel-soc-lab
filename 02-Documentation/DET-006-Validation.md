# DET-006 - Windows Security Audit Log Clearing

## Overview

- Author: Wesam Basli
- Validation date: 2026-12-31
- Production severity: High
- MITRE ATT&CK: T1070.001 - Clear Windows Event Logs
- Data source: Windows SecurityEvent
- Target event: Event ID 1102

## Detection Engineering

The detection identifies Windows Security Event ID 1102,
which may indicate defense evasion through audit log clearing.

The existing Azure Monitor Agent data collection rule was
verified to include Event ID 1102.

## Deployment

The detection was deployed through a manually developed ARM
template rather than through the Sentinel analytics wizard.

Configuration:

- Query frequency: 5 minutes
- Query lookback: 30 minutes
- Alert threshold: Greater than zero
- Incident creation: Enabled
- Incident grouping: Host-based, one-hour window
- Entity types: Host and Account
- Custom detail mappings: 10

## Validation Results

| Test | Result |
|---|---|
| Existing endpoint telemetry | PASS |
| DCR configuration coverage | PASS |
| Live-table KQL compilation | PASS |
| Historical negative baseline | PASS |
| Synthetic positive test | 1/1 PASS |
| Synthetic negative tests | 4/4 PASS |
| ARM template import | PASS |
| Deployed rule configuration | PASS |
| Synthetic scheduled alert generation | PASS |
| Synthetic incident generation | PASS |
| Synthetic entity mapping | 2/2 PASS |
| Expected populated custom details | 8/8 PASS |
| Temporary rule cleanup | PASS |
| Synthetic incident classification | PASS |
| Production rule execution history | PENDING |
| Live Event ID 1102 ingestion | NOT TESTED |

## Synthetic Incident Evidence

- Incident number: 7
- Incident severity: Informational
- Alerts generated: 1
- Events associated: 1
- Mapped entities: 2
- Populated custom details: 8
- Classification: Benign Positive
- Final status: Closed

A separate temporary analytics rule was used to generate
the synthetic incident. Alert suppression and a bounded
test window were configured to prevent repeated test noise.

The temporary rule was disabled and deleted following
successful validation. The production detection remained
enabled and unchanged.

## Limitations

No actual Windows security audit logs were cleared.

Synthetic testing established detection-filter behavior,
scheduled alert generation, incident creation, entity
mapping and alert enrichment.

It did not establish live Event ID 1102 generation,
collection latency, or end-to-end production detection.

ActorSID and IngestionTime were intentionally empty in
the synthetic test. Their population with real endpoint
telemetry remains unverified.

Overlapping query windows may produce repeated alerts.
Host-based incident grouping reduces incident duplication
but does not eliminate repeated alerts.

## Evidence

Screenshots 298-311 document detection testing, deployment,
configuration verification, incident generation, alert
enrichment, temporary rule cleanup and incident closure.

## Final State

DET-006 is deployed and enabled with synthetic validation
completed and live endpoint validation outstanding.

All six permanent custom detections and the built-in
Fusion rule remain enabled.
