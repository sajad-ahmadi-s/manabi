# Manabi (学び)

**An exam platform for organizers and students**, built with Flutter, a Go API and PostgreSQL. Design an exam, share access, collect answers and release results across iOS, Android and Web.

[Watch the walkthrough](screenshots/portfolio/walkthrough.mp4) · [Explore the offline classroom](DEMO.md) · [Backend repository](https://github.com/sajad-ahmadi-s/manabi-backend) · [API contract](https://github.com/sajad-ahmadi-s/manabi-backend/blob/main/docs/openapi.yaml)

### A classroom from both sides

<table>
<tr><td align="center"><strong>Organizer dashboard</strong></td><td align="center"><strong>Create an exam</strong></td><td align="center"><strong>Student dashboard</strong></td></tr>
<tr><td><img src="screenshots/portfolio/organizer.png" alt="Organizer dashboard with sample exams" width="260"></td><td><img src="screenshots/portfolio/create-exam.png" alt="Exam creation with scoring and practice options" width="260"></td><td><img src="screenshots/portfolio/student.png" alt="Student dashboard and available exams" width="260"></td></tr>
<tr><td align="center"><strong>Mark written work</strong></td><td align="center"><strong>Persian and dark mode</strong></td><td align="center"><strong>Web layout</strong></td></tr>
<tr><td><img src="screenshots/portfolio/marking.png" alt="Organizer reviewing a sample written answer" width="260"></td><td><img src="screenshots/portfolio/persian-settings.png" alt="Persian settings in dark mode at enlarged text size" width="260"></td><td><img src="screenshots/portfolio/web-dark.png" alt="Organizer dashboard in the web layout and dark mode" width="480"></td></tr>
</table>

The silent walkthrough and screenshots use the offline classroom and fictional sample data. The classroom simulates accounts, schedules and subscriptions on the device. Connected mode uses the separate backend.

### Product and engineering

- Organizers create multiple-choice or descriptive exams, configure schedules and answer keys, review written submissions and release results.
- Students enter an exam, save answers, submit written pages and see released results. Practice attempts are supported where enabled.
- English and Persian interfaces support left-to-right and right-to-left layouts, multiple themes and responsive screens.
- The Go backend implements authenticated API routes for exams, attempts, image uploads, marking and results. PostgreSQL stores the application records, and configured file storage holds uploaded files. A separate QOR5 application supports staff administration.
- Flutter features use Cubits and typed repositories. The shared UI kit is also used by Tsuishin. Automated tests cover app workflows and backend behavior, with PostgreSQL integration tests configured for an isolated database in CI.

```mermaid
flowchart LR
  O[Organizer] --> F[Flutter app]
  S[Student] --> F
  F -->|Connected mode| API[Go HTTP API]
  F -->|Offline classroom| L[Local demo data]
  API --> DB[(PostgreSQL)]
  API --> FS[File storage]
  A[Staff] --> ADMIN[QOR5 admin]
  ADMIN --> DB
```

The app, backend and shared UI kit are available on GitHub. A hosted demo has not yet been published.


Create exams, submit answers and review results. Try the [offline classroom](DEMO.md) without an account or backend.

Manabi and Tsuishin share the same [UI Kit](https://github.com/sajad-ahmadi-s/ui_kit). Flutter resolves it from `../ui_kit`. The old `packages/ui_kit` directory is inactive.

## Shared UI Kit setup

Keep `manabi/` and `ui_kit/` in the same parent directory. If you already have the shared checkout, keep your working tree and skip the clone. If it is missing, run these commands from the Manabi root.

```sh
git clone https://github.com/sajad-ahmadi-s/ui_kit.git ../ui_kit
git -C ../ui_kit switch --detach 6d668cf7dd65d6eb4555949a7be9d6e2a067c64b
```

For CI, check out both repositories side by side and use the UI Kit revision above. The pinned revision includes the shared button alignment and input accessibility fixes. The path dependency in `pubspec.lock` does not pin the kit revision. Run `git -C ../ui_kit rev-parse HEAD` to check your local revision.

## Continuous integration

The Flutter workflow checks out the pinned public sibling kit and runs analysis and tests without publishing artifacts. No separate UI kit access token is required.

## Architecture and verification

Features live under `lib/features/`. Widgets communicate with Cubits, which orchestrate typed repositories. Feature rules live in `logic/`. App startup selects local or API-backed repositories. The separate Go backend uses PostgreSQL and file storage.

![Manabi dashboard in the iOS simulator](screenshots/ios-dashboard.png)

Run the repeatable local checks from the repository root.

```sh
sh scripts/check.sh
flutter build apk --debug
flutter build ios --simulator
flutter build web --release
```

The shared kit and Tsuishin have been tested independently. Screen-reader review, native upgrade-retention checks and signed distribution validation remain outstanding.

Before public sharing, verify font and asset rights, including IRANSans. Use fictional screenshots and exclude credentials, private records, backups and uploaded student files.

## Getting Started

Use Flutter 3.50.4 stable with Dart 3.14.4. Android builds use JDK 17 and the checked-in Gradle wrapper configuration.

```sh
flutter --version
flutter pub get --enforce-lockfile
flutter analyze
flutter test
flutter run -d chrome
```

Run the commands from the repository root. To use the API, see [Backend connection](docs/backend_connection.md).

## iOS

The iPhone and iPad target supports iOS 15 and later. Use Xcode and CocoaPods on macOS. From the repository root, start an iOS simulator and run the following commands.

```sh
flutter pub get --enforce-lockfile
flutter build ios --simulator
flutter devices
flutter run -d "SIMULATOR_ID"
```

Replace `SIMULATOR_ID` with the identifier from `flutter devices`. The default launch uses local storage. To connect the simulator to an API running on the same Mac, append `--dart-define=API_BASE_URL=http://127.0.0.1:8080` to the debug run command. Release builds require HTTPS.

Open `ios/Runner.xcworkspace` in Xcode to run the RunnerTests suite or select a signing team for a device. The bundle identifier is `com.azmoonsaz.azmoonSaz`. The app uses Keychain for connected credentials and the Files picker for PDF booklets and answer images. An unsigned device build can be checked with `flutter build ios --release --no-codesign`.
