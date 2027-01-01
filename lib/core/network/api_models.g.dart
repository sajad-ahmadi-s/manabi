// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'api_models.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ApiAccount _$ApiAccountFromJson(Map<String, dynamic> json) => ApiAccount(
  id: json['id'] as String,
  email: json['email'] as String,
  displayName: json['display_name'] as String,
  role: $enumDecode(_$ApiAccountRoleEnumMap, json['role']),
);

const _$ApiAccountRoleEnumMap = {
  ApiAccountRole.organizer: 'organizer',
  ApiAccountRole.student: 'student',
};

ApiSession _$ApiSessionFromJson(Map<String, dynamic> json) => ApiSession(
  account: ApiAccount.fromJson(json['account'] as Map<String, dynamic>),
  accessToken: json['access_token'] as String,
  expiresAt: DateTime.parse(json['expires_at'] as String),
  refreshToken: json['refresh_token'] as String?,
);

Map<String, dynamic> _$ApiRegisterRequestToJson(ApiRegisterRequest instance) =>
    <String, dynamic>{
      'email': instance.email,
      'password': instance.password,
      'display_name': instance.displayName,
      'role': _$ApiAccountRoleEnumMap[instance.role]!,
    };

Map<String, dynamic> _$ApiLoginRequestToJson(ApiLoginRequest instance) =>
    <String, dynamic>{'email': instance.email, 'password': instance.password};

Map<String, dynamic> _$ApiRefreshRequestToJson(ApiRefreshRequest instance) =>
    <String, dynamic>{'refresh_token': ?instance.refreshToken};

Map<String, dynamic> _$ApiChangePasswordRequestToJson(
  ApiChangePasswordRequest instance,
) => <String, dynamic>{
  'current_password': instance.currentPassword,
  'new_password': instance.newPassword,
};

Map<String, dynamic> _$ApiPasswordResetRequestToJson(
  ApiPasswordResetRequest instance,
) => <String, dynamic>{'email': instance.email};

Map<String, dynamic> _$ApiPasswordResetConfirmRequestToJson(
  ApiPasswordResetConfirmRequest instance,
) => <String, dynamic>{
  'token': instance.token,
  'new_password': instance.newPassword,
};

Map<String, dynamic> _$ApiUpdateProfileRequestToJson(
  ApiUpdateProfileRequest instance,
) => <String, dynamic>{'display_name': instance.displayName};

ApiExam _$ApiExamFromJson(Map<String, dynamic> json) => ApiExam(
  id: json['id'] as String,
  publicSlug: json['public_slug'] as String,
  title: json['title'] as String,
  type: $enumDecode(_$ApiExamTypeEnumMap, json['type']),
  lifecycle: json['lifecycle'] as String,
  questionCount: (json['question_count'] as num).toInt(),
  opensAt: DateTime.parse(json['opens_at'] as String),
  closesAt: DateTime.parse(json['closes_at'] as String),
  durationSeconds: (json['duration_seconds'] as num).toInt(),
  negativeMarkNumerator: (json['negative_mark_numerator'] as num).toInt(),
  negativeMarkDenominator: (json['negative_mark_denominator'] as num).toInt(),
  practiceEnabled: json['practice_enabled'] as bool,
  practiceAttemptLimit: (json['practice_attempt_limit'] as num).toInt(),
  createdAt: DateTime.parse(json['created_at'] as String),
  bookletFileId: json['booklet_file_id'] as String?,
  archivedAt: json['archived_at'] == null
      ? null
      : DateTime.parse(json['archived_at'] as String),
);

const _$ApiExamTypeEnumMap = {
  ApiExamType.multipleChoice: 'multiple_choice',
  ApiExamType.descriptive: 'descriptive',
};

Map<String, dynamic> _$ApiUpsertExamRequestToJson(
  ApiUpsertExamRequest instance,
) => <String, dynamic>{
  'title': instance.title,
  'type': _$ApiExamTypeEnumMap[instance.type]!,
  'question_count': instance.questionCount,
  'opens_at': instance.opensAt.toIso8601String(),
  'closes_at': instance.closesAt.toIso8601String(),
  'duration_seconds': instance.durationSeconds,
  'negative_mark_numerator': instance.negativeMarkNumerator,
  'negative_mark_denominator': instance.negativeMarkDenominator,
  'practice_enabled': instance.practiceEnabled,
  'practice_attempt_limit': instance.practiceAttemptLimit,
};

Map<String, dynamic> _$ApiAnswerKeyRequestToJson(
  ApiAnswerKeyRequest instance,
) => <String, dynamic>{'answers': instance.answers};

ApiAnswerKeyResponse _$ApiAnswerKeyResponseFromJson(
  Map<String, dynamic> json,
) => ApiAnswerKeyResponse(
  answers: Map<String, int>.from(json['answers'] as Map),
);

ApiExamListResponse _$ApiExamListResponseFromJson(Map<String, dynamic> json) =>
    ApiExamListResponse(
      items: (json['items'] as List<dynamic>)
          .map((e) => ApiExam.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

ApiBookletUploadResponse _$ApiBookletUploadResponseFromJson(
  Map<String, dynamic> json,
) => ApiBookletUploadResponse(fileId: json['file_id'] as String);

ApiSubscriptionSummary _$ApiSubscriptionSummaryFromJson(
  Map<String, dynamic> json,
) => ApiSubscriptionSummary(
  status: json['status'] as String,
  periodStartsAt: DateTime.parse(json['period_starts_at'] as String),
  periodEndsAt: DateTime.parse(json['period_ends_at'] as String),
  activeExamLimit: (json['active_exam_limit'] as num).toInt(),
  mainParticipantLimit: (json['main_participant_limit'] as num).toInt(),
  publicationLimit: (json['publication_limit'] as num).toInt(),
  storageLimitBytes: (json['storage_limit_bytes'] as num).toInt(),
  activeExams: (json['active_exams'] as num).toInt(),
  mainParticipants: (json['main_participants'] as num).toInt(),
  publications: (json['publications'] as num).toInt(),
  storageBytes: (json['storage_bytes'] as num).toInt(),
);

ApiParticipantExam _$ApiParticipantExamFromJson(Map<String, dynamic> json) =>
    ApiParticipantExam(
      id: json['id'] as String,
      publicSlug: json['public_slug'] as String,
      title: json['title'] as String,
      questionCount: (json['question_count'] as num).toInt(),
      durationSeconds: (json['duration_seconds'] as num).toInt(),
      type: $enumDecode(_$ApiExamTypeEnumMap, json['type']),
      practiceEnabled: json['practice_enabled'] as bool,
      practiceAttemptLimit: (json['practice_attempt_limit'] as num).toInt(),
    );

ApiDescriptiveImage _$ApiDescriptiveImageFromJson(Map<String, dynamic> json) =>
    ApiDescriptiveImage(
      id: json['id'] as String,
      position: (json['position'] as num).toInt(),
      originalName: json['original_name'] as String,
      mediaType: json['media_type'] as String,
      byteSize: (json['byte_size'] as num).toInt(),
      frozenAt: json['frozen_at'] == null
          ? null
          : DateTime.parse(json['frozen_at'] as String),
    );

ApiDescriptiveAttempt _$ApiDescriptiveAttemptFromJson(
  Map<String, dynamic> json,
) => ApiDescriptiveAttempt(
  id: json['id'] as String,
  examId: json['exam_id'] as String,
  studentId: json['student_id'] as String,
  studentDisplayName: json['student_display_name'] as String,
  status: json['status'] as String,
  deadlineAt: DateTime.parse(json['deadline_at'] as String),
  images: (json['images'] as List<dynamic>)
      .map((e) => ApiDescriptiveImage.fromJson(e as Map<String, dynamic>))
      .toList(),
  submittedAt: json['submitted_at'] == null
      ? null
      : DateTime.parse(json['submitted_at'] as String),
  score: json['score'] as String?,
  feedback: json['feedback'] as String?,
);

ApiDescriptiveAttemptListResponse _$ApiDescriptiveAttemptListResponseFromJson(
  Map<String, dynamic> json,
) => ApiDescriptiveAttemptListResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => ApiDescriptiveAttempt.fromJson(e as Map<String, dynamic>))
      .toList(),
);

ApiDescriptiveImageListResponse _$ApiDescriptiveImageListResponseFromJson(
  Map<String, dynamic> json,
) => ApiDescriptiveImageListResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => ApiDescriptiveImage.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ApiDescriptiveMarkRequestToJson(
  ApiDescriptiveMarkRequest instance,
) => <String, dynamic>{'score': instance.score, 'feedback': instance.feedback};

ApiAttempt _$ApiAttemptFromJson(Map<String, dynamic> json) => ApiAttempt(
  id: json['id'] as String,
  examId: json['exam_id'] as String,
  status: json['status'] as String,
  deadlineAt: DateTime.parse(json['deadline_at'] as String),
  serverTime: json['server_time'] == null
      ? null
      : DateTime.parse(json['server_time'] as String),
  answerRevision: (json['answer_revision'] as num).toInt(),
  answers: Map<String, int>.from(json['answers'] as Map),
);

ApiStudentAttemptSummary _$ApiStudentAttemptSummaryFromJson(
  Map<String, dynamic> json,
) => ApiStudentAttemptSummary(
  id: json['id'] as String,
  examId: json['exam_id'] as String,
  examTitle: json['exam_title'] as String,
  publicSlug: json['public_slug'] as String,
  examType: $enumDecode(_$ApiExamTypeEnumMap, json['exam_type']),
  status: json['status'] as String,
  startedAt: DateTime.parse(json['started_at'] as String),
  deadlineAt: DateTime.parse(json['deadline_at'] as String),
  opensAt: DateTime.parse(json['opens_at'] as String),
  closesAt: DateTime.parse(json['closes_at'] as String),
  questionCount: (json['question_count'] as num).toInt(),
  resultReleased: json['result_released'] as bool,
  submittedAt: json['submitted_at'] == null
      ? null
      : DateTime.parse(json['submitted_at'] as String),
);

ApiStudentAttemptListResponse _$ApiStudentAttemptListResponseFromJson(
  Map<String, dynamic> json,
) => ApiStudentAttemptListResponse(
  items: (json['items'] as List<dynamic>)
      .map((e) => ApiStudentAttemptSummary.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$ApiAttemptAnswerRequestToJson(
  ApiAttemptAnswerRequest instance,
) => <String, dynamic>{
  'selected_option': instance.selectedOption,
  'expected_revision': instance.expectedRevision,
};

ApiAttemptResult _$ApiAttemptResultFromJson(Map<String, dynamic> json) =>
    ApiAttemptResult(
      attemptId: json['attempt_id'] as String,
      studentId: json['student_id'] as String,
      studentDisplayName: json['student_display_name'] as String,
      score: json['score'] as String,
      maxScore: json['max_score'] as String,
      percentage: json['percentage'] as String,
      correctCount: (json['correct_count'] as num).toInt(),
      wrongCount: (json['wrong_count'] as num).toInt(),
      unansweredCount: (json['unanswered_count'] as num).toInt(),
      rank: (json['rank'] as num).toInt(),
    );

ApiExamResults _$ApiExamResultsFromJson(Map<String, dynamic> json) =>
    ApiExamResults(
      examId: json['exam_id'] as String,
      examTitle: json['exam_title'] as String,
      released: json['released'] as bool,
      attempts: (json['attempts'] as List<dynamic>)
          .map((e) => ApiAttemptResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      finalizedAt: json['finalized_at'] == null
          ? null
          : DateTime.parse(json['finalized_at'] as String),
    );

ApiStudentResult _$ApiStudentResultFromJson(Map<String, dynamic> json) =>
    ApiStudentResult(
      examId: json['exam_id'] as String,
      examTitle: json['exam_title'] as String,
      finalizedAt: DateTime.parse(json['finalized_at'] as String),
      attemptId: json['attempt_id'] as String,
      studentId: json['student_id'] as String,
      studentDisplayName: json['student_display_name'] as String,
      score: json['score'] as String,
      maxScore: json['max_score'] as String,
      percentage: json['percentage'] as String,
      correctCount: (json['correct_count'] as num).toInt(),
      wrongCount: (json['wrong_count'] as num).toInt(),
      unansweredCount: (json['unanswered_count'] as num).toInt(),
      rank: (json['rank'] as num).toInt(),
    );
