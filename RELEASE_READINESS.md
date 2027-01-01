# Release readiness

## Android signing

Debug builds use the standard debug key. Release builds require an externally managed keystore and these environment variables.

- `MANABI_KEYSTORE_PATH`
- `MANABI_KEYSTORE_PASSWORD`
- `MANABI_KEY_ALIAS`
- `MANABI_KEY_PASSWORD`

Provide values through a local secret store or protected CI environment. Keep the keystore outside the repository. Use `flutter build appbundle --release` after configuring the release key. The Gradle configuration rejects explicitly requested release tasks when credentials are missing. Verify the signed bundle with the intended distribution certificate before uploading.

## iOS signing

Select the distribution team and provisioning profile in Xcode or the protected CI signing environment. Preserve the existing bundle identifier and Keychain entitlements. Verify a signed archive and an in-place upgrade using the same team and bundle identifier before distribution. Simulator builds do not verify distribution signing.

## Fonts and assets

The app uses the shared UI kit's Vazirmatn font. The accompanying SIL OFL notice is bundled from the kit in `assets/licenses/ui-kit-fonts.txt`. Inter Tight and JetBrains Mono notices are included in the same file.

Legacy IRANSans files remain in the repository and its history. They are excluded from the active Flutter font bundle. Confirm redistribution rights or separately approve a repository cleanup before making the repository public. Review ownership and licenses for icons, logos, demo PDFs and screenshots before sharing. Keep real student data private.

## Secrets and deployment

A pattern scan of tracked history and current source found no matches for common private-key, GitHub, AWS, Slack or JWT formats. This is a limited scan. Review all history, ignored local files, build artifacts and CI settings with a comprehensive secret scanner before changing visibility. Rotate any exposed credentials.

Use HTTPS for connected production builds. Configure the backend with distinct production secrets, secure cookies, allowed origins, private storage, database backups and SMTP. See the backend deployment checklist. Confirm the shared kit and both repositories are accessible to the intended audience.

## Secrets audit and shared UI kit pin — 2027-01-01

Gitleaks 8.30.1 scanned reachable Git history (`--all`) and snapshots of tracked and untracked, non-ignored files in Manabi, the backend and the shared UI kit. The history scans reported no findings. The Manabi working-tree scan reported two occurrences of a fictional password in `test/features/demo/classroom_test.dart`, used with `.test` email addresses. The other working-tree scans reported no findings. This is a pattern-based scan and does not prove the absence of secrets. Ignored files, external CI configuration, archive contents and unreachable Git objects were outside its scope.

At the time of the audit, the UI kit revision pinned in CI had the same committed file tree as the local UI kit HEAD, with additional uncommitted changes to actions and form fields. The later CI pin update is recorded below.

## Approval

Publishing, changing repository visibility, pushing commits and deploying services require separate approval. Native upgrade retention, interruption testing and signed distribution artifacts remain outstanding.

## Shared UI kit CI pin update

The seven reviewed UI kit changes were committed on the public repository history as `6d668cf7dd65d6eb4555949a7be9d6e2a067c64b` and pushed to its main branch. Manabi CI pins this revision and checks out the public repository without a separate token. The original local UI kit working tree retains the same changes because its independent history was preserved. Verify the workflow in GitHub after Manabi changes are pushed.

## Local CI verification

The published UI kit revision was cloned without a personal access token and checked out at the pinned hash. Its library, tests and package manifest match the isolated kit used for the successful Manabi CI script run. That run passed Flutter analysis and 160 tests. `actionlint` passed for the app and backend workflow files. The updated app workflow remains uncommitted and has not run on GitHub.

Android release-signing environment variables were not configured during this check. The previously built Android bundle used a disposable test certificate and must be rebuilt and verified with the intended distribution identity. An iOS distribution identity is present, but its team must be confirmed before using it for Manabi.

## Additional local release checks

Race-enabled backend integration tests passed against a fresh database in an isolated PostgreSQL 18 cluster. The cluster was stopped afterward. Gitleaks 8.30.1 reported no matches in the built `build/web` directory. This is a pattern-based scan, not proof that the artifact contains no sensitive information.

No files named IRANSans were found in the current web build, unsigned iOS app bundle or test-signed Android app bundle. The IRANSans files remain tracked in the repository and in its history, so this artifact check does not establish redistribution rights for the source repository.

The two bundled sample PDFs have one page each and no embedded JavaScript according to `pdfinfo`. Their ownership and the provenance of the legacy SVG icons have not been established. The unsigned iOS app bundle contains framework-provided privacy manifests, and no app-owned `PrivacyInfo.xcprivacy` was found in the iOS source. Review the app's data practices and applicable store disclosures before distribution.


## Data inventory for disclosure review

This inventory reflects source inspection and is a starting point for the actual deployment and store disclosures. It is not a completed privacy assessment.

- Local and offline-demo repositories use shared preferences for classroom and application data. Clearing local app or browser data can remove locally stored data.
- In connected mode, native access and refresh tokens use the operating system secure store. The browser keeps access credentials in memory and uses an HTTP-only refresh cookie.
- Connected features exchange account details, exam and attempt data, and uploaded booklet or answer files with the configured backend. The database schema includes email, password hashes, session user agents and audit-event source IP addresses.
- The API client enables a network logging interceptor outside release mode. Review debug logs before sharing them and use fictional data in demonstrations.
- Verify the actual deployment's logs, retention periods, hosting providers, storage, deletion process, and any third-party SDK behavior before completing a privacy policy or platform disclosures.

## Isolated backup and restore verification

The backend's documented backup script was run against a disposable PostgreSQL 18 database containing integration-test data and a fictional account. The restore into a fresh disposable database completed with 16 public tables. An API process pointed at the restored database returned HTTP 200 from `/readyz`, and the fictional account logged in successfully. Both API processes and the database cluster were stopped after the test.

This verified the local database recovery path only. Uploaded file storage was not included in the PostgreSQL dump and was not restored or verified. Production backup encryption, retention, recovery timing and the complete database-plus-file restore remain to be verified in the selected deployment environment.

## Backup script target safety

The backup verification script now compares PostgreSQL cluster identifiers and database OIDs through both connections before backup and again before restore. It rejects matching, unavailable or changed identities. Automated tests cover matching, inaccessible, malformed and rerouted identities, and a distinct target. Real PostgreSQL tests rejected the same database through different users, hostnames and Unix socket aliases, and restored successfully to a distinct disposable database. The identity check requires permission to call `pg_control_system()` and stops if verification is unavailable.

Use stable, direct database endpoints. The checks cannot prevent a proxy or multi-host connection from changing its destination after the last check and before `pg_restore` connects. The restore uses `pg_restore --clean`, so independently verify that the target is disposable. The complete production database and file-storage recovery remains to be tested in the chosen environment.

## Local backend container check

The backend Dockerfile built successfully into the local-only image `manabi-backend:local-release-check-20270101`. A container run confirmed its configured user is the unprivileged `azmoon` account (UID 10001). The API and admin commands also cross-compiled for Linux. That image predates the dependency updates and must not be used for release. The image was not pushed, vulnerability-scanned or tested against a production deployment.

## Go dependency vulnerability check

A local `govulncheck ./...` scan initially reported 13 reachable advisories affecting Excelize 2.11.0 and `golang.org/x/net` 0.58.0. Excelize was updated to 2.11.1 and `x/net` to 0.64.0, along with their required transitive dependencies. The updated working tree passed the backend check script, and an isolated copy with identical `go.mod` and `go.sum` passed race-enabled PostgreSQL integration tests. A subsequent `govulncheck ./...` reported no vulnerabilities. This is a point-in-time result and should be repeated before deployment.

The backend image `manabi-backend:local-release-check-fixed-20270101` was built after the dependency updates but used Go 1.27.1. Binary scans flagged standard-library vulnerabilities in that image. It is superseded and must not be used for release.

## Patched Go toolchain and image
The backend minimum Go version and Docker builder were updated to 1.27.5. CI reads the minimum version from `go.mod`. Backend checks and the race suite passed with that version. A new local-only image, `manabi-backend:local-go1275-evaluation`, was built from an isolated source copy whose application code and dependency manifests match the working tree. Its container ran as UID 10001. `govulncheck -mode=binary` reported no vulnerabilities in either binary extracted from that image. A later operating-system scan found Alpine package vulnerabilities, so the image is superseded. See the final local image check below.

## Final local image check
A Trivy 0.77.0 scan of the Go 1.27.5 evaluation image found 43 Alpine package findings, including 13 high-severity package findings. The runtime Dockerfile was updated to apply available Alpine package upgrades during the build. The resulting local image `manabi-backend:local-alpine-security-evaluation` (ID `sha256:da8de136b0d251c92c6156a3496cd7af6a5066e89c2c38d02cfd0e225531bff8`) had no findings in the same Trivy database for Alpine or the two Go binaries. The source, dependency manifests and Dockerfile used for that image were compared with the current working tree.

A temporary isolated PostgreSQL 18.7 container and the rebuilt API image passed migrations, readiness, registration and login using a fictional account. The test containers, anonymous test volume and network were removed afterward. The backend runs as UID 10001. The image has not been deployed, and scans are point-in-time checks that must be repeated before deployment. `apk upgrade` pulls the current packages from the configured Alpine repository during an uncached build, so package versions may change across builds. Establish an image digest and rebuild/scan policy for the intended deployment.
