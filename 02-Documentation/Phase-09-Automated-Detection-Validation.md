# Phase 9 - Automated Detection Validation and Testing

## Overview

Author: Wesam Basli
Completion date: 2026-12-31

This phase established a repeatable, API-driven detection
validation framework for six Microsoft Sentinel analytics
rules.

## Framework Components

- Test-DetectionArtifacts.ps1
- Invoke-RegressionTests.ps1
- Test-LiveDetectionQueries.ps1
- Invoke-FullValidation.ps1
- Six synthetic KQL regression suites
- SHA-256 regression integrity manifest
- Timestamped CSV validation reports

## Validation Results

| Validation stage | Passed | Total |
|---|---:|---:|
| SHA-256 integrity verification | 12 | 12 |
| Static artifact validation | 54 | 54 |
| Synthetic regression tests | 67 | 67 |
| Live production query execution | 6 | 6 |
| Total | 139 | 139 |

## Regression Coverage

| Detection | Test cases | Result |
|---|---:|---|
| DET-001 | 8 | PASS |
| DET-002 | 13 | PASS |
| DET-003 | 9 | PASS |
| DET-004 | 12 | PASS |
| DET-005 | 16 | PASS |
| DET-006 | 9 | PASS |

Regression testing covers authentication correlation,
Sysmon XML parsing, suspicious process detection,
identity enrichment, Azure resource extraction,
multi-source event correlation, ingestion delays,
duplicate events and temporal boundaries.

## Negative Pipeline Test

An isolated copy of a regression query was modified
to produce a SHA-256 mismatch.

Expected behavior:

- Reject the changed artifact.
- Stop the validation pipeline.
- Skip subsequent validation stages.
- Return a nonzero process exit code.

Actual behavior: all expected conditions were satisfied.

The original detection files and Azure environment
remained unchanged.

## Execution Method

The framework uses PowerShell and the Azure CLI to
submit KQL requests through the Azure Monitor Logs API.

Authentication uses the existing Azure CLI session.
No access tokens or credentials are stored in the
validation scripts or reports.

## Limitations

Static checks do not constitute full ARM or YAML
schema validation.

Regression suites use synthetic telemetry and copies
of production detection logic. The integrity manifest
identifies file changes but does not independently
prove semantic equivalence.

Direct live-query execution validates query
compatibility, not scheduled Sentinel rule execution
or positive end-to-end event detection.

DET-006 live Event ID 1102 ingestion and production
rule execution history remain unverified.

The framework supports CI/CD-compatible exit codes,
but an external CI/CD pipeline has not been deployed.

## Evidence

Screenshots 312-322 document static validation,
individual regression suites, programmatic execution,
live query testing, master pipeline execution and
controlled failure handling.

## Final State

All four master validation stages passed.

The controlled negative test also behaved as expected.

The validation framework is repeatable through a
single PowerShell launcher.
