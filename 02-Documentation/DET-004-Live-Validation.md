# DET-004 - Azure NSG Security Rule Modification

**Author:** Wesam Basli  
**Validation date:** December 30, 2026  
**Version:** 0.3.0  
**Status:** Deployed and validated  
**Severity:** Medium  

## 1. Detection Objective

Detect successful creation, modification, or deletion of individual
Azure Network Security Group security rules through Azure Activity logs.

The detection surfaces changes that warrant investigation for potential
firewall manipulation without assuming that every change is malicious.

### MITRE ATT&CK

- Current tactic: Defense Impairment
- Current technique: T1686.001 - Cloud Firewall
- Legacy Sentinel mapping: Defense Evasion / T1562.007
- Reference: https://attack.mitre.org/techniques/T1686/001/

## 2. Controlled Testing Environment

A temporary NSG was created in the lab resource group.

Safety controls included:

- No associated subnets.
- No associated network interfaces.
- Inbound deny rule using TCP destination port 65000.
- Documentation-only source network 192.0.2.0/24.
- No changes to the original lab NSG.
- Description-only modification during the update test.
- Resource isolation verified before cleanup.

## 3. Canonical Detection Validation

| Test | Operation | Expected | Actual | Result |
|------|-----------|----------|--------|--------|
| P01 | Security rule creation | Match | Match | Pass |
| P02 | Security rule modification | Match | Match | Pass |
| P03 | Security rule deletion | Match | Match | Pass |
| N01 | Parent NSG creation | No match | No match | Pass |
| N02 | Policy-denied parent update | No match | No match | Pass |
| N03 | Resource tag modification | No match | No match | Pass |

All six terminal operation records were observed in Azure Activity.

### Controlled Test Metrics

| Metric | Value |
|--------|-------|
| True positives | 3 |
| True negatives | 3 |
| False positives | 0 |
| False negatives | 0 |
| Precision | 100% |
| Recall | 100% |
| Accuracy | 100% |

These metrics represent the controlled test dataset only and must not
be interpreted as production detection performance.

### Positive Event Ingestion Latency

| Test | Delay |
|------|-------|
| P01 | 317 seconds |
| P02 | 177 seconds |
| P03 | 126 seconds |
| Average | 206.67 seconds |

Azure Activity lifecycle records were not always ingested in the
same order in which the underlying operations occurred.

The N02 parent update was denied by Azure Policy. The separate N03
resource tag modification succeeded and was correctly excluded.

## 4. Scheduled Query Validation

The scheduled detection uses:

- Five-minute execution frequency.
- Thirty-minute query lookback.
- Five-minute ingestion-time filtering.
- EventDataId-based deduplication.
- SHA256 fallback deduplication key.

| Test | Operation | Result |
|------|-----------|--------|
| SCH-P01 | Security rule creation | Pass |
| SCH-P02 | Security rule deletion | Pass |
| SCH-N01 | Resource tag modification | Pass |

The original ingestion window expired before the scheduled query
could be manually captured. A historical five-minute replay returned
exactly two positive matches and excluded the negative operation.

The unmodified scheduled query returned no results after expiration.

This validated the filtering logic retrospectively. Automatic scheduled
execution was validated separately during end-to-end testing.

## 5. Analytics Rule Deployment

The detection was deployed as an enabled Medium-severity scheduled
analytics rule in Microsoft Sentinel.

Configuration:

- Query frequency: PT5M
- Query period: PT30M
- Alert threshold: Greater than zero
- Individual alert per matching event
- Suppression disabled
- Incident creation enabled
- Incident grouping: Matching all entities within one hour
- Reopening closed incidents disabled
- Three entity mappings
- Ten custom details

The initial export revealed incorrect scheduling units of five hours.
The scheduling was corrected in Sentinel and the JSON was re-exported.
The corrected PT5M and PT30M values were independently verified.

## 6. End-to-End Validation

| Test | Operation | Expected alerts | Observed alerts |
|------|-----------|-----------------|-----------------|
| E2E-P01 | Security rule creation | 1 | 1 |
| E2E-N01 | Resource tag modification | 0 | 0 |

Microsoft Sentinel automatically generated one Medium-severity
DET-004 alert and Incident #4.

The alert correctly identified the temporary security rule and NSG.

Verified entities:

- Account
- IP address
- Azure resource

All ten configured custom details were populated.

### Detection Latency

| Stage | UTC timestamp |
|-------|---------------|
| Event generation | 2026-12-30 22:49:58.325 |
| Event ingestion | 2026-12-30 22:52:10.003 |
| Alert generation | 2026-12-30 22:58:35.144 |

| Metric | Seconds |
|--------|---------|
| Event-to-ingestion | 131.678 |
| Ingestion-to-alert | 385.141 |
| Total event-to-alert | 516.819 |

The successful alert was observed after the scheduling correction.
No additional negative test alert was observed.

Incident #4 remains open for the dedicated SOC investigation phase.

## 7. Resource Cleanup and Infrastructure Integrity

The temporary NSG was verified to have zero subnet and network
interface associations before deletion.

Cleanup results:

- Temporary NSG deletion succeeded.
- Original lab NSG remained present.
- Original NSG provisioning state remained Succeeded.
- Parent deletion Start, Accept, and Success records were observed.
- No detection-eligible cleanup records were observed.
- Terraform detailed plan exit code: 0.
- Terraform-managed infrastructure required no changes.

## 8. Reusable Test Script

Test-DET004.ps1 packages the equivalent controlled operations.

The script includes explicit execution authorization, a randomly
named temporary NSG, isolation checks, Azure CLI exit-code handling,
and guarded cleanup.

PowerShell syntax validation returned zero parse errors.

Packaged script runtime validation remains pending Phase 9.

## 9. Limitations

- Successful operations do not establish malicious intent.
- The detection does not evaluate whether a rule weakened security.
- Write events combine creation and modification.
- Parent NSG changes and resource tag changes are outside scope.
- Delayed ingestion beyond the lookup period may prevent detection.
- Deduplication cannot guarantee exactly-once alert delivery.
- Non-UPN identities may lack populated Account entity identifiers.

## 10. Evidence

Supporting screenshots are documented in the project screenshot
directory, covering evidence identifiers 243 through 270.

Sensitive account and infrastructure identifiers must be reviewed
and redacted before public repository publication.

## 11. Conclusion

DET-004 successfully identified all three controlled positive
operations and excluded all three controlled negative operations.

The deployed analytics rule generated a real Microsoft Sentinel
alert and incident with three entities and ten custom details.

Controlled testing was completed without detected Terraform
infrastructure drift.

**Final status: Deployed and validated.**
