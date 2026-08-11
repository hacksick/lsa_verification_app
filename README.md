# LSA Verification & Data Lineage Integration

A Flutter implementation of the HabotConnect hiring project for the Flutter Mobile App Developer role.

The app models one secure compliance gate: it verifies an LSA record only after parent consent and data-lineage checks succeed. The interface is a stateless `LsaVerificationScreen`; input orchestration is isolated in `LsaVerificationFlow` and `VerificationController`.

## Run locally

```bash
flutter pub get
flutter run
```

Run quality checks:

```bash
flutter analyze
flutter test
```

## Requirement coverage

| Project requirement | Implementation |
| --- | --- |
| Stateless Flutter screen | `LsaVerificationScreen` is a `StatelessWidget`; the flow/controller own orchestration outside its presentation boundary. |
| Required UI | Header: **LSA Onboarding Gate** / **HabotConnect Data Compliance**; LSA ID, consent input, read-only predecessor ID, **Verify & Submit**, and a live system-state banner. |
| Material design | Material 3 controls, mobile-first spacing, accessible tap targets, keyboard dismissal, and field clear actions. |
| Metadata headers | `MetadataFactory` injects `x-trace-id` (UUID) and `x-logic-hash` (SHA-256 of the canonical JSON payload). |
| Data lineage | A blank `predecessor_id` raises the fail-closed path before the API adapter is called. |
| Fail-closed security | API timeout/error/null status quarantines the submission, clears consent in the flow, disables submission, and displays the quarantined state. |
| UI friction logging | Focusing the consent field starts a five-second timer. A stall logs `[UI_FRICTION_LOG]` to the debug stream. |

## Architecture

```text
LsaVerificationScreen (stateless presentation)
  └─ LsaVerificationFlow (input lifecycle/orchestration)
       └─ VerificationController (state transitions and fail-closed policy)
            └─ ComplianceApi
                 ├─ HttpComplianceApi (production protocol implementation)
                 └─ FakeComplianceApi (deterministic hiring-project demo)
```

`VerificationRequest` is the single payload model. UI fields map directly to it:

| UI field | Payload field |
| --- | --- |
| LSA ID | `lsa_id` |
| Parent consent code | `parent_consent_code` |
| Read-only lineage reference | `predecessor_id` |
| Submission time | `timestamp_utc` |

## API protocol

`HttpComplianceApi` implements the supplied mock protocol:

```text
POST https://api.habotconnect.com/v1/compliance/verify
Content-Type: application/json
x-trace-id: <UUID v4>
x-logic-hash: <SHA-256 hex string>
```

The supplied endpoint is mock-only. The default `FakeComplianceApi` is intentionally used for the demonstration build so every mandatory scenario is deterministic; the production adapter remains in the codebase for protocol review.

## Required demo cases

In a debug build, tap **Demo test cases** at the bottom of the screen.

1. **Valid submission**: loads `PCC-2026-9901` with `PRED-9982-XYZ`; submit to show Success and the verified sheet.
2. **Missing lineage**: clears `predecessor_id`; submit to show **Quarantined (Fail-Closed)** without a network call.
3. **Fail-closed API error**: loads `TIMEOUT`; submit to simulate an API failure. The consent value is cleared and further submission is locked.

## Tests

The automated test suite covers:

- valid submission reaches Success;
- missing lineage makes no API call and quarantines data;
- API failure quarantines data and locks submission;
- metadata contains a UUID trace ID and a 64-character SHA-256 logic hash.

## Continuous integration

`.github/workflows/flutter-quality.yml` runs `flutter analyze`, `flutter test`,
and an Android debug build on every pull request and push to `main`.

## Submission notes

For the hiring submission, publish this repository publicly and provide its URL alongside the presentation URL. Record a 2–3 minute walkthrough demonstrating the three cases above, then place that video link on slide 2 or 3 of the presentation.
