# Backend Connection

## Modes

The app remains local-first unless an API origin is supplied at build or run time:

```bash
flutter run
```

To connect to a running development API from an Android emulator:

```bash
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8080
```

For a physical device, replace `10.0.2.2` with the reachable LAN hostname or IP address. Use an HTTPS origin for release builds; the app rejects insecure release configuration. Android permits HTTP only in debug builds.

## Connected backend flows

| App flow | Backend behavior |
| --- | --- |
| Sign up, sign in, restore, refresh, sign out | API-backed; access and refresh tokens are stored using platform secure storage. |
| Organizer dashboard | Reads the organizer's server-side exam list. |
| Drafts, schedules, answer keys, booklets | Create/update through the API; answer keys are mirrored locally only to keep the existing preview flow working. |
| Publishing | Calls the server publication endpoint and applies server lifecycle and quota rules. |

The backend currently requires an active organizer subscription before it can publish an exam. Subscription provisioning is not exposed to the app yet, so a development organizer needs an entitlement provisioned in the backend database or future subscription API.

## Local-only flows for now

Student exam discovery and attempts, released results, descriptive answer uploads and marking, protected booklet downloads, and subscription management do not yet have server endpoints. Their existing local behavior remains available, but they are not synchronized when `API_BASE_URL` is configured.

For web builds, use HTTPS (or localhost during development), because secure token storage follows browser secure-context requirements.
