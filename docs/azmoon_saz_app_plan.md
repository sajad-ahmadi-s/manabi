# Azmoon Saz — Product and Delivery Plan

## Review Status

Pre-validation date: 2026-09-10. The plan is suitable for Phase 1 foundation work; backend and product decisions in Section 9 must be resolved before their dependent phases. New choices marked **proposed default** are review recommendations, not confirmed product requirements.

The repository currently contains the generated Flutter counter app and its sample test, not implemented exam features. The installed toolchain is Flutter 3.41.9 stable / Dart 3.11.5; `flutter analyze` passes on that scaffold. This is a baseline check, not feature or architecture validation. No `architecture.md` or `four_principles.md` was found in the supplied workspaces; architecture checks below use the supplied AGENTS.md rules. The voice transcripts referenced by the original plan were not available for this review.

## 1. Purpose and Scope

Build a Persian-first exam platform for Android and the web. Teachers and institutions create, schedule, share, score, and report on multiple-choice and descriptive exams. Students register, join from an exam link, and receive results only after the exam's overall window closes.

### MVP outcomes

- A subscribed organizer can create and publish an exam link.
- A registered student can complete one scored attempt in the main exam, within the permitted time.
- The platform scores objective exams, ranks eligible students, and releases results after the organizer finalizes them.
- A descriptive exam accepts image uploads and supports manual scoring.

### Explicitly out of scope for the MVP

- Internal chat, groups, or channels
- iOS release
- Collaborative exam editing
- Copying an exam template
- A final anti-link-sharing policy beyond authenticated access and one eligible attempt
- **Proposed scope limit:** full offline exam completion and acceptance of answers after the server deadline

**Proposed scope clarification:** an institution uses one organizer account in the MVP. Multi-staff membership and delegated marking require a separate scope decision before the schema is fixed.

## 2. Product Requirements

### 2.1 Accounts and roles

- [ ] Support organizer and student accounts.
- [ ] Require a student to register before entering a scored exam, so the attempt and rank have an identity.
- [ ] Restrict subscription ownership and payment to organizers; students do not pay to take an exam.
- [ ] Associate every exam, attempt, answer, uploaded file, and report with its authorized owner.
- [ ] Enforce ownership and role permissions on the backend; profile updates must not grant privileged roles or subscription entitlements.
- [ ] Preserve the exam-link destination through registration, sign-in, and session restoration; handle expired sessions without creating another attempt.

### 2.2 Exam lifecycle

- [ ] Represent draft, scheduled, active, closed, finalized, and cancelled lifecycle states separately from an optional `archivedAt` timestamp. Archiving must not erase the result-release state.
- [ ] Let an organizer upload a PDF question booklet.
- [ ] Let an organizer select multiple-choice or descriptive type.
- [ ] Record the question count, overall opening and closing date-time, and per-student duration.
- [ ] Generate a shareable exam link only after an exam is ready to publish.
- [ ] Validate publication server-side: positive question count and duration, opening before closing, a verified PDF, complete objective key/scoring settings or descriptive score range, and sufficient entitlement/quota.
- [ ] Apply the proposed lifecycle rules below after product review; do not leave edit and cancellation cut-offs to UI implementation.

### 2.2.1 Lifecycle rules — proposed defaults

| State or action | Rule |
| --- | --- |
| Draft → scheduled | Publish only before the opening time; all publication checks must pass atomically. |
| Scheduled → active → closed | Derive effective access from server time. A delayed background job must never extend exam access. |
| Editing | Permit edits before opening, revalidating publication checks for published exams; freeze booklet, schedule, duration, questions, key, scoring, and practice settings at opening. |
| Cancellation | Permit only before opening. Emergency cancellation after opening is outside the MVP. |
| Closed → finalized | Require all main attempts to be settled and scored; finalize and release results together, atomically, only after closing. |
| Archive | Allow finalized or cancelled exams to leave the default organizer list while retaining records and released-result access. |

Finalized results are immutable in the proposed MVP. A correction/regrade workflow is a separate decision, not an untracked edit to the key or marks.

### 2.3 Multiple-choice exams

- [ ] Display the PDF booklet alongside an accessible answer sheet.
- [ ] Use four choices per question in the first version.
- [ ] Allow navigation, answered/unanswered status, and final submission.
- [ ] Create an organizer-only answer-key entry flow.
- [ ] Automatically score submitted and timed-out main attempts from the frozen key after overall closure, using the backend as the authority.
- [ ] Apply a configurable negative-marking formula. The exact formula is a required input before this feature is implemented.

### 2.4 Main and practice attempts

- [ ] Permit one eligible main attempt per student and exam.
- [ ] Use eligible main attempts for official exam scores and ranking; keep any practice scores and feedback separate.
- [ ] Permit configurable practice attempts without changing the main rank.
- [ ] Persist each submission and clearly label its mode.

### 2.4.1 Attempt integrity and recovery

- [ ] Start a main attempt only while `opensAt <= serverNow < closesAt`. Set `startedAt` on the server and persist `deadlineAt = min(startedAt + duration, closesAt)`.
- [ ] **Proposed default:** permit late starts with a visibly shortened duration; require `0 < duration <= closesAt - opensAt` at publication. Accept writes only while `serverNow < deadlineAt`; no network grace period.
- [ ] Enforce one main attempt with a database uniqueness constraint on student/exam for main mode. Concurrent starts and retries must return the existing attempt without resetting its clock.
- [ ] Autosave answers with server acknowledgements and a revision check so a stale tab cannot silently overwrite newer answers. Show saving, saved, conflict, and retry states.
- [ ] Restore the same attempt after refresh, app resume, or reauthentication; reconcile the countdown against server time. Device-clock changes never extend the deadline.
- [ ] Submit atomically and idempotently, accepting the final answer snapshot only before the deadline. At timeout, seal the last server-accepted answers even when the app is closed; reject subsequent changes.
- [ ] Use retryable server processing for expired attempts and closure, with reconciliation before scoring/finalization. Scheduled work is not the authority for accepting writes.
- [ ] **Proposed default:** timed-out main attempts remain eligible, including blank attempts; students who never start have no result or rank. Distinguish `inProgress`, `submitted`, and `timedOut` from exam lifecycle and UI request status.
- [ ] **Proposed default:** practice is disabled unless configured and is available only after main results are finalized. Practice has its own start/deadline rules, configurable count limit, and no main ranking; never apply the expired main closing time to a practice deadline.

### 2.5 Result release and reports

- [ ] Do not expose answer correctness, score, percentage, rank, feedback, or answer keys to students until both overall closure and organizer finalization. Enforce this in APIs and storage, including direct queries and exports, not only by hiding UI.
- [ ] Calculate objective results after closure and let the organizer finalize their release.
- [ ] Show a student only their own released result and report card.
- [ ] Show the organizer participant results, ranking, correct/wrong/unanswered analysis, and per-student report cards.
- [ ] Export organizer results as PDF and Excel.
- [ ] **Proposed default:** rank eligible main attempts per exam by unrounded score, with competition ties (`1, 2, 2, 4`); use a stable identifier only for display ordering within a tie. Practice never changes this snapshot.
- [ ] Block finalization if any eligible main attempt remains unscored or processing failed. Make retries safe; released report cards and exports must use the same frozen result snapshot.
- [ ] Define negative-score handling, percentage denominator, rounding, and score precision with the formula decision. Do not substitute an assumed formula in code.
- [ ] Export `.pdf` and `.xlsx` with Persian shaping, RTL layout, embedded font support where needed, consistent displayed scores, and user-provided spreadsheet values written as text. Validate the largest supported report before choosing its rendering runtime.

### 2.6 Descriptive exams

- [ ] Display the uploaded PDF booklet.
- [ ] Allow a student to capture or upload one or more answer images before the attempt deadline.
- [ ] Let the organizer review images and enter a manual score.
- [ ] Use 0–20 as the default scoring range; retain an explicit option to support another organizer-defined range later.
- [ ] **Proposed default:** one total score per attempt on a fixed 0–20 range in the MVP; custom ranges and per-question rubrics are later work. Distinguish unmarked (`null`) from an explicit zero and require every eligible main attempt to be marked before release.
- [ ] Preview, order, replace, and remove answer images before submission. Freeze the selected image list on submission/timeout; organizer marking must not mutate student uploads.
- [ ] Accept only uploads fully stored, verified, and attached to the attempt before its deadline. Show upload progress and failure; an upload started before the deadline is not automatically eligible.
- [ ] Validate file contents, permitted types, per-file size, total bytes, and image count server-side. Prevent overwriting accepted objects and clean up unattached uploads with bounded storage reservations.

### 2.7 Subscription and quotas

- [ ] Offer monthly and annual organizer plans.
- [ ] Enforce plan quotas server-side.
- [ ] Define quotas for active exams, participants, exam volume per subscription period, and file storage.
- [ ] Show the organizer current usage and plan limits.
- [ ] Implement entitlement records and atomic quota reservations before exam publication and attempt creation, independently of the later payment UI.
- [ ] **Proposed defaults:** active-exam quota counts scheduled and active exams; participant quota counts distinct main attempts per exam at start; period volume counts first publication once per exam; storage counts retained files and outstanding upload reservations. Practice has separate limits and still consumes storage.
- [ ] **Proposed default:** reserve published-exam capacity through closure so later subscription expiry/downgrade cannot interrupt students; block new publication and quota increases when entitlement is unavailable. Reports remain readable under the agreed retention policy.
- [ ] Confirm these definitions, practice capacity, renewal boundaries, and cancellation/storage-release behavior with commercial limits before Phase 3.

## 3. Cross-Platform and Localization Requirements

- [ ] Deliver Android and responsive web from one stable Flutter project.
- [ ] Make Persian (`fa`) the default locale and right-to-left layout direction.
- [ ] Add English (`en`) as the first additional locale with left-to-right layout direction.
- [ ] Use only localized strings in UI; no Persian or English presentation text may be hard-coded in widgets, Cubits, repositories, or logic.
- [ ] Use Iran time zone as the product default and provide Persian-calendar presentation for Persian users.
- [ ] Store all timestamps in UTC; convert local date-time input to UTC and UTC values back to local time for display.
- [ ] Interpret organizer-entered Persian-calendar dates in `Asia/Tehran`, then convert to UTC; convert back for display. Do not use the device timezone or a hard-coded offset as the scheduling authority.
- [ ] Select and test a Persian-calendar input/conversion implementation explicitly; locale formatting alone is not the calendar-conversion design. Normalize Persian/Arabic digits in feature-local pure parsing rules.
- [ ] Use a stacked PDF/answer-sheet layout on narrow screens and a side-by-side layout where space permits; verify keyboard navigation, screen-reader labels, text scaling, mixed-direction text, and camera/file-picker fallbacks.
- [ ] Verify exam-link routing on web refresh and Android app launch, with a usable web fallback.

## 4. Technical Architecture

### 4.1 Flutter client

- [ ] Use stable Flutter with Android and Web targets.
- [ ] Use `flutter_bloc` for state management.
- [ ] Use `dart_mappable`, `build_runner`, and `dart_mappable_builder` for immutable typed models and states.
- [ ] Use Flutter's `flutter_localizations` and `intl` with ARB localization files.
- [ ] Use constructor injection; UI depends on Cubits, Cubits depend on repositories, and repositories access external systems.
- [ ] Keep pure calculations such as score formulas in feature-local `logic/` files. Do not put business logic in widgets, Cubits, or repositories.
- [ ] Use a flat, feature-first structure with no domain layer, circular feature dependencies, or generic `Manager`, `Service`, `Helper`, or `Utils` abstractions.
- [ ] Give each Cubit one immutable `dart_mappable` state class with final typed fields and `initial`, `loading`, `success`, `error` request status. Keep exam/attempt lifecycle in separate typed fields; do not overload request status.
- [ ] Put states in `part of` files with no Flutter imports or framework objects. Keep Cubits free of mutable feature fields, parsing, formatting, validation, and calculations; inject typed dependencies through constructors.
- [ ] Use typed failures and explicit transient-event fields consumed by listeners, never in `build()`. Preserve saved data on recoverable errors; do not silently swallow exceptions.
- [ ] Prefer `StatelessWidget` and small extracted widgets; no `_buildX()` helpers, feature logic in `setState`, or UI access to repositories. Widgets render localized values; pure formatters belong in feature-local logic, with framework localization/theme wiring in `lib/app/`.
- [ ] Keep DTO decoding and external SDK values private to the data boundary; repository inputs/outputs are typed models or typed failures, never `Map` or `dynamic`. Share pure types only when actually reused, without introducing a domain layer.
- [ ] Enforce authoritative scoring, timing, eligibility, and quotas on the backend. Any matching Dart preview rules are advisory and must share test vectors with the server implementation.

### 4.2 Backend

Use a backend from the first functional phase. A client-only implementation cannot safely enforce identity, single main attempts, result-release timing, subscriptions, or rankings.

Recommended initial backend: Supabase, subject to approval before Phase 2 implementation.

Before selection, verify authentication delivery, storage/PDF access, latency on intended users' networks, operating cost, and deployment access using a small technical proof. These have not been validated by this document review.

- [ ] Supabase Auth for organizer and student identity.
- [ ] Postgres with row-level security for application data.
- [ ] Private Storage buckets for PDF booklets and descriptive-answer images.
- [ ] Transactional database operations for attempt creation/submission, quota reservation, and result finalization; separate server read/check/write calls are insufficient under concurrency.
- [ ] Edge Functions for authenticated orchestration and external integrations, with tested server scoring logic and retryable closure processing. Benchmark exports against runtime limits before deciding whether a bounded function is sufficient or a durable export job is needed.
- [ ] Signed file URLs and server-side authorization for protected documents.

No Flutter screen may access Supabase directly; the owning repository encapsulates every request and returns typed models only.

Enable RLS and minimum grants for every exposed table, restrict callable database functions, and keep privileged keys on the backend. Student-readable attempt rows must not contain unreleased result fields; ownership-based row access alone cannot implement the result embargo. [Supabase RLS documentation](https://supabase.com/docs/guides/database/postgres/row-level-security).

Define separate storage policies for booklets, answer images, and exports. Issue short-lived signed URLs only after authorization; booklet access starts with an eligible attempt, and student access never includes another student's files. A signed URL is a bearer link until expiry and cannot prevent copying an already downloaded booklet. [Supabase Storage access control](https://supabase.com/docs/guides/storage/security/access-control), [private bucket access](https://supabase.com/docs/guides/storage/buckets/fundamentals).

Hosted Edge Functions have CPU, memory, and duration limits, so large PDF/Excel rendering must be measured rather than assumed to fit. [Supabase runtime limits](https://supabase.com/docs/guides/functions/limits).

### 4.3 Initial data model

- `profiles`: account identity, display name, and role.
- `subscriptions`: organizer plan, active period, and quota values.
- `exams`: organizer, type, lifecycle, schedule, duration, configuration frozen at opening, booklet reference, practice settings, and optional archive timestamp. Main/practice mode belongs to attempts.
- `exam_answer_keys`: objective answer key and scoring configuration.
- `exam_attempts`: student, exam, mode, server start/deadline/submission timestamps, submission state, and answer revision; no score or rank on student-readable rows.
- `attempt_results`: protected score, percentage, objective counts, scoring version, and finalized main rank; student reads gated by the associated release.
- `attempt_answers`: selected choices for a multiple-choice attempt.
- `descriptive_answer_images`: uploaded answer images for a descriptive attempt.
- `descriptive_scores`: protected organizer-entered score, feedback, marker, and marking time; students cannot read unreleased marks through this table.
- `result_releases`: finalization time and release state.
- `quota_reservations`: organizer/exam, quota kind, quantity, lifecycle, and expiry where applicable; support concurrent requests and abandoned-upload cleanup.
- `payment_events` (Phase 7): unique provider event/payment references, verification state, and applied entitlement change for replay-safe payment processing.

Add foreign keys, valid value/range checks, one answer per attempt/question, one objective key entry per exam/question, one result per attempt, and one release per exam. Enforce answer indices against the exam's question count and four choices. Marking/finalization must serialize so a release cannot race with score edits; retain who marked and finalized and when. Create migrations with the feature that needs them; do not prebuild all later-phase tables in Phase 2.

## 5. Design Foundation: Phase 1 After Plan Approval

### 5.1 Design-token system

- [ ] Define semantic color tokens rather than feature-specific colors: brand, surface, background, text, outline, success, warning, error, and information.
- [ ] Define separate light and dark token values.
- [ ] Define spacing, radius, elevation, icon-size, and motion tokens.
- [ ] Define Persian-first typography tokens for display, title, body, label, and numeric content; select a font with Persian and Latin coverage.
- [ ] Build a Material 3 `ThemeData` light theme and dark theme from those tokens.
- [ ] Add theme-mode and locale selection through a settings Cubit and its feature-owned repository; `lib/app/` applies those settings during bootstrap and theme/localization wiring.
- [ ] Verify contrast, RTL alignment, focus states, and responsive behavior before feature UI begins.

### 5.2 Design-system widgets

- [ ] Create small reusable presentation widgets only after the tokens are stable: app scaffold, buttons, text fields, status badge, empty state, loading state, error state, modal confirmation, and responsive page layout.
- [ ] Keep feature-specific widgets in their owning feature; do not turn the design system into a catch-all widget collection.

## Project Structure

App-level code will live in `lib/app/` for application bootstrap, routing, dependency setup, themes, and localization wiring. Shared pure Dart code will live in `lib/shared/`; it will not depend on features or infrastructure. Every feature owns its Cubit, repository, models, pure rules, views, and widgets.

```text
lib/features/exam_creation/
├── exam_creation.dart
├── cubit/
│   ├── exam_creation_cubit.dart
│   └── exam_creation_state.dart
├── data/
│   └── exam_creation_repository.dart
├── logic/
│   └── exam_schedule_rule.dart
├── models/
│   └── exam_draft.dart
├── view/
│   └── exam_creation_page.dart
└── widgets/
    └── exam_schedule_fields.dart
```

Planned features follow the same structure:

- `lib/features/authentication/` — account registration, sign-in, and session restoration.
- `lib/features/dashboard/` — organizer exam list, usage, and actions.
- `lib/features/exam_creation/` — create, edit, validate, upload, and publish exams.
- `lib/features/exam_participation/` — student exam access, PDF viewing, timer, and submission.
- `lib/features/descriptive_participation/` — image upload for descriptive answers.
- `lib/features/descriptive_marking/` — organizer image review and total-score entry.
- `lib/features/results/` — release, ranking, report cards, and exports.
- `lib/features/subscription/` — organizer plan and quota presentation.
- `lib/features/settings/` — language, theme mode, and profile preferences.

App-wide design widgets belong in `lib/app/`, never `lib/shared/`. App routing composes feature entry points with typed identifiers and constructor dependencies; the results feature obtains persisted marks through its repository rather than depending on the marking feature. If descriptive participation remains separate, reuse genuinely shared pure attempt types in `lib/shared/` and enforce the same server attempt protocol for both exam types. Do not create cross-feature Cubit or repository dependencies. Backend migrations and policy tests live outside `lib/` under `supabase/` if that backend is selected.

## 7. Delivery Phases

### Phase 0 — Product plan

- [x] Capture requirements from both voice transcripts.
- [x] Create Flutter Android and Web project.
- [x] Save this plan in project documentation.
- [ ] Review and amend this plan with the product owner.
- [x] Perform repository and plan pre-validation; record proposed defaults and implementation gates.

### Phase 1 — Client foundation and UI tokens

- [x] Add required Flutter, state-management, mapping, and localization dependencies.
- [x] Configure code generation and static analysis.
- [x] Create application bootstrap, routing shell, localization setup, and RTL support.
- [x] Replace the generated counter screen/test; implement immutable settings state and typed persistence. Verify mapper generation for `part of` states and localization generation together before scaling the pattern.
- [x] Create light and dark semantic tokens, typography, and themes.
- [x] Add an initial responsive shell and theme/language settings UI.
- [ ] Validate Android smoke check: blocked by malformed local Android NDK `28.2.13676358`; web smoke, `flutter analyze`, and widget tests pass.

**Exit check:** the shell restores language/theme preferences, renders correctly in both directions, and passes analysis and platform smoke checks. No exam backend is required for this phase.

### Phase 2 — Backend foundation and authentication

- [ ] Approve Supabase or select another backend.
- [ ] Validate backend feasibility; create initial identity/entitlement schema, storage policy conventions, reproducible migrations, and authorization tests. Add later feature tables in their phases.
- [ ] Define organizer/student registration and sign-in method.
- [ ] Implement typed repositories and session restoration.
- [ ] Prove private PDF viewing and image upload on Android and supported web browsers before committing to package/runtime choices; verify font and package licenses.

**Exit check:** registration, sign-in, sign-out, session restoration, link continuation, and denied cross-account access work against the selected backend.

### Phase 3 — Organizer exam management

- [ ] Build exam list, draft, schedule, PDF upload, answer-key entry, edit, cancel, and publish flows.
- [ ] Enforce organizer subscription and quota checks.
- [ ] Implement subscription entitlement/quota foundations now, using explicitly seeded development entitlements until payments are integrated. Add exam/key schema and transactional publication checks.

**Exit check:** valid drafts publish; incomplete keys, unauthorized edits, quota races, and forbidden lifecycle transitions are rejected server-side.

### Phase 4 — Multiple-choice participation

- [ ] Build authenticated exam-link access, main/practice attempt control, PDF reader, answer sheet, timer, and final submission.
- [ ] Protect server-side timing and attempt eligibility.
- [ ] Add attempt/answer schema, concurrent-start protection, acknowledged autosave, recovery, idempotent submission, and timeout processing. Keep student correctness and result access closed by default from this phase.
- [ ] Implement practice eligibility here, with finalization-gated access tested end to end in Phase 5.

**Exit check:** two devices cannot create two main attempts; refresh/retry preserves one deadline; late writes fail; timeout retains the last accepted answers.

### Phase 5 — Results and reporting

- [ ] Implement objective scoring, negative-marking formula, release timing, rankings, student reports, and organizer exports.
- [ ] Add protected result/release schema and repeatable scoring/finalization processing; implement and validate post-release practice feedback under the agreed policy.

**Exit check:** direct API requests cannot reveal withheld results; scoring fixtures, ties, failed-job retries, and export/report consistency pass.

### Phase 6 — Descriptive exams

- [ ] Implement answer-image upload, organizer review, manual marking, and released descriptive report cards.
- [ ] Add descriptive image/mark schema using the same timing and ownership protocol; confirm both camera capture and file upload on target platforms.

**Exit check:** failed/late uploads are not accepted; zero is distinguishable from unmarked; outstanding marks block release; only the exam organizer can mark.

### Phase 7 — Subscription, hardening, and release

- [ ] Implement plan presentation, quota usage, and payment-provider integration after the commercial provider is selected.
- [ ] Verify payments on the server and apply each provider payment/event once. A client redirect cannot grant entitlement; test failure, duplicate callback, renewal, expiry, and downgrade behavior.
- [ ] Complete accessibility, security, responsive Web, and failure-state testing.
- [ ] Prepare Android release and web deployment.
- [ ] Agree retention/deletion rules and capacity targets; verify backup restoration, failed-job visibility, deployment configuration, Android signing/application ID, web deep-link fallback, and production authentication redirects.

**Exit check:** the complete organizer/student journeys pass on Android and the agreed web browsers; payment/quota behavior and recovery are tested; production configuration contains no privileged client secrets.

## 8. Test and Quality Plan

- [ ] Unit-test pure scoring, schedule, attempt-eligibility, and quota rules.
- [ ] Test Cubit loading, success, validation, and error transitions.
- [ ] Widget-test Persian RTL and English LTR layouts, theme modes, form states, and timer-related UI states.
- [ ] Integration-test authentication, one main attempt, practice attempts, result embargo, result release, descriptive image submission, and organizer authorization.
- [ ] Run `dart format`, code generation, and `flutter analyze` with no ignored issues after every implementation phase.
- [ ] Test server authorization directly for anonymous users, another student, another organizer, and the owner; include tables, functions, private storage, and exports rather than relying on UI tests.
- [ ] Test simultaneous starts, quota reservations, save/submit races, stale revisions, duplicate submission/payment/finalization requests, and marking during finalization.
- [ ] Test exact opening/closing boundaries, shortened late starts, backgrounded apps, changed device clocks, expired sessions, offline recovery, no-response submission retries, and delayed closure jobs.
- [ ] Test zero participants, blank/timed-out attempts, all-wrong answers, negative scores, ties before display rounding, and missing descriptive marks versus zero.
- [ ] Test Persian-calendar round trips, Persian/Arabic digits, locale changes during an attempt, malformed/oversized files, cancelled uploads, and Persian PDF/Excel output.
- [ ] Before release, measure agreed peak concurrent attempts, autosave throughput, largest booklet/report, storage usage, and acceptable response times. Record numeric limits before load testing; passing the scaffold analyzer is insufficient.

## 9. Decisions and Implementation Gates

Resolve each decision before the listed phase, updating this same plan. Unresolved later decisions do not block independent foundation work.

| Decision | Recommendation or required input | Needed before |
| --- | --- | --- |
| Backend | Supabase candidate; validate network access, auth delivery, storage, cost, and operations. | Phase 2 |
| Account model | Registration fields, phone OTP/email, recovery, and whether one account can hold both roles; one organizer account per institution proposed. | Phase 2 schema |
| Schedule and lifecycle | Confirm pre-opening publication/edit/cancel cut-offs, shortened late starts, strict deadline, and immutable finalization. | Phase 3 |
| Scoring | Exact negative marking, percentage formula, negative-score floor, precision, and rounding; competition ties proposed. | Phase 3 key/settings schema; verified in Phase 5 |
| Practice | Default off; post-finalization only proposed. Choose maximum count, availability end, duration, feedback timing, and whether descriptive practice requires organizer marking. | Phase 3 settings; implemented in Phases 4–6 |
| Entitlement/quota rules | Numeric limits and counting/reservation rules for active exams, main/practice participants, period volume, and storage; expiry/cancellation behavior. | Phase 3 |
| File limits | PDF/image types, sizes, page/image counts, storage reservations, and target devices/browsers. | Phase 2 technical proof; finalized before Phases 3/6 |
| Descriptive marking | Total score 0–20 proposed; choose decimal precision and missing-image/blank-attempt marking policy. | Phase 6 |
| Commercial integration | Monthly/annual plan values, provider, verified payment flow, renewal, refunds, and invoice requirements. | Phase 7 |
| Operations | Numeric capacity targets, retention/deletion policy, backup recovery targets, and supported browser matrix. | Before Phase 7 hardening |

Exam duplication, multi-staff institutions, post-release regrading, custom descriptive ranges, and additional link-sharing controls remain outside the proposed MVP unless explicitly added to scope.

## 10. Review References

Technical documentation checked during this review; implementation must verify compatibility with the toolchain and packages selected in Phase 1.

- [Flutter internationalization](https://docs.flutter.dev/ui/internationalization) — framework localization and generated ARB resources.
- [Supabase row-level security](https://supabase.com/docs/guides/database/postgres/row-level-security) — table grants, ownership policies, and policy tests.
- [Supabase Storage access control](https://supabase.com/docs/guides/storage/security/access-control) — separate object access policies.
- [Supabase private buckets](https://supabase.com/docs/guides/storage/buckets/fundamentals) — authenticated downloads and time-limited signed URLs.
- [Supabase Edge Function limits](https://supabase.com/docs/guides/functions/limits) — runtime constraints relevant to export feasibility.
