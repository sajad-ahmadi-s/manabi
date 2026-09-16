import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azmoon_saz/core/network/api_client.dart';
import 'package:azmoon_saz/core/network/api_configuration.dart';
import 'package:azmoon_saz/core/network/api_credentials_store.dart';
import 'package:azmoon_saz/features/authentication/data/authentication_repository.dart';
import 'package:azmoon_saz/features/authentication/data/remote_authentication_repository.dart';
import 'package:azmoon_saz/features/authentication/models/account_role.dart';
import 'package:azmoon_saz/features/authentication/models/auth_session.dart';
import 'package:azmoon_saz/features/dashboard/data/dashboard_repository.dart';
import 'package:azmoon_saz/features/dashboard/data/local_dashboard_repository.dart';
import 'package:azmoon_saz/features/dashboard/data/remote_dashboard_repository.dart';
import 'package:azmoon_saz/features/dashboard/data/remote_student_dashboard_repository.dart';
import 'package:azmoon_saz/features/exam_participation/data/attempt_repository.dart';
import 'package:azmoon_saz/features/exam_participation/data/local_attempt_repository.dart';
import 'package:azmoon_saz/features/exam_participation/data/remote_attempt_repository.dart';
import 'package:azmoon_saz/features/results/data/local_results_repository.dart';
import 'package:azmoon_saz/features/results/data/remote_results_repository.dart';
import 'package:azmoon_saz/features/results/data/results_repository.dart';
import 'package:azmoon_saz/features/descriptive_participation/data/local_descriptive_repository.dart';
import 'package:azmoon_saz/features/descriptive_participation/data/remote_descriptive_repository.dart';
import 'package:azmoon_saz/features/descriptive_marking/data/descriptive_mark_repository.dart';
import 'package:azmoon_saz/features/descriptive_marking/data/local_descriptive_mark_repository.dart';
import 'package:azmoon_saz/features/descriptive_marking/data/remote_descriptive_mark_repository.dart';
import 'package:azmoon_saz/features/exam_creation/data/exam_repository.dart';
import 'package:azmoon_saz/features/exam_creation/data/local_answer_key_repository.dart';
import 'package:azmoon_saz/features/exam_creation/data/local_exam_repository.dart';
import 'package:azmoon_saz/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:azmoon_saz/features/exam_creation/data/remote_answer_key_repository.dart';
import 'package:azmoon_saz/features/exam_creation/data/remote_exam_repository.dart';
import 'package:azmoon_saz/features/exam_creation/data/remote_file_storage_repository.dart';
import 'package:azmoon_saz/features/subscription/data/local_subscription_repository.dart';

/// Selects local or API-backed repositories once at application startup.
final class AppDependencies {
  AppDependencies._({
    required this.authenticationRepository,
    required this.examRepository,
    required this.answerKeyRepository,
    required this.fileStorageRepository,
    required this.attemptRepository,
    required this.resultsRepository,
    required this.descriptiveRepository,
    required this.descriptiveMarkRepository,
    required this.subscriptionRepository,
    required DashboardRepository Function(AuthSession session)
    dashboardRepositoryFor,
    required this.studentDashboardRepository,
  }) : _dashboardRepositoryFor = dashboardRepositoryFor;

  factory AppDependencies.create({
    required SharedPreferencesAsync preferences,
    required ApiConfiguration apiConfiguration,
  }) {
    final localAuthentication = LocalAuthenticationRepository(preferences);
    final localExams = LocalExamRepository(preferences);
    final localAnswerKeys = LocalAnswerKeyRepository(preferences);
    final localFiles = LocalFileStorageRepository(preferences);
    final localAttempts = LocalAttemptRepository(preferences);
    final localResults = LocalResultsRepository(preferences);
    final localDescriptive = LocalDescriptiveRepository(preferences);
    final localDescriptiveMarks = LocalDescriptiveMarkRepository(preferences);
    DashboardRepository localDashboard(AuthSession session) =>
        LocalDashboardRepository(
          preferences: preferences,
          ownerId: session.userId,
          canManageExams: session.role.canManageExams,
        );

    if (!apiConfiguration.isRemoteEnabled) {
      return AppDependencies._(
        authenticationRepository: localAuthentication,
        examRepository: localExams,
        answerKeyRepository: localAnswerKeys,
        fileStorageRepository: localFiles,
        attemptRepository: localAttempts,
        resultsRepository: localResults,
        descriptiveRepository: localDescriptive,
        descriptiveMarkRepository: localDescriptiveMarks,
        subscriptionRepository: LocalSubscriptionRepository(preferences),
        dashboardRepositoryFor: localDashboard,
        studentDashboardRepository: LocalDashboardRepository(
          preferences: preferences,
          ownerId: '',
          canManageExams: false,
        ),
      );
    }

    final client = ApiClient(
      configuration: apiConfiguration,
      credentialsStore: SecureApiCredentialsStore(const FlutterSecureStorage()),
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
