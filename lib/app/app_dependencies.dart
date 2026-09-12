import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/network/api_client.dart';
import '../core/network/api_configuration.dart';
import '../core/network/api_credentials_store.dart';
import '../features/authentication/data/authentication_repository.dart';
import '../features/authentication/data/remote_authentication_repository.dart';
import '../features/authentication/models/account_role.dart';
import '../features/authentication/models/auth_session.dart';
import '../features/dashboard/data/dashboard_repository.dart';
import '../features/dashboard/data/local_dashboard_repository.dart';
import '../features/dashboard/data/remote_dashboard_repository.dart';
import '../features/exam_creation/data/exam_repository.dart';
import '../features/exam_creation/data/local_answer_key_repository.dart';
import '../features/exam_creation/data/local_exam_repository.dart';
import '../features/exam_creation/data/local_file_storage_repository.dart';
import '../features/exam_creation/data/remote_answer_key_repository.dart';
import '../features/exam_creation/data/remote_exam_repository.dart';
import '../features/exam_creation/data/remote_file_storage_repository.dart';

/// Selects local or API-backed repositories once at application startup.
final class AppDependencies {
  AppDependencies._({
    required this.authenticationRepository,
    required this.examRepository,
    required this.answerKeyRepository,
    required this.fileStorageRepository,
    required DashboardRepository Function(AuthSession session)
    dashboardRepositoryFor,
  }) : _dashboardRepositoryFor = dashboardRepositoryFor;

  factory AppDependencies.create({
    required SharedPreferencesAsync preferences,
    required ApiConfiguration apiConfiguration,
  }) {
    final localAuthentication = LocalAuthenticationRepository(preferences);
    final localExams = LocalExamRepository(preferences);
    final localAnswerKeys = LocalAnswerKeyRepository(preferences);
    final localFiles = LocalFileStorageRepository(preferences);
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
        dashboardRepositoryFor: localDashboard,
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
      dashboardRepositoryFor: (session) => session.role.canManageExams
          ? RemoteDashboardRepository(api: client.api, ownerId: session.userId)
          : localDashboard(session),
    );
  }

  final AuthenticationRepository authenticationRepository;
  final ExamRepository examRepository;
  final AnswerKeyRepository answerKeyRepository;
  final FileStorageRepository fileStorageRepository;
  final DashboardRepository Function(AuthSession session)
  _dashboardRepositoryFor;

  DashboardRepository dashboardRepositoryFor(AuthSession session) =>
      _dashboardRepositoryFor(session);
}
