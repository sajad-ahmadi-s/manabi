import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_fa.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('fa'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Azmoon Saz'**
  String get appTitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Build better exams'**
  String get welcomeTitle;

  /// No description provided for @welcomeDescription.
  ///
  /// In en, this message translates to:
  /// **'Create, deliver, and review exams from one secure place.'**
  String get welcomeDescription;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @colorScheme.
  ///
  /// In en, this message translates to:
  /// **'Color scheme'**
  String get colorScheme;

  /// No description provided for @paperScheme.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get paperScheme;

  /// No description provided for @sandScheme.
  ///
  /// In en, this message translates to:
  /// **'Sand'**
  String get sandScheme;

  /// No description provided for @mistScheme.
  ///
  /// In en, this message translates to:
  /// **'Mist'**
  String get mistScheme;

  /// No description provided for @sageScheme.
  ///
  /// In en, this message translates to:
  /// **'Sage'**
  String get sageScheme;

  /// No description provided for @lavenderScheme.
  ///
  /// In en, this message translates to:
  /// **'Lavender'**
  String get lavenderScheme;

  /// No description provided for @roseScheme.
  ///
  /// In en, this message translates to:
  /// **'Rose'**
  String get roseScheme;

  /// No description provided for @porcelainScheme.
  ///
  /// In en, this message translates to:
  /// **'Porcelain'**
  String get porcelainScheme;

  /// No description provided for @midnightScheme.
  ///
  /// In en, this message translates to:
  /// **'Midnight'**
  String get midnightScheme;

  /// No description provided for @charcoalScheme.
  ///
  /// In en, this message translates to:
  /// **'Charcoal'**
  String get charcoalScheme;

  /// No description provided for @obsidianScheme.
  ///
  /// In en, this message translates to:
  /// **'Obsidian'**
  String get obsidianScheme;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @lightTheme.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get lightTheme;

  /// No description provided for @darkTheme.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get darkTheme;

  /// No description provided for @systemTheme.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get systemTheme;

  /// No description provided for @persian.
  ///
  /// In en, this message translates to:
  /// **'Persian'**
  String get persian;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @settingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Your preferences are saved.'**
  String get settingsSaved;

  /// No description provided for @settingsError.
  ///
  /// In en, this message translates to:
  /// **'We could not save your preference. Please try again.'**
  String get settingsError;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @accountTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Azmoon Saz'**
  String get accountTitle;

  /// No description provided for @accountDescription.
  ///
  /// In en, this message translates to:
  /// **'Sign in to create and manage your exams.'**
  String get accountDescription;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get createAccount;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @showPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get hidePassword;

  /// No description provided for @accountDemoDescription.
  ///
  /// In en, this message translates to:
  /// **'Use the provided demo accounts while local mode is active.'**
  String get accountDemoDescription;

  /// No description provided for @accountDemoMessage.
  ///
  /// In en, this message translates to:
  /// **'Account access is not active in this demo yet.'**
  String get accountDemoMessage;

  /// No description provided for @invalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'The email or password is incorrect.'**
  String get invalidCredentials;

  /// No description provided for @accountAlreadyExists.
  ///
  /// In en, this message translates to:
  /// **'An account with this email already exists.'**
  String get accountAlreadyExists;

  /// No description provided for @invalidAccountDetails.
  ///
  /// In en, this message translates to:
  /// **'Use a valid email and a password with at least 12 characters, including letters and numbers.'**
  String get invalidAccountDetails;

  /// No description provided for @networkUnavailable.
  ///
  /// In en, this message translates to:
  /// **'We could not reach the server. Please try again.'**
  String get networkUnavailable;

  /// No description provided for @accountRole.
  ///
  /// In en, this message translates to:
  /// **'Account type'**
  String get accountRole;

  /// No description provided for @organizer.
  ///
  /// In en, this message translates to:
  /// **'Organizer'**
  String get organizer;

  /// No description provided for @student.
  ///
  /// In en, this message translates to:
  /// **'Student'**
  String get student;

  /// No description provided for @signedIn.
  ///
  /// In en, this message translates to:
  /// **'You are signed in'**
  String get signedIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get signOut;

  /// No description provided for @descriptiveMarking.
  ///
  /// In en, this message translates to:
  /// **'Descriptive marking'**
  String get descriptiveMarking;

  /// No description provided for @descriptiveMarkingTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark descriptive answers'**
  String get descriptiveMarkingTitle;

  /// No description provided for @descriptiveMarkingDescription.
  ///
  /// In en, this message translates to:
  /// **'Review student answers and record their scores.'**
  String get descriptiveMarkingDescription;

  /// No description provided for @participant.
  ///
  /// In en, this message translates to:
  /// **'Participant'**
  String get participant;

  /// No description provided for @demoParticipantOne.
  ///
  /// In en, this message translates to:
  /// **'Sara Ahmadi'**
  String get demoParticipantOne;

  /// No description provided for @demoParticipantTwo.
  ///
  /// In en, this message translates to:
  /// **'Ali Rezaei'**
  String get demoParticipantTwo;

  /// No description provided for @scoreOutOfTwenty.
  ///
  /// In en, this message translates to:
  /// **'Score out of 20'**
  String get scoreOutOfTwenty;

  /// No description provided for @feedback.
  ///
  /// In en, this message translates to:
  /// **'Feedback (optional)'**
  String get feedback;

  /// No description provided for @answerImagePreview.
  ///
  /// In en, this message translates to:
  /// **'Submitted answer preview'**
  String get answerImagePreview;

  /// No description provided for @saveMark.
  ///
  /// In en, this message translates to:
  /// **'Save mark'**
  String get saveMark;

  /// No description provided for @markSavedDemo.
  ///
  /// In en, this message translates to:
  /// **'The mark was saved in this demo version.'**
  String get markSavedDemo;

  /// No description provided for @markSaved.
  ///
  /// In en, this message translates to:
  /// **'The mark was saved.'**
  String get markSaved;

  /// No description provided for @uploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading...'**
  String get uploading;

  /// No description provided for @invalidPdf.
  ///
  /// In en, this message translates to:
  /// **'Choose a valid PDF file.'**
  String get invalidPdf;

  /// No description provided for @fileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The file must be 25 MB or smaller.'**
  String get fileTooLarge;

  /// No description provided for @attemptDeadlinePassed.
  ///
  /// In en, this message translates to:
  /// **'The exam deadline has passed.'**
  String get attemptDeadlinePassed;

  /// No description provided for @answerKeySaved.
  ///
  /// In en, this message translates to:
  /// **'The answer key was saved locally.'**
  String get answerKeySaved;

  /// No description provided for @resultPending.
  ///
  /// In en, this message translates to:
  /// **'Result is pending release'**
  String get resultPending;

  /// No description provided for @resultPendingDescription.
  ///
  /// In en, this message translates to:
  /// **'The result becomes visible to the student after organizer finalization.'**
  String get resultPendingDescription;

  /// No description provided for @organizerResultsNotReady.
  ///
  /// In en, this message translates to:
  /// **'Results will be available after the exam closes and all attempts are completed.'**
  String get organizerResultsNotReady;

  /// No description provided for @finalizeResults.
  ///
  /// In en, this message translates to:
  /// **'Finalize and release'**
  String get finalizeResults;

  /// No description provided for @invalidImage.
  ///
  /// In en, this message translates to:
  /// **'Choose a valid image file.'**
  String get invalidImage;

  /// No description provided for @imageTooLarge.
  ///
  /// In en, this message translates to:
  /// **'The image must be 10 MB or smaller.'**
  String get imageTooLarge;

  /// No description provided for @invalidScore.
  ///
  /// In en, this message translates to:
  /// **'The score must be between 0 and 20.'**
  String get invalidScore;

  /// No description provided for @subscription.
  ///
  /// In en, this message translates to:
  /// **'Subscription and quotas'**
  String get subscription;

  /// No description provided for @subscriptionTitle.
  ///
  /// In en, this message translates to:
  /// **'Organizer subscription'**
  String get subscriptionTitle;

  /// No description provided for @subscriptionDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage exam, participant, and storage usage.'**
  String get subscriptionDescription;

  /// No description provided for @activeExamsQuota.
  ///
  /// In en, this message translates to:
  /// **'Active exams'**
  String get activeExamsQuota;

  /// No description provided for @participantsQuota.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get participantsQuota;

  /// No description provided for @storageQuota.
  ///
  /// In en, this message translates to:
  /// **'Storage'**
  String get storageQuota;

  /// No description provided for @plan.
  ///
  /// In en, this message translates to:
  /// **'Subscription plan'**
  String get plan;

  /// No description provided for @freePlan.
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get freePlan;

  /// No description provided for @monthlyPlan.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthlyPlan;

  /// No description provided for @annualPlan.
  ///
  /// In en, this message translates to:
  /// **'Annual'**
  String get annualPlan;

  /// No description provided for @savePlan.
  ///
  /// In en, this message translates to:
  /// **'Save plan'**
  String get savePlan;

  /// No description provided for @examQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'This plan\'s exam quota has been reached.'**
  String get examQuotaExceeded;

  /// No description provided for @invalidExamDraft.
  ///
  /// In en, this message translates to:
  /// **'The exam information is incomplete or invalid.'**
  String get invalidExamDraft;

  /// No description provided for @storageQuotaExceeded.
  ///
  /// In en, this message translates to:
  /// **'This plan\'s storage quota has been reached.'**
  String get storageQuotaExceeded;

  /// No description provided for @accessDeniedTitle.
  ///
  /// In en, this message translates to:
  /// **'Access is not available'**
  String get accessDeniedTitle;

  /// No description provided for @accessDeniedDescription.
  ///
  /// In en, this message translates to:
  /// **'This account does not have permission to manage exams.'**
  String get accessDeniedDescription;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @archiveExam.
  ///
  /// In en, this message translates to:
  /// **'Archive exam'**
  String get archiveExam;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Time to create a new exam'**
  String get dashboardGreeting;

  /// No description provided for @dashboardDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage all your exams and their status from here.'**
  String get dashboardDescription;

  /// No description provided for @recentExams.
  ///
  /// In en, this message translates to:
  /// **'Recent exams'**
  String get recentExams;

  /// No description provided for @createExam.
  ///
  /// In en, this message translates to:
  /// **'New exam'**
  String get createExam;

  /// No description provided for @totalExams.
  ///
  /// In en, this message translates to:
  /// **'All exams'**
  String get totalExams;

  /// No description provided for @totalParticipants.
  ///
  /// In en, this message translates to:
  /// **'Participants'**
  String get totalParticipants;

  /// No description provided for @storageUsed.
  ///
  /// In en, this message translates to:
  /// **'Storage used'**
  String get storageUsed;

  /// No description provided for @questions.
  ///
  /// In en, this message translates to:
  /// **'questions'**
  String get questions;

  /// No description provided for @participants.
  ///
  /// In en, this message translates to:
  /// **'participants'**
  String get participants;

  /// No description provided for @examDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get examDraft;

  /// No description provided for @examScheduled.
  ///
  /// In en, this message translates to:
  /// **'Scheduled'**
  String get examScheduled;

  /// No description provided for @examActive.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get examActive;

  /// No description provided for @examClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get examClosed;

  /// No description provided for @examStartsIn.
  ///
  /// In en, this message translates to:
  /// **'Starts in {time}'**
  String examStartsIn(Object time);

  /// No description provided for @examRemaining.
  ///
  /// In en, this message translates to:
  /// **'{time} remaining'**
  String examRemaining(Object time);

  /// No description provided for @examTimeWindow.
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String examTimeWindow(Object end, Object start);

  /// No description provided for @examEnded.
  ///
  /// In en, this message translates to:
  /// **'Exam ended'**
  String get examEnded;

  /// No description provided for @examTimeDays.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String examTimeDays(num count);

  /// No description provided for @examTimeHours.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 hour} other{{count} hours}}'**
  String examTimeHours(num count);

  /// No description provided for @examTimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 minute} other{{count} minutes}}'**
  String examTimeMinutes(num count);

  /// No description provided for @dashboardError.
  ///
  /// In en, this message translates to:
  /// **'The dashboard could not be loaded.'**
  String get dashboardError;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @examBasics.
  ///
  /// In en, this message translates to:
  /// **'Exam basics'**
  String get examBasics;

  /// No description provided for @examBasicsDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the main exam details. More settings can be added later.'**
  String get examBasicsDescription;

  /// No description provided for @examTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam title'**
  String get examTitle;

  /// No description provided for @examTitleHint.
  ///
  /// In en, this message translates to:
  /// **'For example, Grade 10 final mathematics'**
  String get examTitleHint;

  /// No description provided for @examType.
  ///
  /// In en, this message translates to:
  /// **'Exam type'**
  String get examType;

  /// No description provided for @multipleChoice.
  ///
  /// In en, this message translates to:
  /// **'Multiple choice'**
  String get multipleChoice;

  /// No description provided for @descriptive.
  ///
  /// In en, this message translates to:
  /// **'Descriptive'**
  String get descriptive;

  /// No description provided for @questionCount.
  ///
  /// In en, this message translates to:
  /// **'Question count'**
  String get questionCount;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @examConfiguration.
  ///
  /// In en, this message translates to:
  /// **'Exam settings'**
  String get examConfiguration;

  /// No description provided for @examConfigurationDescription.
  ///
  /// In en, this message translates to:
  /// **'Set the number of questions and the time limit.'**
  String get examConfigurationDescription;

  /// No description provided for @scoringOptions.
  ///
  /// In en, this message translates to:
  /// **'Scoring and practice'**
  String get scoringOptions;

  /// No description provided for @negativeMarking.
  ///
  /// In en, this message translates to:
  /// **'Negative marking'**
  String get negativeMarking;

  /// No description provided for @noNegativeMarking.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noNegativeMarking;

  /// No description provided for @negativeQuarter.
  ///
  /// In en, this message translates to:
  /// **'1/4 point'**
  String get negativeQuarter;

  /// No description provided for @negativeThird.
  ///
  /// In en, this message translates to:
  /// **'1/3 point'**
  String get negativeThird;

  /// No description provided for @negativeHalf.
  ///
  /// In en, this message translates to:
  /// **'1/2 point'**
  String get negativeHalf;

  /// No description provided for @practiceMode.
  ///
  /// In en, this message translates to:
  /// **'Practice mode'**
  String get practiceMode;

  /// No description provided for @practiceModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Allow students to retry the exam for practice.'**
  String get practiceModeDescription;

  /// No description provided for @practiceAttemptLimit.
  ///
  /// In en, this message translates to:
  /// **'Practice attempts'**
  String get practiceAttemptLimit;

  /// No description provided for @startMainAttempt.
  ///
  /// In en, this message translates to:
  /// **'Start exam'**
  String get startMainAttempt;

  /// No description provided for @startPracticeAttempt.
  ///
  /// In en, this message translates to:
  /// **'Practice exam'**
  String get startPracticeAttempt;

  /// No description provided for @practiceChoiceDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to enter this exam. Practice attempts do not affect the main result.'**
  String get practiceChoiceDescription;

  /// No description provided for @exportResults.
  ///
  /// In en, this message translates to:
  /// **'Export results'**
  String get exportResults;

  /// No description provided for @exportReady.
  ///
  /// In en, this message translates to:
  /// **'The results file is ready to open.'**
  String get exportReady;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'We could not create the results file.'**
  String get exportFailed;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change password'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In en, this message translates to:
  /// **'Current password'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New password'**
  String get newPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In en, this message translates to:
  /// **'Password changed. Please sign in again.'**
  String get passwordChanged;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit profile'**
  String get editProfile;

  /// No description provided for @displayName.
  ///
  /// In en, this message translates to:
  /// **'Display name'**
  String get displayName;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated.'**
  String get profileUpdated;

  /// No description provided for @signOutAllSessions.
  ///
  /// In en, this message translates to:
  /// **'Sign out all sessions'**
  String get signOutAllSessions;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @schedule.
  ///
  /// In en, this message translates to:
  /// **'Exam schedule'**
  String get schedule;

  /// No description provided for @scheduleDescription.
  ///
  /// In en, this message translates to:
  /// **'You can set the exam date and time in the next step.'**
  String get scheduleDescription;

  /// No description provided for @saveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get saveDraft;

  /// No description provided for @draftSavedLocally.
  ///
  /// In en, this message translates to:
  /// **'The exam draft was saved.'**
  String get draftSavedLocally;

  /// No description provided for @scheduleTitle.
  ///
  /// In en, this message translates to:
  /// **'Set the exam schedule'**
  String get scheduleTitle;

  /// No description provided for @scheduleFullDescription.
  ///
  /// In en, this message translates to:
  /// **'Students will only be able to access the exam during this time window.'**
  String get scheduleFullDescription;

  /// No description provided for @examDate.
  ///
  /// In en, this message translates to:
  /// **'Exam date'**
  String get examDate;

  /// No description provided for @examTime.
  ///
  /// In en, this message translates to:
  /// **'Start time'**
  String get examTime;

  /// No description provided for @chooseDate.
  ///
  /// In en, this message translates to:
  /// **'Choose a date'**
  String get chooseDate;

  /// No description provided for @chooseTime.
  ///
  /// In en, this message translates to:
  /// **'Choose a time'**
  String get chooseTime;

  /// No description provided for @confirmSchedule.
  ///
  /// In en, this message translates to:
  /// **'Confirm schedule'**
  String get confirmSchedule;

  /// No description provided for @splashTagline.
  ///
  /// In en, this message translates to:
  /// **'Build better exams, more simply'**
  String get splashTagline;

  /// No description provided for @contentSetup.
  ///
  /// In en, this message translates to:
  /// **'Exam content'**
  String get contentSetup;

  /// No description provided for @contentSetupDescription.
  ///
  /// In en, this message translates to:
  /// **'Prepare the question booklet and correct answers for the exam.'**
  String get contentSetupDescription;

  /// No description provided for @uploadBooklet.
  ///
  /// In en, this message translates to:
  /// **'Upload question booklet'**
  String get uploadBooklet;

  /// No description provided for @bookletAttached.
  ///
  /// In en, this message translates to:
  /// **'Question booklet is ready'**
  String get bookletAttached;

  /// No description provided for @bookletDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose a PDF to display to students.'**
  String get bookletDescription;

  /// No description provided for @demoBookletName.
  ///
  /// In en, this message translates to:
  /// **'Exam booklet (demo).pdf'**
  String get demoBookletName;

  /// No description provided for @answerKey.
  ///
  /// In en, this message translates to:
  /// **'Answer key'**
  String get answerKey;

  /// No description provided for @answerKeyDescription.
  ///
  /// In en, this message translates to:
  /// **'Choose the correct option for each question.'**
  String get answerKeyDescription;

  /// No description provided for @optionA.
  ///
  /// In en, this message translates to:
  /// **'A'**
  String get optionA;

  /// No description provided for @optionB.
  ///
  /// In en, this message translates to:
  /// **'B'**
  String get optionB;

  /// No description provided for @optionC.
  ///
  /// In en, this message translates to:
  /// **'C'**
  String get optionC;

  /// No description provided for @optionD.
  ///
  /// In en, this message translates to:
  /// **'D'**
  String get optionD;

  /// No description provided for @saveContent.
  ///
  /// In en, this message translates to:
  /// **'Save content'**
  String get saveContent;

  /// No description provided for @reviewAndPublish.
  ///
  /// In en, this message translates to:
  /// **'Review and publish'**
  String get reviewAndPublish;

  /// No description provided for @reviewAndPublishDescription.
  ///
  /// In en, this message translates to:
  /// **'Review all details and prepare the exam for publication.'**
  String get reviewAndPublishDescription;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Your exam is ready to review'**
  String get reviewTitle;

  /// No description provided for @reviewDescription.
  ///
  /// In en, this message translates to:
  /// **'Review the exam information once before publishing.'**
  String get reviewDescription;

  /// No description provided for @readyToPublish.
  ///
  /// In en, this message translates to:
  /// **'Ready to publish'**
  String get readyToPublish;

  /// No description provided for @examDetailsReady.
  ///
  /// In en, this message translates to:
  /// **'Exam details are complete'**
  String get examDetailsReady;

  /// No description provided for @scheduleReady.
  ///
  /// In en, this message translates to:
  /// **'Schedule is configured'**
  String get scheduleReady;

  /// No description provided for @bookletReady.
  ///
  /// In en, this message translates to:
  /// **'Question booklet is added'**
  String get bookletReady;

  /// No description provided for @answerKeyReady.
  ///
  /// In en, this message translates to:
  /// **'Answer key is ready'**
  String get answerKeyReady;

  /// No description provided for @demoExamName.
  ///
  /// In en, this message translates to:
  /// **'Grade 10 final mathematics'**
  String get demoExamName;

  /// No description provided for @publishExam.
  ///
  /// In en, this message translates to:
  /// **'Publish exam'**
  String get publishExam;

  /// No description provided for @publishDemoMessage.
  ///
  /// In en, this message translates to:
  /// **'Publishing will be connected to the backend later.'**
  String get publishDemoMessage;

  /// No description provided for @publishSuccess.
  ///
  /// In en, this message translates to:
  /// **'The exam is now available to students.'**
  String get publishSuccess;

  /// No description provided for @startExam.
  ///
  /// In en, this message translates to:
  /// **'Start exam'**
  String get startExam;

  /// No description provided for @previewExam.
  ///
  /// In en, this message translates to:
  /// **'Preview exam'**
  String get previewExam;

  /// No description provided for @demoTimer.
  ///
  /// In en, this message translates to:
  /// **'45:00'**
  String get demoTimer;

  /// No description provided for @submitAttempt.
  ///
  /// In en, this message translates to:
  /// **'Submit answers'**
  String get submitAttempt;

  /// No description provided for @submitAttemptDescription.
  ///
  /// In en, this message translates to:
  /// **'You will not be able to change answers after final submission. Continue?'**
  String get submitAttemptDescription;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @questionBooklet.
  ///
  /// In en, this message translates to:
  /// **'Question booklet'**
  String get questionBooklet;

  /// No description provided for @bookletPreviewDescription.
  ///
  /// In en, this message translates to:
  /// **'Preview of the exam PDF'**
  String get bookletPreviewDescription;

  /// No description provided for @openBooklet.
  ///
  /// In en, this message translates to:
  /// **'Open booklet'**
  String get openBooklet;

  /// No description provided for @question.
  ///
  /// In en, this message translates to:
  /// **'Question'**
  String get question;

  /// No description provided for @demoQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which option is the correct answer to this question?'**
  String get demoQuestion;

  /// No description provided for @demoOptionA.
  ///
  /// In en, this message translates to:
  /// **'Option A'**
  String get demoOptionA;

  /// No description provided for @demoOptionB.
  ///
  /// In en, this message translates to:
  /// **'Option B'**
  String get demoOptionB;

  /// No description provided for @demoOptionC.
  ///
  /// In en, this message translates to:
  /// **'Option C'**
  String get demoOptionC;

  /// No description provided for @demoOptionD.
  ///
  /// In en, this message translates to:
  /// **'Option D'**
  String get demoOptionD;

  /// No description provided for @questionNavigation.
  ///
  /// In en, this message translates to:
  /// **'Question navigation'**
  String get questionNavigation;

  /// No description provided for @results.
  ///
  /// In en, this message translates to:
  /// **'Results'**
  String get results;

  /// No description provided for @resultsTitle.
  ///
  /// In en, this message translates to:
  /// **'Exam result report'**
  String get resultsTitle;

  /// No description provided for @resultsReleased.
  ///
  /// In en, this message translates to:
  /// **'Final result has been released'**
  String get resultsReleased;

  /// No description provided for @finalScore.
  ///
  /// In en, this message translates to:
  /// **'Final score'**
  String get finalScore;

  /// No description provided for @scorePercentage.
  ///
  /// In en, this message translates to:
  /// **'Percentage: 87.5%'**
  String get scorePercentage;

  /// No description provided for @answerBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Answer breakdown'**
  String get answerBreakdown;

  /// No description provided for @correctAnswers.
  ///
  /// In en, this message translates to:
  /// **'Correct answers'**
  String get correctAnswers;

  /// No description provided for @wrongAnswers.
  ///
  /// In en, this message translates to:
  /// **'Wrong answers'**
  String get wrongAnswers;

  /// No description provided for @unanswered.
  ///
  /// In en, this message translates to:
  /// **'Unanswered'**
  String get unanswered;

  /// No description provided for @rank.
  ///
  /// In en, this message translates to:
  /// **'Exam rank'**
  String get rank;

  /// No description provided for @rankDescription.
  ///
  /// In en, this message translates to:
  /// **'Your rank among all participants'**
  String get rankDescription;

  /// No description provided for @backToDashboard.
  ///
  /// In en, this message translates to:
  /// **'Back to dashboard'**
  String get backToDashboard;

  /// No description provided for @previewResults.
  ///
  /// In en, this message translates to:
  /// **'Preview result'**
  String get previewResults;

  /// No description provided for @descriptiveExam.
  ///
  /// In en, this message translates to:
  /// **'Descriptive exam'**
  String get descriptiveExam;

  /// No description provided for @descriptiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Submit your descriptive answers'**
  String get descriptiveTitle;

  /// No description provided for @descriptiveDescription.
  ///
  /// In en, this message translates to:
  /// **'Upload a clear image for each answer.'**
  String get descriptiveDescription;

  /// No description provided for @answerPages.
  ///
  /// In en, this message translates to:
  /// **'Answer pages'**
  String get answerPages;

  /// No description provided for @answerPagesDescription.
  ///
  /// In en, this message translates to:
  /// **'You can add multiple images in any order.'**
  String get answerPagesDescription;

  /// No description provided for @addAnswerPage.
  ///
  /// In en, this message translates to:
  /// **'Add answer page'**
  String get addAnswerPage;

  /// No description provided for @noAnswerPages.
  ///
  /// In en, this message translates to:
  /// **'No images added yet'**
  String get noAnswerPages;

  /// No description provided for @answerPage.
  ///
  /// In en, this message translates to:
  /// **'Answer page'**
  String get answerPage;

  /// No description provided for @demoImageName.
  ///
  /// In en, this message translates to:
  /// **'Answer image (demo).jpg'**
  String get demoImageName;

  /// No description provided for @removeAnswerPage.
  ///
  /// In en, this message translates to:
  /// **'Remove answer page'**
  String get removeAnswerPage;

  /// No description provided for @submitDescriptiveAnswers.
  ///
  /// In en, this message translates to:
  /// **'Submit answers'**
  String get submitDescriptiveAnswers;

  /// No description provided for @descriptiveSubmittedDemo.
  ///
  /// In en, this message translates to:
  /// **'Answers will be uploaded when the backend is connected.'**
  String get descriptiveSubmittedDemo;

  /// No description provided for @descriptiveSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Your descriptive answers were submitted.'**
  String get descriptiveSubmitted;

  /// No description provided for @previewDescriptive.
  ///
  /// In en, this message translates to:
  /// **'Preview descriptive exam'**
  String get previewDescriptive;

  /// No description provided for @studentDashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Ready to take an exam?'**
  String get studentDashboardGreeting;

  /// No description provided for @studentDashboardGreetingNamed.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String studentDashboardGreetingNamed(Object name);

  /// No description provided for @studentDashboardDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the exam code shared by your organizer to start or resume your attempt.'**
  String get studentDashboardDescription;

  /// No description provided for @studentAttempts.
  ///
  /// In en, this message translates to:
  /// **'My attempts'**
  String get studentAttempts;

  /// No description provided for @studentAttemptInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get studentAttemptInProgress;

  /// No description provided for @studentAttemptSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get studentAttemptSubmitted;

  /// No description provided for @studentAttemptTimedOut.
  ///
  /// In en, this message translates to:
  /// **'Time expired'**
  String get studentAttemptTimedOut;

  /// No description provided for @studentResumeExam.
  ///
  /// In en, this message translates to:
  /// **'Resume exam'**
  String get studentResumeExam;

  /// No description provided for @studentNoAttempts.
  ///
  /// In en, this message translates to:
  /// **'Your completed and active exams will appear here.'**
  String get studentNoAttempts;

  /// No description provided for @enterExamCode.
  ///
  /// In en, this message translates to:
  /// **'Enter exam code'**
  String get enterExamCode;

  /// No description provided for @examCode.
  ///
  /// In en, this message translates to:
  /// **'Exam code'**
  String get examCode;

  /// No description provided for @examCodeDescription.
  ///
  /// In en, this message translates to:
  /// **'Enter the code shared by your organizer. You can safely leave and resume while the exam is open.'**
  String get examCodeDescription;

  /// No description provided for @examCodeRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter an exam code.'**
  String get examCodeRequired;

  /// No description provided for @examCodeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This exam is unavailable or is not currently open.'**
  String get examCodeUnavailable;

  /// No description provided for @examAccessCode.
  ///
  /// In en, this message translates to:
  /// **'Student access code'**
  String get examAccessCode;

  /// No description provided for @examCodeCopied.
  ///
  /// In en, this message translates to:
  /// **'Exam code copied.'**
  String get examCodeCopied;

  /// No description provided for @copy.
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// No description provided for @attemptChanged.
  ///
  /// In en, this message translates to:
  /// **'Your answers changed in another session. The latest attempt has been restored.'**
  String get attemptChanged;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get forgotPassword;

  /// No description provided for @sendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get sendResetLink;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset password'**
  String get resetPassword;

  /// No description provided for @resetToken.
  ///
  /// In en, this message translates to:
  /// **'Reset token'**
  String get resetToken;

  /// No description provided for @passwordResetEmailSent.
  ///
  /// In en, this message translates to:
  /// **'Check your email for the reset token.'**
  String get passwordResetEmailSent;

  /// No description provided for @passwordResetCompleted.
  ///
  /// In en, this message translates to:
  /// **'Password reset completed.'**
  String get passwordResetCompleted;

  /// No description provided for @exportCsv.
  ///
  /// In en, this message translates to:
  /// **'CSV'**
  String get exportCsv;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Excel'**
  String get exportExcel;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF'**
  String get exportPdf;

  /// No description provided for @offlineSplashTitle.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get offlineSplashTitle;

  /// No description provided for @offlineSplashDescription.
  ///
  /// In en, this message translates to:
  /// **'Check your connection to continue.'**
  String get offlineSplashDescription;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'You are offline.'**
  String get offlineBanner;

  /// No description provided for @offlineRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get offlineRetry;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'fa'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fa':
      return AppLocalizationsFa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
