# Phase 12 - SOAR and Automated Incident Response

**Author:** Wesam Basli
**Date:** December 31, 2026
**Environment:** Authorized Microsoft Azure cybersecurity laboratory
**Status:** Completed

## 1. Objective

Implement a Security Orchestration, Automation, and Response
(SOAR) workflow that performs automated incident triage,
context enrichment, severity-based investigation routing,
and analyst task creation within Microsoft Sentinel.

The workflow preserves human authority over containment,
classification, and incident closure.

## 2. Infrastructure and Architecture

| Component | Configuration |
|---|---|
| SIEM | Microsoft Sentinel |
| Orchestration platform | Azure Logic Apps |
| Hosting model | Consumption |
| Region | West US 2 |
| Playbook | pb-sentinel-incident-triage |
| Automation rule | AUTO-001 - SOC Incident Triage |
| Authentication | System-assigned managed identity |
| Trigger | Microsoft Sentinel incident |
| Monitoring workspace | Log Analytics |
| Automated containment | Not implemented |
| Automated incident closure | Not implemented |

The Logic App was deployed in the same Azure region as the
Sentinel workspace.

The workflow was published before controlled validation.

## 3. Identity and Access Management

The playbook uses a system-assigned managed identity rather
than embedded credentials or an individual user account.

The Microsoft Sentinel Responder role was assigned to the
managed identity at the Log Analytics workspace scope.

Microsoft Sentinel was separately granted permission to
invoke playbooks within the laboratory resource group.

These permissions support incident enrichment and task
creation while avoiding unnecessarily broad subscription
permissions.

Managed identity authentication was successfully exercised
during both positive validation scenarios.

## 4. Playbook Workflow

The deployed workflow consists of the following stages:

1. Receive a Microsoft Sentinel incident.
2. Compose dynamic incident context.
3. Add an automated investigation comment.
4. Evaluate incident severity.
5. Create the appropriate investigation task.

### Workflow Architecture

    Sentinel Incident Created
              |
    AUTO-001 Automation Rule
              |
        Scope Evaluation
          /       \
      Match       No Match
        |             |
    Logic App      No Execution
        |
    Compose Incident Context
        |
    Add Incident Comment
        |
    Evaluate Incident Severity
          /             \
    High / Medium    Low / Informational
          |             |
    Priority Task    Standard Task
          \             /
        Human Analyst Review

## 5. Automated Incident Enrichment

The Compose Incident Context action dynamically collects:

- Incident number.
- Incident title.
- Incident severity.
- Incident status at triage.
- Associated alert count.
- UTC triage timestamp.
- Analyst review requirements.

The workflow handles unavailable values using fallback
strings.

Incident title content is HTML-escaped before insertion into
the formatted incident comment.

The Add Comment to Incident (V3) action uses the incident ARM
resource identifier supplied by the Sentinel trigger.

## 6. Severity-Based Investigation Routing

The severity condition evaluates two comparisons using OR:

- Incident severity equals High.
- Incident severity equals Medium.

| Severity | Investigation route |
|---|---|
| High | Priority |
| Medium | Priority |
| Low | Standard |
| Informational | Standard |

Unexpected or missing severity values also fall into the
standard branch under the implemented condition.

### Priority Investigation Task

The priority task directs analysts to:

1. Validate detection against original security telemetry.
2. Establish an event timeline and affected entities.
3. Correlate endpoint and cloud-control-plane activity.
4. Evaluate indicators, false positives, and business impact.
5. Document findings and recommend containment actions.

Human approval is required before containment or closure.

### Standard Investigation Task

The standard task directs analysts to:

1. Review incident details and associated alerts.
2. Validate activity against available telemetry.
3. Determine whether activity is expected or suspicious.
4. Document findings and appropriate classification.
5. Escalate if additional evidence indicates increased risk.

Incidents must not be dismissed solely because of severity.

## 7. Automation Rule Configuration

AUTO-001 was initially restricted to newly created incidents
whose titles began with SOAR-TEST-.

This temporary condition isolated validation from other
laboratory incidents.

Following successful testing, the title restriction was
removed and replaced with scope targeting the six custom
analytics rules.

### Final Scope

| Detection | Coverage |
|---|---|
| DET-001 | Repeated logon failures followed by success |
| DET-002 | Suspicious PowerShell execution |
| DET-003 | Local administrator membership changes |
| DET-004 | Azure NSG security rule modifications |
| DET-005 | Cloud-to-endpoint activity correlation |
| DET-006 | Windows security audit log clearing |

The final rule excludes the built-in Fusion analytics rule.

The automation is enabled indefinitely, with execution order
1, and triggers only when incidents are created.

Using a creation-only trigger prevents the playbook's own
comment and task updates from matching an incident-update
trigger in AUTO-001.

## 8. Controlled Validation Methodology

Three synthetic incidents were manually created.

These incidents were authorized laboratory test cases,
contained no associated detection alerts, and did not
represent an actual security compromise.

### Test 1 - Priority Investigation

- Incident number: 8
- Title: SOAR-TEST-001 - Medium Severity Triage Validation
- Severity: Medium
- Expected result: Priority investigation task.
- Actual result: Priority investigation task created.
- Standard investigation branch: Skipped.
- Automated context comment: Created.
- Logic App execution: Succeeded.
- Workflow duration: 1.17 seconds.
- Result: PASS.

### Test 2 - Standard Investigation

- Incident number: 9
- Title: SOAR-TEST-002 - Informational Severity Triage Validation
- Severity: Informational
- Expected result: Standard investigation task.
- Actual result: Standard investigation task created.
- Priority investigation branch: Skipped.
- Automated context comment: Created.
- Logic App execution: Succeeded.
- Workflow duration: 1.04 seconds.
- Result: PASS.

### Test 3 - Negative Control

- Incident number: 10
- Title: SOAR-CONTROL-003 - Automation Scope Validation
- Severity: Medium
- Expected result: No automatic playbook invocation.
- Automated context comment: None observed.
- Automated investigation task: None observed.
- Additional Logic App execution: None observed.
- Result: PASS.

The negative control did not match the temporary SOAR-TEST-
title condition. Its lack of execution demonstrated scope
enforcement during the observation period.

## 9. Validation Results

| Validation metric | Result |
|---|---|
| Test scenarios passed | 3/3 |
| Expected positive executions | 2 |
| Successful executions | 2 |
| Failed executions observed | 0 |
| Automated comments created | 2 |
| Investigation tasks created | 2 |
| Unintended negative-control executions observed | 0 |
| Average successful workflow duration | 1.105 seconds |

The recorded durations represent Logic App workflow
execution time, not total detection-to-response latency.

The run history verified that the unselected task branch
was skipped during each positive test.

## 10. Human-in-the-Loop Incident Response

Both positive test investigation tasks were manually marked
as completed after validation.

All three synthetic incidents were manually closed using
the Benign Positive - Suspicious but expected classification.

Closure comments documented the purpose, observed behavior,
and results of each authorized test.

No automated account disabling, network isolation,
resource deletion, or incident closure was performed.

The final incident overview displayed zero open incidents
within the selected monitoring period.

## 11. Configuration as Code

The published Logic App and permanent automation rule were
exported and preserved as JSON.

### Public Configuration Files

- 04-Configuration-Exports/pb-sentinel-incident-triage.json
- 04-Configuration-Exports/AUTO-001-SOC-Incident-Triage.json

The original exports were retained privately outside the
project repository.

The public Logic App export replaces subscription and
resource group identifiers with example values. The
workflow definition remained unchanged.

The automation rule ARM template parameterizes:

- Workspace name.
- Automation rule identifier.
- Six analytics rule identifiers.
- Playbook resource identifier.
- Tenant identifier.

The sanitized automation rule passed JSON parsing and
structural verification, including validation of its six
analytics rule references.

Original automation rule export integrity was checked
using SHA-256.

Neither sanitized configuration was redeployed into another
Azure environment. Target resources, permissions, connections,
and parameter values must be configured before deployment.

## 12. Security and Operational Safeguards

The implementation incorporates:

- Managed identity authentication.
- Workspace-scoped incident management authorization.
- Explicit playbook invocation permissions.
- Restricted automation scope during testing.
- Creation-only automation triggering.
- Separate severity-based investigation routes.
- Human-controlled containment and closure.
- Private preservation of original configuration exports.
- Sanitization of public configuration references.

## 13. Limitations and Future Enhancements

The controlled validation exercised both decision branches
using Medium and Informational severity incidents.

High and Low severities were included in the implemented
routing logic but were not independently tested.

The negative control was evaluated during a bounded
observation period.

The final six-detection configuration was verified in the
portal and exported ARM template. A newly generated
analytics incident was not used to repeat end-to-end
validation after the final scope change.

Additional production-oriented improvements could include:

- Explicit handling of unexpected severity values.
- Error-handling scopes and failure notifications.
- Duplicate task prevention and idempotency.
- Independent High and Low severity validation.
- End-to-end analytics-triggered regression testing.
- Approval-based containment workflows.
- Operational monitoring and response latency metrics.

The current workflow requires successful incident comment
creation before evaluating severity and creating a task.
A failed comment action can therefore prevent task creation.

## 14. Evidence

Phase 12 implementation and validation evidence is preserved
in screenshots 386 through 425.

Evidence includes:

- Logic App deployment.
- Managed identity configuration.
- Role assignment and authorization.
- Workflow action configuration.
- Published workflow.
- Automation rule configuration.
- Positive and negative validation scenarios.
- Incident comments and investigation tasks.
- Logic App execution history.
- Human-controlled incident closure.
- Configuration export and sanitization results.

## 15. Conclusion

Phase 12 successfully implemented and validated a
managed-identity-authenticated SOAR workflow integrating
Microsoft Sentinel with Azure Logic Apps.

The solution automated incident enrichment and investigation
task routing while retaining human authority over response
decisions.

Both workflow branches and the temporary automation scope
were successfully validated through controlled synthetic
incident testing.

The permanent automation configuration targets six custom
analytics rules, and sanitized configuration exports support
technical documentation and future reproducibility.