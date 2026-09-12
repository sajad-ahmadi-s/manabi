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
    <String, dynamic>{'refresh_token': instance.refreshToken};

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

ApiExamListResponse _$ApiExamListResponseFromJson(Map<String, dynamic> json) =>
    ApiExamListResponse(
      items: (json['items'] as List<dynamic>)
          .map((e) => ApiExam.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

ApiBookletUploadResponse _$ApiBookletUploadResponseFromJson(
  Map<String, dynamic> json,
) => ApiBookletUploadResponse(fileId: json['file_id'] as String);
