# Microsoft Azure & Sentinel - Threat Detection, SOC Operations and SOAR

An end-to-end cloud security operations laboratory integrating
Microsoft Sentinel, Azure infrastructure, custom KQL detections,
automated detection validation, SOC investigations, security
monitoring, and automated incident response.

**Author:** Wesam Basli

## Project Highlights

| Achievement | Result |
|---|---:|
| Custom Sentinel analytics rules | 6 |
| KQL detection query files | 12 |
| Automated detection validation checks | 139/139 passed |
| Synthetic regression tests | 67/67 passed |
| Documented SOC investigations | 5 |
| SOC workbook query panels | 14 |
| SOAR validation scenarios | 3/3 passed |
| Average successful SOAR workflow runtime | 1.105 seconds |

The 67 regression tests are included in the 139 total
detection validation checks.

## Technology Stack

- Microsoft Azure
- Microsoft Sentinel
- Azure Monitor Agent
- Azure Log Analytics
- Azure Logic Apps
- Azure Workbooks
- Terraform
- PowerShell
- Kusto Query Language (KQL)
- Windows Server 2022
- Sysmon
- Azure CLI
- Managed identity and Azure RBAC
- MITRE ATT&CK

## Architecture

```mermaid
flowchart TD

    A["Windows Server - Security Logs and Sysmon"]
    B["Azure Control-Plane Activity"]
    C["Azure Monitor Agent and DCRs"]
    D["Azure Activity Log Collection"]
    E["Azure Log Analytics"]
    F["Microsoft Sentinel"]
    G["Six Custom KQL Analytics Rules"]
    H["SOC Workbook - 14 Query Panels"]
    I["Security Incidents"]
    J["AUTO-001 Automation Rule"]
    K["Azure Logic Apps - SOAR"]
    L["Managed Identity"]
    M["Incident Enrichment"]
    N{"High or Medium Severity?"}
    O["Priority Investigation Task"]
    P["Standard Investigation Task"]
    Q["Human SOC Analyst"]

    A --> C
    B --> D
    C --> E
    D --> E
    E --> F
    E --> H
    F --> G
    G --> I
    I --> H
    I --> J
    J --> K
    I -.-> Q
    L -.-> K
    K --> M
    M --> N
    N -->|Yes| O
    N -->|No| P
    O --> Q
    P --> Q

    classDef telemetry fill:#164e63,color:#ffffff,stroke:#0891b2
    classDef azure fill:#1e40af,color:#ffffff,stroke:#60a5fa
    classDef detection fill:#134e4a,color:#ffffff,stroke:#14b8a6
    classDef soar fill:#581c87,color:#ffffff,stroke:#a855f7
    classDef priority fill:#7f1d1d,color:#ffffff,stroke:#ef4444
    classDef standard fill:#14532d,color:#ffffff,stroke:#22c55e
    classDef analyst fill:#334155,color:#ffffff,stroke:#94a3b8

    class A,B,C,D telemetry
    class E,F,H,I azure
    class G detection
    class J,K,L,M,N soar
    class O priority
    class P standard
    class Q analyst
```

The permanent automation rule targets the six custom
analytics rules. Human analysts retain responsibility
for containment, investigation, and incident closure.

[View the detailed project architecture](02-Documentation/Project-Architecture.md)

## Detection Engineering

Six custom detections were developed using Windows
security telemetry, Sysmon, and Azure control-plane logs.

| ID | Detection | Validation report |
|---|---|---|
| DET-001 | Repeated logon failures followed by success | [Report](02-Documentation/DET-001-Live-Validation.md) |
| DET-002 | Suspicious PowerShell execution | [Report](02-Documentation/DET-002-Live-Validation.md) |
| DET-003 | Local administrator membership changes | [Report](02-Documentation/DET-003-Live-Validation.md) |
| DET-004 | Azure NSG security rule modifications | [Report](02-Documentation/DET-004-Live-Validation.md) |
| DET-005 | Cloud-to-endpoint activity correlation | [Report](02-Documentation/DET-005-Live-Validation.md) |
| DET-006 | Windows security audit log clearing | [Report](02-Documentation/DET-006-Validation.md) |

Each detection includes investigation KQL, scheduled
analytics KQL, JSON rule configuration, and YAML metadata.

### Cross-Source Detection

DET-005 correlates Azure VM management activity with
suspicious PowerShell process execution on the endpoint.

This detection demonstrates multi-source event
correlation across the cloud control plane and
Windows endpoint telemetry.

A documented investigation identified an approximately
14.677-second temporal association between the
investigated cloud and endpoint events.

Temporal correlation alone does not establish causation.

[Browse detection artifacts](detections/)

## Automated Detection Validation

A repeatable PowerShell framework validates detection
artifacts and executes KQL regression suites through
the Azure Monitor Logs API.

| Validation stage | Passed | Total |
|---|---:|---:|
| SHA-256 integrity verification | 12 | 12 |
| Static artifact validation | 54 | 54 |
| Synthetic regression tests | 67 | 67 |
| Live production-query execution | 6 | 6 |
| Total | 139 | 139 |

Regression scenarios cover event correlation, parsing,
identity enrichment, duplicate events, ingestion delays,
and temporal boundaries.

A separate controlled integrity failure test verified
that modified regression artifacts were rejected and
subsequent validation stages stopped.

The framework supports automation-compatible exit codes,
although an external CI/CD pipeline was not deployed.

- [Validation framework](validation/)
- [Technical validation report](02-Documentation/Phase-09-Automated-Detection-Validation.md)

## SOC Investigations

Five documented investigations demonstrate security
telemetry analysis, timeline reconstruction, detection
validation, entity context, and incident disposition.

| ID | Investigation |
|---|---|
| INV-001 | [Authentication investigation](05-Investigations/INV-001-Authentication-Investigation.md) |
| INV-002 | [Suspicious PowerShell investigation](05-Investigations/INV-002-PowerShell-Investigation.md) |
| INV-003 | [Privileged membership investigation](05-Investigations/INV-003-Privileged-Membership-Investigation.md) |
| INV-004 | [Azure NSG investigation](05-Investigations/INV-004-Azure-NSG-Investigation.md) |
| INV-005 | [Cross-source correlation investigation](05-Investigations/INV-005-Cross-Source-Correlation-Investigation.md) |

## SOC Monitoring and Visualization

A centralized Azure Workbook contains 14 query panels
for monitoring incidents, authentication activity,
endpoint processes, privileged membership changes,
cloud resource activity, detection coverage, and
telemetry ingestion health.

The workbook includes a configurable time-range parameter.

- [SOC workbook documentation](02-Documentation/Phase-11-SOC-Monitoring-and-Security-Workbooks.md)
- [Sanitized workbook configuration](04-Configuration-Exports/SOC-Operations-and-Detection-Monitoring.json)

## SOAR and Automated Incident Response

A Microsoft Sentinel automation rule invokes an Azure
Logic Apps playbook authenticated using a system-assigned
managed identity.

The playbook performs:

1. Dynamic incident context collection.
2. Automated incident comment creation.
3. Severity-based investigation routing.
4. Analyst investigation task creation.

It does not automatically contain systems or close incidents.

### Controlled SOAR Validation

| Scenario | Expected behavior | Result |
|---|---|---|
| Medium severity | Priority investigation task | PASS |
| Informational severity | Standard investigation task | PASS |
| Negative control | No automatic invocation | PASS |

Both expected workflow executions succeeded.

The average successful workflow execution time was
1.105 seconds. This measurement excludes upstream
detection and incident creation latency.

The final automation configuration targets all six
custom analytics rules.

- [SOAR technical documentation](02-Documentation/Phase-12-SOAR-and-Automated-Incident-Response.md)
- [Logic App workflow](04-Configuration-Exports/pb-sentinel-incident-triage.json)
- [Automation rule configuration](04-Configuration-Exports/AUTO-001-SOC-Incident-Triage.json)

## Infrastructure and Configuration Management

Terraform was used to configure portions of the Azure
infrastructure and telemetry collection environment.

Additional components were configured through Azure
management interfaces.

The project uses managed identity authentication,
scoped Azure RBAC, sanitized configuration exports,
and exclusion of private deployment artifacts.

Original configuration exports, Terraform state,
execution plans, credentials, and provider binaries
are retained outside the public repository or excluded
from publication.

Sanitized configuration files require environment-specific
parameters and target resources before deployment.

## Repository Organization

| Directory | Purpose |
|---|---|
| 01-Screenshots | Selected, reviewed implementation and validation evidence |
| 02-Documentation | Architecture, technical reports and validation documentation |
| 04-Configuration-Exports | Sanitized workbook, playbook and automation configurations |
| 05-Investigations | Five SOC investigation reports |
| detections | KQL queries, analytics rule JSON and detection metadata |
| infrastructure | Reviewed infrastructure-as-code source |
| threat-emulation | Authorized laboratory validation scripts |
| validation | Validation framework, regression suites and results |

## Reproducing the Laboratory

The source files and documentation are provided as a
technical reference for building a similar authorized
Azure security operations environment.

Reproduction requires an Azure subscription, appropriate
permissions, compatible Azure resources, Terraform,
Azure CLI, and PowerShell.

Review the infrastructure configuration and replace
environment-specific references before deployment.

Review threat emulation scripts before execution.
Only execute them in an isolated and authorized
laboratory environment.

The sanitized configuration exports have not been
independently redeployed into a separate Azure environment.

## Scope and Limitations

- All security testing was performed in an authorized
  laboratory environment.
- Synthetic incidents do not represent real security
  compromises.
- Successful query execution does not independently
  establish positive end-to-end scheduled detection.
- DET-006 was regression-tested without clearing an
  actual Windows audit log.
- SOAR validation exercised both branches with temporary
  test scope and included a negative control.
- The final six-detection automation scope was configured
  and inspected but not independently re-tested using a
  newly generated analytics incident.
- The project is a laboratory implementation, not a
  production-ready enterprise SOC platform.

## Technical Documentation

- [Final technical report](02-Documentation/Final-Technical-Report.md)
- [Detailed project architecture](02-Documentation/Project-Architecture.md)
- [Automated detection validation](02-Documentation/Phase-09-Automated-Detection-Validation.md)
- [SOC investigations and threat hunting](02-Documentation/Phase-10-SOC-Investigations-and-Threat-Hunting.md)
- [SOC monitoring and workbooks](02-Documentation/Phase-11-SOC-Monitoring-and-Security-Workbooks.md)
- [SOAR and automated incident response](02-Documentation/Phase-12-SOAR-and-Automated-Incident-Response.md)

## Author

**Wesam Basli**

Cybersecurity undergraduate at the University of South Florida.

Interests include security operations, detection engineering,
cloud security, threat hunting, and incident response.