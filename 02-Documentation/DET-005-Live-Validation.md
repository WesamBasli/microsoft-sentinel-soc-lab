# DET-005 - Cloud-to-Endpoint Activity Correlation

**Author:** Wesam Basli  
**Version:** 0.3.0  
**Validation date:** December 30, 2026 (December 31 for final UTC events)  
**Status:** Deployed and validated  
**Severity:** Medium  

## 1. Detection Objective

Correlate successful Azure management operations with suspicious
PowerShell process creation on the same Azure VM within five minutes.

MITRE ATT&CK: Execution / T1059.001 - PowerShell.

The detection identifies temporal associations that warrant investigation
without asserting that the cloud operation caused the endpoint process.

## 2. Cross-Layer Resource Identity

Four telemetry sources were successfully associated with one normalized
Azure VM resource ID.

| Source | Observed records |
|--------|-----------------|
| Azure Run Command | 86 |
| Azure Serial Console | 16 |
| Windows SecurityEvent | 641 |
| Sysmon | 639 |
| Total | 1382 |

The Azure VM name and Windows hostname differ. Correlation therefore
uses the full Azure resource ID rather than hostname translation.

SecurityEvent was used for identity validation. The deployed correlation
query uses AzureActivity and Sysmon process creation telemetry.

## 3. Cloud Operation Lifecycle

| Operation | Correlation groups | Successful | Failed |
|-----------|-------------------|------------|--------|
| Run Command | 30 | 25 | 5 |
| Serial Console | 8 | 8 | 0 |

Cloud lifecycle records are associated using CorrelationId.

Run Command uses operation start as its temporal anchor.
Serial Console uses successful connection as its anchor.

Both require successful completion. Failed operations are excluded.

Live validation focused on Serial Console because of earlier Azure VM
Agent and Run Command reliability issues. Run Command live branch
validation remains pending.

## 4. Controlled Correlation Tests

| Test | Conditions | Expected | Actual |
|------|------------|----------|--------|
| P01 | Recent connection, encoded command | Match | Match |
| P02 | Recent connection, bypass and hidden | Match | Match |
| P03 | Recent connection, all three indicators | Match | Match |
| N01 | Recent connection, normal PowerShell | No match | No match |
| N02 | Recent connection, bypass only | No match | No match |
| N03 | Encoded command outside time window | No match | No match |

Results: 3 true positives, 3 true negatives, 0 false positives,
0 false negatives.

Controlled accuracy, precision and recall were 100%.

These are process-level tests sharing controlled connection context,
not six independent cloud management operations. These results do not
establish production-wide detection accuracy.

The positive correlation delays were 37, 81 and 82 seconds.

Two candidate cloud connections existed. The canonical query selected
the nearest preceding eligible operation and returned one result per
matching process.

N03 confirmed that suspicious execution without a recent cloud
management operation is insufficient to match DET-005.

## 5. Delayed-Ingestion Engineering

Cloud activity telemetry arrived several minutes after Sysmon telemetry.

The scheduled query calculates readiness independently for both sources
and records the first time any eligible correlation becomes available.

Historical replay restricted source data to records available at each
replay timestamp.

| Replay UTC | Expected matches | Actual matches |
|------------|------------------|----------------|
| 23:35:00 | 3 | 3 |
| 23:40:00 | 0 additional | 0 |

The first cloud operation became available at 23:34:44.872 UTC.
The second operation became available at 23:35:22.823 UTC.

The second operation increased the number of eligible candidates but
did not reset the first correlation readiness timestamp.

This demonstrates duplicate reduction in the controlled replay scenario,
not a guarantee of exactly-once delivery.

## 6. Analytics Rule Deployment

The rule was deployed with:

- Medium severity.
- Five-minute execution frequency.
- Thirty-minute query lookback.
- Five-minute event correlation window.
- Individual alert per matching process.
- Incident creation and one-hour matching-entity grouping.
- Five entity mappings.
- Fifteen custom alert details.

The exported analytics rule JSON was independently verified.

## 7. Automatic End-to-End Validation

A fresh Serial Console connection was established, followed by two
harmless PowerShell executions.

| Test | PID | Expected alerts | Observed alerts |
|------|-----|-----------------|-----------------|
| EP01 | 4716 | 1 | 1 |
| EN01 | 3636 | 0 | 0 |

One automatic DET-005 alert generated Incident #6.

Five entities and fifteen custom details were verified.

Additional DET-002 alerts were observed during correlation testing.
This is expected detection overlap and is evaluated separately.

### Measured Detection Timeline

All timestamps below are UTC on December 31, 2026.

| Stage | Timestamp |
|-------|-----------|
| Cloud connection success | 00:02:25.056 |
| Endpoint process creation | 00:02:39.733 |
| Endpoint ingestion | 00:03:31.596 |
| Correlation readiness | 00:10:23.118 |
| Alert generation | 00:15:03.506 |

| Metric | Seconds |
|--------|---------|
| Cloud versus endpoint arrival gap | 411.522 |
| Process-to-correlation readiness | 463.385 |
| Readiness-to-alert | 280.388 |
| Total process-to-alert | 743.773 |

The cloud telemetry arrived more than five minutes after the endpoint
telemetry. DET-005 nevertheless generated the intended alert automatically.

This provides live evidence of delayed-ingestion-aware correlation.

## 8. Reusable Test Script

Test-DET005.ps1 supports three execution modes:

- Correlated
- OutsideWindow
- EndToEnd

The script uses harmless Write-Output payloads, endpoint identity checks,
explicit execution authorization and correlation timing guards.

The cloud connection timestamp is operator-supplied and must be verified
against Azure Activity logs.

PowerShell syntax validation passed with zero parse errors.
Packaged runtime validation remains pending Phase 9.

## 9. Limitations

- Temporal association does not establish causation.
- Cloud and endpoint identities are distinct.
- Suspicious process flags do not establish malicious intent.
- Run Command live branch testing remains pending.
- Delays beyond the lookback window can prevent detection.
- Exactly-once alert delivery is not guaranteed.

## 10. Evidence and Conclusion

Supporting screenshots are documented in the project screenshot
directory, covering evidence identifiers 272 through 296.

Personal account details, public IP addresses and infrastructure
identifiers must be reviewed before public publication.

DET-005 successfully correlated cloud and endpoint telemetry,
excluded all three controlled negative process tests, reduced duplicate
matches in historical replay and generated a real Sentinel incident
despite substantial cloud telemetry ingestion delay.

Incident #6 remains open for the dedicated SOC investigation phase.

**Final status: Deployed and validated for the Serial Console branch.**
