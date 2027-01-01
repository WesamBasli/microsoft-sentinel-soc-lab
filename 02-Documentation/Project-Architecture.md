# Microsoft Azure and Sentinel - Laboratory Architecture

**Author:** Wesam Basli
**Environment:** Authorized cybersecurity laboratory
**Cloud platform:** Microsoft Azure
**Region:** West US 2

## Architecture Overview

The laboratory integrates endpoint and cloud-control-plane
telemetry with centralized log collection, custom security
analytics, SOC monitoring, and automated incident triage.

## Logical Architecture

```mermaid
flowchart TD

    subgraph ENDPOINT["Endpoint Telemetry"]
        VM["Windows Server 2022 VM"]
        SECURITY["Windows Security Event Log"]
        SYSMON["Sysmon Operational Log"]
        AMA["Azure Monitor Agent"]
        DCR["Data Collection Rules"]

        VM --> SECURITY
        VM --> SYSMON
        SECURITY --> AMA
        SYSMON --> AMA
        DCR -.-> AMA
    end

    subgraph CLOUD["Cloud Control Plane"]
        AZURE["Azure Resource Management"]
        NSG["NSG Rule Modifications"]
        MANAGE["VM Management Operations"]
        ACTIVITY["Azure Activity Log"]

        AZURE --> NSG
        AZURE --> MANAGE
        NSG --> ACTIVITY
        MANAGE --> ACTIVITY
    end

    subgraph SIEM["Centralized Security Monitoring"]
        LAW["Azure Log Analytics Workspace"]
        TABLE1["SecurityEvent"]
        TABLE2["Event - Sysmon"]
        TABLE3["AzureActivity"]
        SENTINEL["Microsoft Sentinel"]

        LAW --> TABLE1
        LAW --> TABLE2
        LAW --> TABLE3
        TABLE1 --> SENTINEL
        TABLE2 --> SENTINEL
        TABLE3 --> SENTINEL
    end

    AMA --> LAW
    ACTIVITY --> LAW

    subgraph DETECTION["Detection Engineering"]
        DET1["DET-001 - Authentication Correlation"]
        DET2["DET-002 - Suspicious PowerShell"]
        DET3["DET-003 - Administrator Membership"]
        DET4["DET-004 - NSG Modifications"]
        DET5["DET-005 - Cross-Source Correlation"]
        DET6["DET-006 - Audit Log Clearing"]
    end

    SENTINEL --> DET1
    SENTINEL --> DET2
    SENTINEL --> DET3
    SENTINEL --> DET4
    SENTINEL --> DET5
    SENTINEL --> DET6

    DET1 --> INCIDENT["Security Incidents"]
    DET2 --> INCIDENT
    DET3 --> INCIDENT
    DET4 --> INCIDENT
    DET5 --> INCIDENT
    DET6 --> INCIDENT

    LAW --> WORKBOOK["SOC Workbook - 14 Query Panels"]
    INCIDENT --> WORKBOOK

    INCIDENT --> SCOPE{"AUTO-001 Scope Match?"}
    SCOPE -->|No| ANALYST["Human SOC Analyst"]
    SCOPE -->|Yes| PLAYBOOK["Azure Logic Apps - SOAR"]

    MI["System-Assigned Managed Identity"]
    MI -.-> PLAYBOOK

    PLAYBOOK --> CONTEXT["Compose Incident Context"]
    CONTEXT --> COMMENT["Create Incident Comment"]
    COMMENT --> SEVERITY{"High or Medium Severity?"}

    SEVERITY -->|Yes| PRIORITY["Priority Investigation Task"]
    SEVERITY -->|No| STANDARD["Standard Investigation Task"]

    PRIORITY --> ANALYST
    STANDARD --> ANALYST

    ANALYST --> RESPONSE["Investigation and Response Decisions"]

    classDef endpoint fill:#164e63,color:#ffffff,stroke:#0891b2
    classDef cloud fill:#1e40af,color:#ffffff,stroke:#60a5fa
    classDef siem fill:#1e3a8a,color:#ffffff,stroke:#3b82f6
    classDef detection fill:#134e4a,color:#ffffff,stroke:#14b8a6
    classDef soar fill:#581c87,color:#ffffff,stroke:#a855f7
    classDef priority fill:#7f1d1d,color:#ffffff,stroke:#ef4444
    classDef standard fill:#14532d,color:#ffffff,stroke:#22c55e
    classDef human fill:#334155,color:#ffffff,stroke:#94a3b8

    class VM,SECURITY,SYSMON,AMA,DCR endpoint
    class AZURE,NSG,MANAGE,ACTIVITY cloud
    class LAW,TABLE1,TABLE2,TABLE3,SENTINEL,INCIDENT,WORKBOOK siem
    class DET1,DET2,DET3,DET4,DET5,DET6 detection
    class SCOPE,PLAYBOOK,MI,CONTEXT,COMMENT,SEVERITY soar
    class PRIORITY priority
    class STANDARD standard
    class ANALYST,RESPONSE human
```

## Architecture Layers

| Layer | Technology |
|---|---|
| Infrastructure | Azure Virtual Machines and networking |
| Infrastructure as Code | Terraform and AzureRM provider |
| Endpoint collection | Azure Monitor Agent and DCRs |
| Endpoint telemetry | Windows Security logs and Sysmon |
| Cloud telemetry | Azure Activity Logs |
| Centralized storage | Azure Log Analytics |
| SIEM | Microsoft Sentinel |
| Detection engineering | Kusto Query Language |
| SOC monitoring | Azure Workbooks |
| SOAR | Azure Logic Apps |
| Authentication | Managed identity and Azure RBAC |
| Incident response | Human-in-the-loop investigation |
| Validation | PowerShell, synthetic fixtures and live testing |

## Security Boundaries

- The laboratory uses authorized synthetic activity.
- Endpoint and control-plane telemetry are correlated.
- Managed identity is used for playbook authentication.
- Incident management permissions are workspace-scoped.
- Automation is restricted to six custom analytics rules.
- Containment and closure remain human-controlled.
- Sensitive configuration identifiers are excluded from
  public configuration exports.

## Architecture Notes

This diagram represents the logical data and control flow,
not a physical Azure network topology.

The final automation rule covers six custom detections.
Both SOAR branches were independently validated using
synthetic incidents under a temporary test scope.

Infrastructure was configured through a combination of
Terraform and Azure portal configuration.

The diagram does not imply that every configuration
component is deployed through Terraform.

No live subscription identifiers, tenant identifiers,
public IP addresses, or credentials are required to
understand this architecture.