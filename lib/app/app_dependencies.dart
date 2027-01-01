import 'package:manabi/features/demo/data/demo_preferences.dart';
import 'package:manabi/features/demo/data/demo_mark_repository.dart';
import 'package:manabi/features/demo/data/demo_results_repository.dart';
import 'package:manabi/features/demo/data/classroom_dashboard_repository.dart';
import 'package:manabi/features/demo/logic/classroom.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:manabi/core/network/api_client.dart';
import 'package:manabi/core/network/api_configuration.dart';
import 'package:manabi/core/network/api_credentials_store.dart';
import 'package:manabi/features/authentication/data/authentication_repository.dart';
import 'package:manabi/features/authentication/data/remote_authentication_repository.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/models/auth_session.dart';
import 'package:manabi/features/dashboard/data/dashboard_repository.dart';
import 'package:manabi/features/dashboard/data/local_dashboard_repository.dart';
import 'package:manabi/features/dashboard/data/remote_dashboard_repository.dart';
import 'package:manabi/features/dashboard/data/remote_student_dashboard_repository.dart';
import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/exam_participation/data/local_attempt_repository.dart';
import 'package:manabi/features/exam_participation/data/remote_attempt_repository.dart';
import 'package:manabi/features/results/data/local_results_repository.dart';
import 'package:manabi/features/results/data/remote_results_repository.dart';
import 'package:manabi/features/results/data/results_repository.dart';
import 'package:manabi/features/descriptive_participation/data/local_descriptive_repository.dart';
import 'package:manabi/features/descriptive_participation/data/remote_descriptive_repository.dart';
import 'package:manabi/features/descriptive_marking/data/descriptive_mark_repository.dart';
import 'package:manabi/features/descriptive_marking/data/local_descriptive_mark_repository.dart';
import 'package:manabi/features/descriptive_marking/data/remote_descriptive_mark_repository.dart';
import 'package:manabi/features/exam_creation/data/exam_repository.dart';
import 'package:manabi/features/exam_creation/data/local_answer_key_repository.dart';
import 'package:manabi/features/exam_creation/data/local_exam_repository.dart';
import 'package:manabi/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:manabi/features/exam_creation/data/remote_answer_key_repository.dart';
import 'package:manabi/features/exam_creation/data/remote_exam_repository.dart';
import 'package:manabi/features/exam_creation/data/remote_file_storage_repository.dart';
import 'package:manabi/features/subscription/data/local_subscription_repository.dart';

/// Selects local or API-backed repositories once at application startup.
final class AppDependencies {
  AppDependencies._({
    required this.authenticationRepository,
    required this.examRepository,
    required this.answerKeyRepository,
    required this.fileStorageRepository,
    required this.attemptRepository,
    required this.objectiveResults,
    required this.resultsRepository,
    required this.descriptiveRepository,
    required this.descriptiveMarkRepository,
    required this.subscriptionRepository,
    required this._dashboardRepositoryFor,
    required this.studentDashboardRepository,
  });

  factory AppDependencies.create({
    required SharedPreferencesAsync preferences,
    required ApiConfiguration apiConfiguration,
  }) => AppDependencies._compose(preferences, apiConfiguration);
  factory AppDependencies.demo(DemoPreferences preferences) =>
      AppDependencies._compose(preferences, null);
  factory AppDependencies._compose(
    SharedPreferencesAsync preferences,
    ApiConfiguration? apiConfiguration,
  ) {
    final demo = apiConfiguration == null;
    final localAuthentication = LocalAuthenticationRepository(preferences);
    final localExams = LocalExamRepository(preferences);
    final localAnswerKeys = LocalAnswerKeyRepository(preferences);
    final localFiles = LocalFileStorageRepository(preferences);
    final localAttempts = LocalAttemptRepository(
      preferences,
      codeLookup: demo
          ? (code) async =>
                classroomExam(await localExams.readForOwner(teacher), code) ??
                (throw const AttemptExamUnavailableFailure())
          : null,
    );
    final localResults = LocalResultsRepository(preferences);
    final localDescriptive = LocalDescriptiveRepository(
      preferences,
      localFiles,
    );
    final localDescriptiveMarks = LocalDescriptiveMarkRepository(preferences);
    DashboardRepository localDashboard(AuthSession session) =>
        LocalDashboardRepository(
          preferences: preferences,
          ownerId: session.userId,
          canManageExams: session.role.canManageExams,
        );

    if (apiConfiguration == null || !apiConfiguration.isRemoteEnabled) {
      return AppDependencies._(
        authenticationRepository: localAuthentication,
        examRepository: localExams,
        answerKeyRepository: localAnswerKeys,
        fileStorageRepository: localFiles,
        attemptRepository: localAttempts,
        objectiveResults: localResults,
        resultsRepository: demo
            ? DemoResultsRepository(localResults, localDescriptive)
            : localResults,
        descriptiveRepository: localDescriptive,
        descriptiveMarkRepository: demo
            ? DemoMarkRepository(
                localDescriptive,
                localDescriptiveMarks,
                localResults,
              )
            : localDescriptiveMarks,
        subscriptionRepository: LocalSubscriptionRepository(preferences),
        dashboardRepositoryFor: demo
            ? (session) => ClassroomDashboardRepository(
                localDashboard(session),
                localDescriptive,
                localResults,
              )
            : localDashboard,
        studentDashboardRepository: LocalDashboardRepository(
          preferences: preferences,
          ownerId: '',
          canManageExams: false,
        ),
      );
    }

    final client = ApiClient(
      configuration: apiConfiguration,
      credentialsStore: kIsWeb
          ? BrowserApiCredentialsStore()
          : SecureApiCredentialsStore(const FlutterSecureStorage()),
    );
    return AppDependencies._(
      authenticationRepository: RemoteAuthenticationRepository(client),
      examRepository: RemoteExamRepository(client.api),
      answerKeyRepository: RemoteAnswerKeyRepository(
        api: client.api,
        cache: localAnswerKeys,
      ),
      fileStorageRepository: RemoteFileStorageRepository(client.api),
      attemptRepository: RemoteAttemptRepository(client.api),
      objectiveResults: localResults,
      resultsRepository: RemoteResultsRepository(client.api),
      descriptiveRepository: RemoteDescriptiveRepository(client.api),
      descriptiveMarkRepository: RemoteDescriptiveMarkRepository(client.api),
      subscriptionRepository: RemoteSubscriptionRepository(client.api),
      dashboardRepositoryFor: (session) => session.role.canManageExams
          ? RemoteDashboardRepository(api: client.api, ownerId: session.userId)
          : localDashboard(session),
      studentDashboardRepository: RemoteStudentDashboardRepository(client.api),
    );
  }

  final AuthenticationRepository authenticationRepository;
  final ExamRepository examRepository;
  final AnswerKeyRepository answerKeyRepository;
  final FileStorageRepository fileStorageRepository;
  final AttemptRepository attemptRepository;
  final ObjectiveResultRepository objectiveResults;
  final ResultsRepository resultsRepository;
  final DescriptiveRepository descriptiveRepository;
  final DescriptiveMarkRepository descriptiveMarkRepository;
  final SubscriptionRepository subscriptionRepository;
  final DashboardRepository Function(AuthSession session)
  _dashboardRepositoryFor;
  final DashboardRepository studentDashboardRepository;

  DashboardRepository dashboardRepositoryFor(AuthSession session) =>
      _dashboardRepositoryFor(session);
}
