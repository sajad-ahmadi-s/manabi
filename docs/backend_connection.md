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

The app selects remote repositories for authentication, exams, files, attempts, results, descriptive marking, subscriptions and dashboard data. Some answer keys are cached locally. Server availability and permissions still govern connected operations. The offline classroom simulates schedules, codes and ranking and does not synchronize its data.

See the backend quick start in `manabi_backend/README.md` in a sibling checkout. Docker Compose may map the API to a different host port through `API_HOST_PORT`.

## Browser sessions

For local development, run the API on localhost port 8080 with `http://localhost:3000` in `APP_ALLOWED_ORIGINS`. Use the same hostname on both sides.

```bash
flutter run -d chrome --web-hostname=localhost --web-port=3000 --dart-define=API_BASE_URL=http://localhost:8080
```

The web client enables credentials on both HTTP clients. It omits `X-Client-Type` and sends no refresh token in JSON. On reload, it calls `/v1/auth/refresh` and fetches `/v1/me` after successful rotation. A missing cookie on first load produces a 400 and opens sign-in. Logout revokes the session and expires the cookie when the API is reachable. A failed logout cannot remove an HttpOnly cookie locally.

Native clients send `X-Client-Type: native` and pass `refresh_token` in JSON on refresh and logout. Production uses HTTPS and secure cookies. Keep the app and API on the same site for the default Lax cookie policy.
