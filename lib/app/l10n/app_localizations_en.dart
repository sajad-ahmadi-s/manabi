// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get startupLoading => 'Loading…';

  @override
  String get appTitle => 'Manabi';

  @override
  String get welcomeTitle => 'Build better exams';

  @override
  String get welcomeDescription =>
      'Create, deliver, and review exams from one secure place.';

  @override
  String get theme => 'Theme';

  @override
  String get colorScheme => 'Color scheme';

  @override
  String get paperScheme => 'Paper';

  @override
  String get sandScheme => 'Sand';

  @override
  String get mistScheme => 'Mist';

  @override
  String get sageScheme => 'Sage';

  @override
  String get lavenderScheme => 'Lavender';

  @override
  String get roseScheme => 'Rose';

  @override
  String get porcelainScheme => 'Porcelain';

  @override
  String get midnightScheme => 'Midnight';

  @override
  String get charcoalScheme => 'Charcoal';

  @override
  String get obsidianScheme => 'Obsidian';

  @override
  String get language => 'Language';

  @override
  String get lightTheme => 'Light';

  @override
  String get darkTheme => 'Dark';

  @override
  String get systemTheme => 'System';

  @override
  String get persian => 'Persian';

  @override
  String get english => 'English';

  @override
  String get settingsReadError => 'Could not load your preferences.';

  @override
  String get appearancePreview => 'Exam preview';

  @override
  String get localPlan => 'Plan on this device';

  @override
  String get quotaUsage => 'Usage and limits';

  @override
  String get usedOfLimit => 'Used / limit';

  @override
  String get periodStart => 'Starts (UTC)';

  @override
  String get periodEnd => 'Ends (UTC)';

  @override
  String get settingsSaved => 'Your preferences are saved.';

  @override
  String get settingsError =>
      'We could not save your preference. Please try again.';

  @override
  String get appearance => 'Appearance';

  @override
  String get account => 'Account';

  @override
  String get accountTitle => 'Welcome to Manabi';

  @override
  String get optionalName => 'Display name (optional)';

  @override
  String get passwordGuidance =>
      'Use at least 12 characters with letters and numbers, without spaces.';

  @override
  String get sessionExpired => 'Your session expired. Sign in again.';

  @override
  String get wrongCurrentPassword => 'The current password is incorrect.';

  @override
  String get invalidName => 'Enter a name of 1 to 120 characters.';

  @override
  String get invalidEmail => 'Enter a valid email address.';

  @override
  String get resetInvalid =>
      'Check your reset token and new password, then try again.';

  @override
  String get revokeWarning =>
      'You will need to sign in again on this device and every other device.';

  @override
  String get resetInstructions =>
      'Enter your account email to request a reset link.';

  @override
  String get demoWritten => 'Written';

  @override
  String get accountDescription => 'Create exams or join your class.';

  @override
  String get signIn => 'Sign in';

  @override
  String get createAccount => 'Create account';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get accountDemoDescription =>
      'Use the provided demo accounts while local mode is active.';

  @override
  String get accountDemoMessage =>
      'Account access is not active in this demo yet.';

  @override
  String get invalidCredentials => 'The email or password is incorrect.';

  @override
  String get accountAlreadyExists =>
      'An account with this email already exists.';

  @override
  String get invalidAccountDetails =>
      'Use a valid email and a password with at least 12 characters, including letters and numbers.';

  @override
  String get networkUnavailable =>
      'We could not reach the server. Please try again.';

  @override
  String get accountRole => 'Account type';

  @override
  String get organizer => 'Organizer';

  @override
  String get student => 'Student';

  @override
  String get signedIn => 'You are signed in';

  @override
  String get signOut => 'Sign out';

  @override
  String get descriptiveMarking => 'Descriptive marking';

  @override
  String get descriptiveMarkingTitle => 'Mark descriptive answers';

  @override
  String get descriptiveMarkingDescription =>
      'Review student answers and record their scores.';

  @override
  String get participant => 'Participant';

  @override
  String get demoParticipantOne => 'Sara Ahmadi';

  @override
  String get demoParticipantTwo => 'Ali Rezaei';

  @override
  String get scoreOutOfTwenty => 'Score out of 20';

  @override
  String get feedback => 'Feedback (optional)';

  @override
  String get answerImagePreview => 'Submitted answer preview';

  @override
  String get saveMark => 'Save mark';

  @override
  String get markSavedDemo => 'The mark was saved in this demo version.';

  @override
  String get markSaved => 'The mark was saved.';

  @override
  String get uploading => 'Uploading...';

  @override
  String get invalidPdf => 'Choose a valid PDF file.';

  @override
  String get fileTooLarge => 'The file must be 25 MB or smaller.';

  @override
  String get attemptDeadlinePassed => 'The exam deadline has passed.';

  @override
  String get answerKeySaved => 'The answer key was saved locally.';

  @override
  String get resultPending => 'Result is pending release';

  @override
  String get resultPendingDescription =>
      'The result becomes visible to the student after organizer finalization.';

  @override
  String get organizerResultsNotReady =>
      'Results will be available after the exam closes and all attempts are completed.';

  @override
  String get finalizeResults => 'Finalize and release';

  @override
  String get invalidImage => 'Choose a valid image file.';

  @override
  String get imageTooLarge => 'The image must be 10 MB or smaller.';

  @override
  String get invalidScore => 'The score must be between 0 and 20.';

  @override
  String get subscription => 'Subscription and quotas';

  @override
  String get subscriptionTitle => 'Organizer subscription';

  @override
  String get subscriptionDescription =>
      'Manage exam, participant, and storage usage.';

  @override
  String get activeExamsQuota => 'Active exams';

  @override
  String get participantsQuota => 'Participants';

  @override
  String get storageQuota => 'Storage';

  @override
  String get plan => 'Subscription plan';

  @override
  String get freePlan => 'Free';

  @override
  String get monthlyPlan => 'Monthly';

  @override
  String get annualPlan => 'Annual';

  @override
  String get savePlan => 'Save plan';

  @override
  String get examQuotaExceeded =>
      'Cannot publish. Check your subscription, active exam limit and publication limit.';

  @override
  String get invalidExamDraft =>
      'The exam information is incomplete or invalid.';

  @override
  String get storageQuotaExceeded =>
      'Cannot upload the booklet. Check your subscription and available storage.';

  @override
  String get accessDeniedTitle => 'Access is not available';

  @override
  String get accessDeniedDescription =>
      'This account does not have permission to manage exams.';

  @override
  String get cancel => 'Cancel';

  @override
  String get archiveExam => 'Archive exam';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get settings => 'Settings';

  @override
  String get dashboardGreeting => 'Time to create a new exam';

  @override
  String get dashboardDescription =>
      'Manage all your exams and their status from here.';

  @override
  String get recentExams => 'Recent exams';

  @override
  String get createExam => 'New exam';

  @override
  String get totalExams => 'All exams';

  @override
  String get totalParticipants => 'Participants';

  @override
  String get storageUsed => 'Storage used';

  @override
  String get questions => 'questions';

  @override
  String get participants => 'participants';

  @override
  String get examDraft => 'Draft';

  @override
  String get examScheduled => 'Scheduled';

  @override
  String get examActive => 'Active';

  @override
  String get examClosed => 'Closed';

  @override
  String examStartsIn(Object time) {
    return 'Starts in $time';
  }

  @override
  String examRemaining(Object time) {
    return '$time remaining';
  }

  @override
  String examTimeWindow(Object end, Object start) {
    return '$start – $end';
  }

  @override
  String get examEnded => 'Exam ended';

  @override
  String examTimeDays(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String examTimeHours(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String examTimeMinutes(num count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get dashboardError => 'The dashboard could not be loaded.';

  @override
  String get retry => 'Try again';

  @override
  String get examBasics => 'Exam basics';

  @override
  String get examBasicsDescription =>
      'Enter the main exam details. More settings can be added later.';

  @override
  String get examTitle => 'Exam title';

  @override
  String get examTitleHint => 'For example, Grade 10 final mathematics';

  @override
  String get examType => 'Exam type';

  @override
  String get multipleChoice => 'Multiple choice';

  @override
  String get descriptive => 'Descriptive';

  @override
  String get questionCount => 'Question count';

  @override
  String get duration => 'Duration';

  @override
  String get examConfiguration => 'Exam settings';

  @override
  String get examConfigurationDescription =>
      'Set the number of questions and the time limit.';

  @override
  String get scoringOptions => 'Scoring and practice';

  @override
  String get negativeMarking => 'Negative marking';

  @override
  String get noNegativeMarking => 'None';

  @override
  String get negativeQuarter => '1/4 point';

  @override
  String get negativeThird => '1/3 point';

  @override
  String get negativeHalf => '1/2 point';

  @override
  String get practiceMode => 'Practice mode';

  @override
  String get practiceModeDescription =>
      'Allow students to retry the exam for practice.';

  @override
  String get practiceAttemptLimit => 'Practice attempts';

  @override
  String get startMainAttempt => 'Start exam';

  @override
  String get startPracticeAttempt => 'Practice exam';

  @override
  String get practiceChoiceDescription =>
      'Choose how you want to enter this exam. Practice attempts do not affect the main result.';

  @override
  String get exportResults => 'Export results';

  @override
  String get exportReady => 'The results file is ready to open.';

  @override
  String get exportFailed => 'We could not create the results file.';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get passwordChanged => 'Password changed. Please sign in again.';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get displayName => 'Display name';

  @override
  String get profileUpdated => 'Profile updated.';

  @override
  String get signOutAllSessions => 'Sign out all sessions';

  @override
  String get minutes => 'minutes';

  @override
  String get schedule => 'Exam schedule';

  @override
  String get scheduleDescription =>
      'You can set the exam date and time in the next step.';

  @override
  String get saveDraft => 'Save draft';

  @override
  String get draftSavedLocally => 'The exam draft was saved.';

  @override
  String get scheduleTitle => 'Set the exam schedule';

  @override
  String get scheduleFullDescription =>
      'Students will only be able to access the exam during this time window.';

  @override
  String get examDate => 'Exam date';

  @override
  String get examTime => 'Start time';

  @override
  String get chooseDate => 'Choose a date';

  @override
  String get chooseTime => 'Choose a time';

  @override
  String get confirmSchedule => 'Confirm schedule';

  @override
  String get splashTagline => 'Build better exams, more simply';

  @override
  String get contentSetup => 'Exam content';

  @override
  String get contentSetupDescription =>
      'Prepare the question booklet and correct answers for the exam.';

  @override
  String get uploadBooklet => 'Upload question booklet';

  @override
  String get bookletAttached => 'Question booklet is ready';

  @override
  String get bookletDescription => 'Choose a PDF to display to students.';

  @override
  String get demoBookletName => 'Exam booklet (demo).pdf';

  @override
  String get answerKey => 'Answer key';

  @override
  String get answerKeyDescription =>
      'Choose the correct option for each question.';

  @override
  String get optionA => 'A';

  @override
  String get optionB => 'B';

  @override
  String get optionC => 'C';

  @override
  String get optionD => 'D';

  @override
  String get saveContent => 'Save content';

  @override
  String get reviewAndPublish => 'Review and publish';

  @override
  String get reviewAndPublishDescription =>
      'Review all details and prepare the exam for publication.';

  @override
  String get reviewTitle => 'Your exam is ready to review';

  @override
  String get reviewDescription =>
      'Review the exam information once before publishing.';

  @override
  String get readyToPublish => 'Ready to publish';

  @override
  String get examDetailsReady => 'Exam details are complete';

  @override
  String get scheduleReady => 'Schedule is configured';

  @override
  String get bookletReady => 'Question booklet is added';

  @override
  String get answerKeyReady => 'Answer key is ready';

  @override
  String get demoExamName => 'Grade 10 final mathematics';

  @override
  String get publishExam => 'Publish exam';

  @override
  String get publishDemoMessage =>
      'Publishing will be connected to the backend later.';

  @override
  String get publishSuccess => 'The exam is now available to students.';

  @override
  String get startExam => 'Start exam';

  @override
  String get finishPreview => 'Finish preview';

  @override
  String get previewNotice => 'Preview only. Your answers will be discarded.';

  @override
  String get writtenPreviewInstructions =>
      'Read the question booklet and prepare a clear image for each written answer. Uploads are disabled in preview.';

  @override
  String get practiceFinished =>
      'Practice complete. Your main result is unchanged.';

  @override
  String get bookletMissing => 'No booklet is available for this exam.';

  @override
  String get bookletDenied => 'You do not have access to this booklet.';

  @override
  String get bookletUnavailable => 'The booklet could not be downloaded.';

  @override
  String get bookletInvalid => 'This PDF could not be opened.';

  @override
  String get minimizeBooklet => 'Minimize booklet';

  @override
  String get expandBooklet => 'Expand booklet';

  @override
  String get closeBooklet => 'Close booklet';

  @override
  String get previewExam => 'Preview exam';

  @override
  String get demoTimer => '45:00';

  @override
  String get submitAttempt => 'Submit answers';

  @override
  String get submitAttemptDescription =>
      'You will not be able to change answers after final submission. Continue?';

  @override
  String get confirm => 'Confirm';

  @override
  String get questionBooklet => 'Question booklet';

  @override
  String get bookletPreviewDescription => 'Preview of the exam PDF';

  @override
  String get openBooklet => 'Open booklet';

  @override
  String get question => 'Question';

  @override
  String get demoQuestion =>
      'Which option is the correct answer to this question?';

  @override
  String get demoOptionA => 'Option A';

  @override
  String get demoOptionB => 'Option B';

  @override
  String get demoOptionC => 'Option C';

  @override
  String get demoOptionD => 'Option D';

  @override
  String get questionNavigation => 'Question navigation';

  @override
  String get results => 'Results';

  @override
  String get resultsTitle => 'Exam result report';

  @override
  String get resultsReleased => 'Final result has been released';

  @override
  String get finalScore => 'Final score';

  @override
  String get scorePercentage => 'Percentage: 87.5%';

  @override
  String get answerBreakdown => 'Answer breakdown';

  @override
  String get correctAnswers => 'Correct answers';

  @override
  String get wrongAnswers => 'Wrong answers';

  @override
  String get unanswered => 'Unanswered';

  @override
  String get rank => 'Exam rank';

  @override
  String get rankDescription => 'Your rank among all participants';

  @override
  String get backToDashboard => 'Back to dashboard';

  @override
  String get previewResults => 'Preview result';

  @override
  String get descriptiveExam => 'Descriptive exam';

  @override
  String get descriptiveTitle => 'Submit your descriptive answers';

  @override
  String get descriptiveDescription => 'Upload a clear image for each answer.';

  @override
  String get answerPages => 'Answer pages';

  @override
  String get answerPagesDescription =>
      'You can add multiple images in any order.';

  @override
  String get addAnswerPage => 'Add answer page';

  @override
  String get noAnswerPages => 'No images added yet';

  @override
  String get answerPage => 'Answer page';

  @override
  String get demoImageName => 'Answer image (demo).jpg';

  @override
  String get removeAnswerPage => 'Remove answer page';

  @override
  String get submitDescriptiveAnswers => 'Submit answers';

  @override
  String get descriptiveSubmittedDemo =>
      'Answers will be uploaded when the backend is connected.';

  @override
  String get descriptiveSubmitted => 'Your descriptive answers were submitted.';

  @override
  String get previewDescriptive => 'Preview descriptive exam';

  @override
  String get studentDashboardGreeting => 'Ready to take an exam?';

  @override
  String studentDashboardGreetingNamed(Object name) {
    return 'Hello, $name';
  }

  @override
  String get studentDashboardDescription =>
      'Enter the exam code shared by your organizer to start or resume your attempt.';

  @override
  String get studentAttempts => 'My attempts';

  @override
  String get studentAttemptInProgress => 'In progress';

  @override
  String get studentAttemptSubmitted => 'Submitted';

  @override
  String get studentAttemptTimedOut => 'Time expired';

  @override
  String get studentResumeExam => 'Resume exam';

  @override
  String get studentNoAttempts =>
      'Your completed and active exams will appear here.';

  @override
  String get enterExamCode => 'Enter exam code';

  @override
  String get examCode => 'Exam code';

  @override
  String get examCodeDescription =>
      'Enter the code shared by your organizer. You can safely leave and resume while the exam is open.';

  @override
  String get examCodeRequired => 'Enter an exam code.';

  @override
  String get examCodeUnavailable =>
      'This exam is unavailable or is not currently open.';

  @override
  String get examAccessCode => 'Student access code';

  @override
  String get examCodeCopied => 'Exam code copied.';

  @override
  String get copy => 'Copy';

  @override
  String get attemptRejected => 'The answer was rejected. Try again.';

  @override
  String get attemptResultRetry =>
      'Your attempt was submitted. Retry saving the result on this device.';

  @override
  String get attemptRestoreRetry =>
      'Could not verify your latest answers. Retry before continuing.';

  @override
  String get attemptRestored =>
      'The latest attempt has been restored. Check your answers before continuing.';

  @override
  String get attemptChanged =>
      'Your answers changed in another session. The latest attempt has been restored.';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get sendResetLink => 'Send reset link';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get resetToken => 'Reset link or token';

  @override
  String get passwordResetEmailSent =>
      'Paste the link or token from your email.';

  @override
  String get passwordResetCompleted => 'Password reset completed.';

  @override
  String get exportCsv => 'CSV';

  @override
  String get exportExcel => 'Excel';

  @override
  String get exportPdf => 'PDF';

  @override
  String get offlineSplashTitle => 'No internet connection';

  @override
  String get offlineSplashDescription => 'Check your connection to continue.';

  @override
  String get offlineBanner => 'You are offline.';

  @override
  String get offlineRetry => 'Retry';

  @override
  String get managedSubscription =>
      'An administrator manages your subscription.';

  @override
  String get noSubscription =>
      'No subscription is assigned. Contact your administrator.';

  @override
  String get subscriptionUnavailable => 'Subscription details are unavailable.';

  @override
  String get planSaveFailed => 'Could not save the selected plan.';

  @override
  String get entitlementActive => 'Active';

  @override
  String get entitlementExpired => 'Expired';

  @override
  String get entitlementUpcoming => 'Not started yet';

  @override
  String get entitlementCancelled => 'Cancelled';

  @override
  String get publicationQuota => 'Publications this period';

  @override
  String get mainParticipantQuota => 'Main participants this period';

  @override
  String get byteQuota => 'Storage (bytes)';

  @override
  String get limitReached => 'Limit reached';

  @override
  String get participantQuotaReached =>
      'This exam cannot accept another attempt under the current limits.';

  @override
  String get scheduledActiveQuota => 'Scheduled and active exams';

  @override
  String get noWrittenSubmissions => 'No completed written submissions yet.';

  @override
  String get writtenFailure =>
      'Could not verify the latest submission. Reload before making changes.';

  @override
  String get markFailure => 'Could not load or save marks. Please try again.';

  @override
  String get feedbackLimit => 'Use at most 4,000 characters.';

  @override
  String get pageLimit =>
      'An attempt allows up to 20 images and 100 MB in total.';

  @override
  String get markRange =>
      'Enter a score from 0 to 20 with up to two decimal places.';

  @override
  String get imageUnavailable => 'This answer image could not be opened.';

  @override
  String get demoEnter => 'Try offline demo';

  @override
  String get demoTeacher => 'Organizer • Rowan';

  @override
  String get demoStudent => 'Student • Mina';

  @override
  String get demoInfo =>
      'Manabi offline demo • Accounts, scheduling and subscriptions are simulated. Changes stay on this device.';

  @override
  String get demoCodes => 'Multiple choice · QUIZ3     Written · TILES6';

  @override
  String get demoReset => 'Reset demo';

  @override
  String get demoConfirm =>
      'Replace all demo work with the original examples? Your account and settings will stay unchanged.';

  @override
  String get demoExit => 'Exit demo';

  @override
  String get demoError => 'Could not access demo storage. Try again.';

  @override
  String get demoDrawing => 'Add sample drawing';

  @override
  String get demoEdit => 'Edit draft';

  @override
  String get demoSwitchStudent => 'Switch to student';

  @override
  String get demoSwitchTeacher => 'Switch to organizer';

  @override
  String get invalidTitle => 'Enter a title of 1–200 characters.';

  @override
  String get invalidCount => 'Enter 1–1,000 questions.';

  @override
  String get positiveNumber => 'Enter a positive whole number.';

  @override
  String get attachedUnknown => 'PDF attached · filename unavailable';

  @override
  String get replacePdf => 'Replace PDF';

  @override
  String get keyUnavailable =>
      'Could not load the answer key. Retry before editing.';

  @override
  String get keyIncomplete => 'Some questions have no answer yet.';

  @override
  String get practiceOff => 'Practice is off';

  @override
  String get jalaliLocal => 'Jalali calendar · local time on this device';

  @override
  String get futureSchedule => 'Choose a future start time.';

  @override
  String get noOrganizerExams =>
      'No exams yet. Select New exam to create your first draft.';

  @override
  String get examUnavailable =>
      'Check your permissions, exam status and required content, then try again.';

  @override
  String get cancelExam => 'Cancel exam';

  @override
  String get lifecycleWarning => 'This action cannot be undone here. Continue?';

  @override
  String get removeWrittenKey =>
      'Switching to written clears the answer key before saving the new type. Continue?';

  @override
  String get trimKey =>
      'Saving this question count removes answers beyond the last question. Continue?';

  @override
  String get mainExamMode => 'Main exam';

  @override
  String get attemptChoice => 'Choose an attempt';

  @override
  String get attemptResumeHint =>
      'An existing attempt resumes with its original deadline. Cancel to return without starting.';

  @override
  String get savingChoice => 'Saving answer…';

  @override
  String get savedChoices => 'Saved';

  @override
  String get unconfirmedChoice => 'Choice not saved. Check question';

  @override
  String get answeredCount => 'Answered';

  @override
  String get questionPrompt =>
      'Read the question in the booklet, then choose one option.';

  @override
  String get pageOrder =>
      'Pages are submitted in the order shown. Up to 20 images, 10 MB each and 100 MB total.';

  @override
  String get practiceLimitReached =>
      'No more practice attempts are available for this exam.';

  @override
  String get practiceLimitLabel => 'Practice limit';

  @override
  String get resumeHeading => 'Continue your exam';

  @override
  String get timeRemainingLabel => 'Time remaining';

  @override
  String get examDeadlineLabel => 'Deadline';

  @override
  String get viewAttempt => 'View attempt';

  @override
  String get discardMarks => 'Discard unsaved marks?';

  @override
  String get discardMarkDetail =>
      'Leaving will discard unsaved scores and feedback for all participants.';

  @override
  String get discardEdits => 'Discard changes';

  @override
  String get markDraft => 'Unsaved changes';

  @override
  String get markedLabel => 'Marked';

  @override
  String get awaitingMark => 'Unmarked';

  @override
  String get noResultsYet => 'No completed attempts to report yet.';

  @override
  String get unmarkedResults =>
      'Mark all written submissions before releasing results.';

  @override
  String get readyToRelease => 'Ready for release';

  @override
  String get releaseWarning =>
      'Each student will see their own score and rank. You cannot change marks or undo the release afterward.';

  @override
  String get releasingResults => 'Releasing results…';

  @override
  String get releaseRejected =>
      'Release could not be confirmed. Refresh to check the current results.';

  @override
  String get refreshResults => 'Refresh results';

  @override
  String get privateResultUnavailable =>
      'This result is unavailable for your account.';

  @override
  String get resultPercentage => 'Percentage';

  @override
  String get exportUnavailable =>
      'File export is available for connected exams only.';

  @override
  String get exportFormatPrompt => 'Choose a file format';

  @override
  String get exportStarted => 'Download requested';

  @override
  String get exportInProgress => 'Preparing file…';

  @override
  String get exportUnsupported => 'This file format is unavailable.';

  @override
  String questionTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count questions',
      one: '1 question',
    );
    return '$_temp0';
  }

  @override
  String minuteTotal(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }
}
