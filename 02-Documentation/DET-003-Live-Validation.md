# DET-003 — Local Administrators Group Membership Addition

Author: Wesam Basli
Date: 2026-12-30
Version: 0.3.0
Status: Deployed and validated

## Objective

Detect additions to the built-in Windows local Administrators
group using Security Event ID 4732 and SID S-1-5-32-544.

MITRE ATT&CK: T1098.007 — Additional Local or Domain Groups.
Tactics: Persistence and Privilege Escalation.

## Detection engineering

The detection correlates account creation events (4720) with
administrator membership additions using the normalized host
and affected account SID.

Identity enrichment uses a left outer join so missing account
creation telemetry does not prevent detection.

The scheduled query uses a 15-minute event lookback, a
5-minute ingestion window, and event deduplication.

## Controlled test results

| Test | Scenario | Expected | Observed | Result |
|---|---|---|---|---|
| P01 | Administrator addition | Match | Match | Pass |
| P02 | Administrator addition | Match | Match | Pass |
| P03 | Administrator addition | Match | Match | Pass |
| N01 | Standard Users addition | No match | No match | Pass |
| N02 | Administrator removal | No match | No match | Pass |
| N03 | Account creation without admin membership | No match | No match | Pass |

N02 was evaluated using the administrator removal event
generated during P01 cleanup.

### Controlled validation metrics

- True positives: 3
- True negatives: 3
- False positives: 0
- False negatives: 0
- Accuracy: 100%
- Precision: 100%
- Recall: 100%
- F1 score: 1.00
- Telemetry completeness: 18/18
- Average ingestion delay: 43 seconds

These metrics apply only to the controlled test population.

## Identity enrichment resilience

All three positive test identities were resolved using
account creation telemetry.

When account creation telemetry was intentionally excluded
from the query, all three detection matches were retained.
The member SIDs remained available for investigation.

## Scheduled query validation

The scheduled validation batch was executed twice because
of a Serial Console display issue.

- Positive executions: 2
- Negative executions: 2
- Detection matches: 2
- Negative detection matches: 0
- Raw events received: 16/16
- Average ingestion delay: 33.5 seconds
- Matches after ingestion-window expiration: 0

## Deployment validation

- Analytics rule: Enabled
- Severity: Medium
- Query frequency: 5 minutes
- Query lookback: 15 minutes
- Generated alerts: 1
- Generated incidents: 1
- Incident number: 3
- Verified entities: 3
- Verified custom details: 10/10
- Raw events received: 8/8
- Negative alerts observed: 0

### Evidence correlation

- Account creation record: 11178
- Positive addition record: 11183
- Negative addition record: 11193
- Event timestamp: 2026-12-30 21:27:19.890 UTC
- Ingestion timestamp: 2026-12-30 21:27:37.854 UTC
- Alert timestamp: 2026-12-30 21:36:46.675 UTC

### Latency

- Event-to-ingestion: approximately 18 seconds
- Event-to-alert: 566.785 seconds
- Ingestion-to-alert: 548.821 seconds

## Endpoint safety and cleanup

All emulation accounts were created in a disabled state.
Temporary group memberships and accounts were removed.
The original administrator membership baseline was restored
and verified after the core validation batch.

## Limitations

Administrator additions may represent authorized activity.
Analyst investigation is needed to establish legitimacy.

Older accounts may lack account creation telemetry, but
missing enrichment does not prevent a detection match.

Ingestion filtering reduces repeated matches but does not
guarantee exactly-once alert delivery.

## Evidence and artifacts

- Screenshot series: 214-241
- Canonical KQL detection
- Ingestion-aware scheduled KQL detection
- Exported Sentinel analytics rule JSON
- Syntax-validated PowerShell emulation script
- YAML detection metadata

Packaged script runtime validation is deferred to Phase 9.
Incident investigation remains pending.
