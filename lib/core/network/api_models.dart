import 'package:json_annotation/json_annotation.dart';

part 'api_models.g.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum ApiAccountRole { organizer, student }

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiAccount {
  const ApiAccount({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
  });

  factory ApiAccount.fromJson(Map<String, dynamic> json) =>
      _$ApiAccountFromJson(json);

  final String id;
  final String email;
  final String displayName;
  final ApiAccountRole role;
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiSession {
  const ApiSession({
    required this.account,
    required this.accessToken,
    required this.expiresAt,
    this.refreshToken,
  });

  factory ApiSession.fromJson(Map<String, dynamic> json) =>
      _$ApiSessionFromJson(json);

  final ApiAccount account;
  final String accessToken;
  final DateTime expiresAt;
  final String? refreshToken;
}

@JsonSerializable(fieldRename: FieldRename.snake, createFactory: false)
final class ApiRegisterRequest {
  const ApiRegisterRequest({
    required this.email,
    required this.password,
    required this.displayName,
    required this.role,
  });

  final String email;
  final String password;
  final String displayName;
  final ApiAccountRole role;

  Map<String, dynamic> toJson() => _$ApiRegisterRequestToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, createFactory: false)
final class ApiLoginRequest {
  const ApiLoginRequest({required this.email, required this.password});

  final String email;
  final String password;

  Map<String, dynamic> toJson() => _$ApiLoginRequestToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, createFactory: false)
final class ApiRefreshRequest {
  const ApiRefreshRequest({required this.refreshToken});

  final String refreshToken;

  Map<String, dynamic> toJson() => _$ApiRefreshRequestToJson(this);
}

@JsonEnum(fieldRename: FieldRename.snake)
enum ApiExamType { multipleChoice, descriptive }

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiExam {
  const ApiExam({
    required this.id,
    required this.publicSlug,
    required this.title,
    required this.type,
    required this.lifecycle,
    required this.questionCount,
    required this.opensAt,
    required this.closesAt,
    required this.durationSeconds,
    required this.negativeMarkNumerator,
    required this.negativeMarkDenominator,
    required this.practiceEnabled,
    required this.practiceAttemptLimit,
    required this.createdAt,
    this.bookletFileId,
    this.archivedAt,
  });

  factory ApiExam.fromJson(Map<String, dynamic> json) =>
      _$ApiExamFromJson(json);

  final String id;
  final String publicSlug;
  final String title;
  final ApiExamType type;
  final String lifecycle;
  final int questionCount;
  final DateTime opensAt;
  final DateTime closesAt;
  final int durationSeconds;
  final int negativeMarkNumerator;
  final int negativeMarkDenominator;
  final bool practiceEnabled;
  final int practiceAttemptLimit;
  final String? bookletFileId;
  final DateTime? archivedAt;
  final DateTime createdAt;
}

@JsonSerializable(fieldRename: FieldRename.snake, createFactory: false)
final class ApiUpsertExamRequest {
  const ApiUpsertExamRequest({
    required this.title,
    required this.type,
    required this.questionCount,
    required this.opensAt,
    required this.closesAt,
    required this.durationSeconds,
    required this.negativeMarkNumerator,
    required this.negativeMarkDenominator,
    required this.practiceEnabled,
    required this.practiceAttemptLimit,
  });

  final String title;
  final ApiExamType type;
  final int questionCount;
  final DateTime opensAt;
  final DateTime closesAt;
  final int durationSeconds;
  final int negativeMarkNumerator;
  final int negativeMarkDenominator;
  final bool practiceEnabled;
  final int practiceAttemptLimit;

  Map<String, dynamic> toJson() => _$ApiUpsertExamRequestToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, createFactory: false)
final class ApiAnswerKeyRequest {
  const ApiAnswerKeyRequest({required this.answers});

  final Map<String, int> answers;

  Map<String, dynamic> toJson() => _$ApiAnswerKeyRequestToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiExamListResponse {
  const ApiExamListResponse({required this.items});

  factory ApiExamListResponse.fromJson(Map<String, dynamic> json) =>
      _$ApiExamListResponseFromJson(json);

  final List<ApiExam> items;
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiBookletUploadResponse {
  const ApiBookletUploadResponse({required this.fileId});

  factory ApiBookletUploadResponse.fromJson(Map<String, dynamic> json) =>
      _$ApiBookletUploadResponseFromJson(json);

  final String fileId;
}
