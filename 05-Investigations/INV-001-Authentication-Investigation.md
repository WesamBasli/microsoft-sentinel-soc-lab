# INV-001 - Repeated Logon Failures Followed by Success

## Case Information

- Analyst: Wesam Basli
- Investigation date: 2026-12-31
- Sentinel incident: 1
- Detection: DET-001
- Severity: Medium
- MITRE ATT&CK: T1110.001 - Password Guessing
- Classification: Benign Positive - Suspicious but expected
- Final status: Closed

## Executive Summary

An authentication alert identified five consecutive failed
interactive logons followed by a successful authentication
on the monitored Windows endpoint.

Investigation of the underlying Windows SecurityEvent
telemetry confirmed an authorized password-guessing
simulation. A separate below-threshold test sequence was
also identified and investigated.

Both dedicated test accounts were deleted following the
authentication activity.

## Affected Assets

- Endpoint: vm-sentinel-win
- Positive test account: det001-f71b3263
- Negative test account: det001-e2cf0dd6
- Authentication type: Interactive logon (Type 2)
- Source IP: Unavailable in the observed events

## Positive Test Timeline

All timestamps are UTC on 2026-12-30.

| Time | Event ID | Record ID | Description |
|---|---:|---:|---|
| 00:50:58.012 | 4720 | 9292 | Test account created |
| 00:50:58.066 | 4625 | 9301 | Failed authentication |
| 00:50:59.071 | 4625 | 9303 | Failed authentication |
| 00:51:00.079 | 4625 | 9305 | Failed authentication |
| 00:51:01.081 | 4625 | 9307 | Failed authentication |
| 00:51:02.085 | 4625 | 9309 | Failed authentication |
| 00:51:03.100 | 4624 | 9312 | Successful authentication |
| 00:51:03.104 | 4726 | 9317 | Test account deleted |

## Negative Test Timeline

| Time (UTC) | Event ID | Record ID | Description |
|---|---:|---:|---|
| 00:51:05.560 | 4720 | 9319 | Test account created |
| 00:51:05.604 | 4625 | 9328 | Failed authentication |
| 00:51:06.606 | 4625 | 9330 | Failed authentication |
| 00:51:07.613 | 4625 | 9332 | Failed authentication |
| 00:51:08.619 | 4625 | 9334 | Failed authentication |
| 00:51:09.627 | 4624 | 9337 | Successful authentication |
| 00:51:09.632 | 4726 | 9342 | Test account deleted |

The negative test produced four failures before success,
which did not meet the configured five-failure threshold.

No separate incident for this sequence was observed in
the historical incident inventory.

## Investigation Methodology

1. Retrieved the historical Sentinel incident inventory.
2. Pivoted from SecurityIncident to SecurityAlert using
   the associated alert identifier.
3. Extracted the detection custom details.
4. Identified the successful authentication record.
5. Reconstructed the underlying Windows authentication
   sequence using SecurityEvent telemetry.
6. Investigated account creation and deletion events.
7. Expanded the failed-authentication search to ten
   minutes before and after the successful logon.
8. Investigated the second, below-threshold test account.

## Scope Analysis

The bounded twenty-minute failed-authentication search
identified nine failed logons across two test accounts
on one monitored Windows endpoint.

No other failed-authentication accounts or monitored
endpoints appeared in this search.

Both test accounts were deleted following their
respective successful authentication events.

## Detection Assessment

DET-001 behaved as intended for the observed positive
and below-threshold validation scenarios.

The positive sequence matched the five-failure threshold
and generated a Sentinel incident.

The below-threshold sequence did not meet the configured
failure threshold.

## Response and Disposition

The incident was classified as Benign Positive because
the observed behavior was correctly detected and was
consistent with authorized laboratory activity.

No additional containment action was required.

Account cleanup was confirmed by Event ID 4726.

The Sentinel incident was closed with investigation notes.

## Response Recommendations for a Real Incident

If a comparable sequence occurred outside authorized
testing, a SOC analyst should investigate account
ownership, authentication context, subsequent endpoint
activity and potential credential compromise.

Containment and credential remediation should follow
organizational authorization and incident response policy.

## Limitations

Source IP attribution was unavailable for the observed
interactive logons.

The investigation was limited to the available telemetry
and the selected search windows.

The observed activity does not establish the absence of
unrelated compromise elsewhere in the environment.

## Evidence

- 323: Historical incident inventory
- 324: Original alert evidence
- 325: Windows authentication timeline
- 326: Positive test account lifecycle
- 327: Authentication scope analysis
- 328: Below-threshold account investigation
- 329: Incident classification and closure
