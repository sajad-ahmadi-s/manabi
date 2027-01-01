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
  const ApiRefreshRequest({this.refreshToken});

  @JsonKey(includeIfNull: false)
  final String? refreshToken;

  Map<String, dynamic> toJson() => _$ApiRefreshRequestToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, createFactory: false)
final class ApiChangePasswordRequest {
  const ApiChangePasswordRequest({
    required this.currentPassword,
    required this.newPassword,
  });

  final String currentPassword;
  final String newPassword;

  Map<String, dynamic> toJson() => _$ApiChangePasswordRequestToJson(this);
}

@JsonSerializable(createFactory: false)
final class ApiPasswordResetRequest {
  const ApiPasswordResetRequest({required this.email});

  final String email;

  Map<String, dynamic> toJson() => _$ApiPasswordResetRequestToJson(this);
}

@JsonSerializable(createFactory: false)
final class ApiPasswordResetConfirmRequest {
  const ApiPasswordResetConfirmRequest({
    required this.token,
    required this.newPassword,
  });

  final String token;
  @JsonKey(name: 'new_password')
  final String newPassword;

  Map<String, dynamic> toJson() => _$ApiPasswordResetConfirmRequestToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, createFactory: false)
final class ApiUpdateProfileRequest {
  const ApiUpdateProfileRequest({required this.displayName});

  final String displayName;

  Map<String, dynamic> toJson() => _$ApiUpdateProfileRequestToJson(this);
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
final class ApiAnswerKeyResponse {
  const ApiAnswerKeyResponse({required this.answers});

  factory ApiAnswerKeyResponse.fromJson(Map<String, dynamic> json) =>
      _$ApiAnswerKeyResponseFromJson(json);

  final Map<String, int> answers;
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

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiSubscriptionSummary {
  const ApiSubscriptionSummary({
    required this.status,
    required this.periodStartsAt,
    required this.periodEndsAt,
    required this.activeExamLimit,
    required this.mainParticipantLimit,
    required this.publicationLimit,
    required this.storageLimitBytes,
    required this.activeExams,
    required this.mainParticipants,
    required this.publications,
    required this.storageBytes,
  });

  factory ApiSubscriptionSummary.fromJson(Map<String, dynamic> json) =>
      _$ApiSubscriptionSummaryFromJson(json);

  final String status;
  final DateTime periodStartsAt;
  final DateTime periodEndsAt;
  final int activeExamLimit;
  final int mainParticipantLimit;
  final int publicationLimit;
  final int storageLimitBytes;
  final int activeExams;
  final int mainParticipants;
  final int publications;
  final int storageBytes;
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiParticipantExam {
  const ApiParticipantExam({
    required this.id,
    required this.publicSlug,
    required this.title,
    required this.questionCount,
    required this.durationSeconds,
    required this.type,
    required this.practiceEnabled,
    required this.practiceAttemptLimit,
  });

  factory ApiParticipantExam.fromJson(Map<String, dynamic> json) =>
      _$ApiParticipantExamFromJson(json);

  final String id;
  final String publicSlug;
  final String title;
  final int questionCount;
  final int durationSeconds;
  final ApiExamType type;
  final bool practiceEnabled;
  final int practiceAttemptLimit;
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiDescriptiveImage {
  const ApiDescriptiveImage({
    required this.id,
    required this.position,
    required this.originalName,
    required this.mediaType,
    required this.byteSize,
    this.frozenAt,
  });
  factory ApiDescriptiveImage.fromJson(Map<String, dynamic> json) =>
      _$ApiDescriptiveImageFromJson(json);
  final String id;
  final int position;
  final String originalName;
  final String mediaType;
  final int byteSize;
  final DateTime? frozenAt;
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiDescriptiveAttempt {
  const ApiDescriptiveAttempt({
    required this.id,
    required this.examId,
    required this.studentId,
    required this.studentDisplayName,
    required this.status,
    required this.deadlineAt,
    required this.images,
    this.submittedAt,
    this.score,
    this.feedback,
  });
  factory ApiDescriptiveAttempt.fromJson(Map<String, dynamic> json) =>
      _$ApiDescriptiveAttemptFromJson(json);
  final String id;
  final String examId;
  final String studentId;
  final String studentDisplayName;
  final String status;
  final DateTime deadlineAt;
  final DateTime? submittedAt;
  final List<ApiDescriptiveImage> images;
  final String? score;
  final String? feedback;
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiDescriptiveAttemptListResponse {
  const ApiDescriptiveAttemptListResponse({required this.items});
  factory ApiDescriptiveAttemptListResponse.fromJson(
    Map<String, dynamic> json,
  ) => _$ApiDescriptiveAttemptListResponseFromJson(json);
  final List<ApiDescriptiveAttempt> items;
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiDescriptiveImageListResponse {
  const ApiDescriptiveImageListResponse({required this.items});
  factory ApiDescriptiveImageListResponse.fromJson(Map<String, dynamic> json) =>
      _$ApiDescriptiveImageListResponseFromJson(json);
  final List<ApiDescriptiveImage> items;
}

@JsonSerializable(fieldRename: FieldRename.snake, createFactory: false)
final class ApiDescriptiveMarkRequest {
  const ApiDescriptiveMarkRequest({
    required this.score,
    required this.feedback,
  });
  final double? score;
  final String feedback;
  Map<String, dynamic> toJson() => _$ApiDescriptiveMarkRequestToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiAttempt {
  const ApiAttempt({
    required this.id,
    required this.examId,
    required this.status,
    required this.deadlineAt,
    this.serverTime,
    required this.answerRevision,
    required this.answers,
  });

  factory ApiAttempt.fromJson(Map<String, dynamic> json) =>
      _$ApiAttemptFromJson(json);

  final String id;
  final String examId;
  final String status;
  final DateTime deadlineAt;
  final DateTime? serverTime;
  final int answerRevision;
  final Map<String, int> answers;
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiStudentAttemptSummary {
  const ApiStudentAttemptSummary({
    required this.id,
    required this.examId,
    required this.examTitle,
    required this.publicSlug,
    required this.examType,
    required this.status,
    required this.startedAt,
    required this.deadlineAt,
    required this.opensAt,
    required this.closesAt,
    required this.questionCount,
    required this.resultReleased,
    this.submittedAt,
  });

  factory ApiStudentAttemptSummary.fromJson(Map<String, dynamic> json) =>
      _$ApiStudentAttemptSummaryFromJson(json);

  final String id;
  final String examId;
  final String examTitle;
  final String publicSlug;
  final ApiExamType examType;
  final String status;
  final DateTime startedAt;
  final DateTime deadlineAt;
  final DateTime? submittedAt;
  final DateTime opensAt;
  final DateTime closesAt;
  final int questionCount;
  final bool resultReleased;
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiStudentAttemptListResponse {
  const ApiStudentAttemptListResponse({required this.items});

  factory ApiStudentAttemptListResponse.fromJson(Map<String, dynamic> json) =>
      _$ApiStudentAttemptListResponseFromJson(json);

  final List<ApiStudentAttemptSummary> items;
}

@JsonSerializable(fieldRename: FieldRename.snake, createFactory: false)
final class ApiAttemptAnswerRequest {
  const ApiAttemptAnswerRequest({
    required this.selectedOption,
    required this.expectedRevision,
  });

  final int selectedOption;
  final int expectedRevision;

  Map<String, dynamic> toJson() => _$ApiAttemptAnswerRequestToJson(this);
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiAttemptResult {
  const ApiAttemptResult({
    required this.attemptId,
    required this.studentId,
    required this.studentDisplayName,
    required this.score,
    required this.maxScore,
    required this.percentage,
    required this.correctCount,
    required this.wrongCount,
    required this.unansweredCount,
    required this.rank,
  });

  factory ApiAttemptResult.fromJson(Map<String, dynamic> json) =>
      _$ApiAttemptResultFromJson(json);

  final String attemptId;
  final String studentId;
  final String studentDisplayName;
  final String score;
  final String maxScore;
  final String percentage;
  final int correctCount;
  final int wrongCount;
  final int unansweredCount;
  final int rank;
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiExamResults {
  const ApiExamResults({
    required this.examId,
    required this.examTitle,
    required this.released,
    required this.attempts,
    this.finalizedAt,
  });

  factory ApiExamResults.fromJson(Map<String, dynamic> json) =>
      _$ApiExamResultsFromJson(json);

  final String examId;
  final String examTitle;
  final bool released;
  final DateTime? finalizedAt;
  final List<ApiAttemptResult> attempts;
}

@JsonSerializable(fieldRename: FieldRename.snake, createToJson: false)
final class ApiStudentResult {
  const ApiStudentResult({
    required this.examId,
    required this.examTitle,
    required this.finalizedAt,
    required this.attemptId,
    required this.studentId,
    required this.studentDisplayName,
    required this.score,
    required this.maxScore,
    required this.percentage,
    required this.correctCount,
    required this.wrongCount,
    required this.unansweredCount,
    required this.rank,
  });

  factory ApiStudentResult.fromJson(Map<String, dynamic> json) =>
      _$ApiStudentResultFromJson(json);

  final String examId;
  final String examTitle;
  final DateTime finalizedAt;
  final String attemptId;
  final String studentId;
  final String studentDisplayName;
  final String score;
  final String maxScore;
  final String percentage;
  final int correctCount;
  final int wrongCount;
  final int unansweredCount;
  final int rank;
}
