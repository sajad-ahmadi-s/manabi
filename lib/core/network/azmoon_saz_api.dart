import 'package:retrofit/retrofit.dart';
import 'package:dio/dio.dart';

import 'package:manabi/core/network/api_models.dart';

part 'azmoon_saz_api.g.dart';

@RestApi()
abstract class AzmoonSazApi {
  factory AzmoonSazApi(Dio dio, {String? baseUrl}) = _AzmoonSazApi;

  @POST('/v1/auth/register')
  Future<ApiSession> register(@Body() ApiRegisterRequest request);

  @POST('/v1/auth/login')
  Future<ApiSession> login(@Body() ApiLoginRequest request);

  @POST('/v1/auth/password-reset/request')
  Future<void> requestPasswordReset(@Body() ApiPasswordResetRequest request);

  @POST('/v1/auth/password-reset/confirm')
  Future<void> confirmPasswordReset(
    @Body() ApiPasswordResetConfirmRequest request,
  );

  @POST('/v1/auth/refresh')
  Future<ApiSession> refresh(@Body() ApiRefreshRequest request);

  @POST('/v1/auth/logout')
  Future<void> logout(@Body() ApiRefreshRequest request);

  @GET('/v1/me')
  Future<ApiAccount> me();

  @PUT('/v1/me/password')
  Future<void> changePassword(@Body() ApiChangePasswordRequest request);

  @PATCH('/v1/me')
  Future<ApiAccount> updateProfile(@Body() ApiUpdateProfileRequest request);

  @POST('/v1/me/sessions/revoke-all')
  Future<void> revokeAllSessions();

  @GET('/v1/me/subscription')
  Future<ApiSubscriptionSummary> readSubscription();

  @GET('/v1/exams')
  Future<ApiExamListResponse> listExams(
    @Query('include_archived') bool includeArchived,
  );

  @GET('/v1/me/attempts')
  Future<ApiStudentAttemptListResponse> listStudentAttempts();

  @POST('/v1/exams')
  Future<ApiExam> createExam(@Body() ApiUpsertExamRequest request);

  @PATCH('/v1/exams/{examId}')
  Future<ApiExam> updateExam(
    @Path('examId') String examId,
    @Body() ApiUpsertExamRequest request,
  );

  @PUT('/v1/exams/{examId}/answer-key')
  Future<void> replaceAnswerKey(
    @Path('examId') String examId,
    @Body() ApiAnswerKeyRequest request,
  );

  @GET('/v1/exams/{examId}/answer-key')
  Future<ApiAnswerKeyResponse> readAnswerKey(@Path('examId') String examId);

  @POST('/v1/exams/{examId}/booklet')
  @MultiPart()
  Future<ApiBookletUploadResponse> uploadBooklet(
    @Path('examId') String examId,
    @Part(name: 'booklet') MultipartFile booklet,
  );

  @GET('/v1/exams/{examId}/booklet')
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> downloadOrganizerBooklet(@Path('examId') String examId);

  @POST('/v1/exams/{examId}/publish')
  Future<ApiExam> publishExam(@Path('examId') String examId);

  @POST('/v1/exams/{examId}/cancel')
  Future<void> cancelExam(@Path('examId') String examId);

  @POST('/v1/exams/{examId}/archive')
  Future<void> archiveExam(@Path('examId') String examId);

  @GET('/v1/exam-links/{slug}')
  Future<ApiParticipantExam> resolveExamLink(@Path('slug') String slug);

  @POST('/v1/exams/{examId}/attempts/main')
  Future<ApiAttempt> startMainAttempt(
    @Path('examId') String examId,
    @Query('mode') String mode,
  );

  @GET('/v1/attempts/{attemptId}')
  Future<ApiAttempt> getAttempt(@Path('attemptId') String attemptId);

  @GET('/v1/attempts/{attemptId}/booklet')
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> downloadAttemptBooklet(@Path('attemptId') String attemptId);

  @PUT('/v1/attempts/{attemptId}/answers/{questionNumber}')
  Future<ApiAttempt> saveAttemptAnswer(
    @Path('attemptId') String attemptId,
    @Path('questionNumber') int questionNumber,
    @Body() ApiAttemptAnswerRequest request,
  );

  @POST('/v1/attempts/{attemptId}/submit')
  Future<ApiAttempt> submitAttempt(
    @Path('attemptId') String attemptId,
    @Query('expected_revision') int? expectedRevision,
  );

  @GET('/v1/exams/{examId}/results')
  Future<ApiExamResults> getExamResults(@Path('examId') String examId);

  @GET('/v1/exams/{examId}/results/export')
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> downloadExamResults(
    @Path('examId') String examId,
    @Query('format') String? format,
  );

  @POST('/v1/exams/{examId}/results/release')
  Future<ApiExamResults> releaseExamResults(@Path('examId') String examId);

  @GET('/v1/attempts/{attemptId}/result')
  Future<ApiStudentResult> getStudentResult(
    @Path('attemptId') String attemptId,
  );

  @POST('/v1/attempts/{attemptId}/images')
  @MultiPart()
  Future<ApiDescriptiveImage> uploadDescriptiveImage(
    @Path('attemptId') String attemptId,
    @Part(name: 'image') MultipartFile image,
  );

  @DELETE('/v1/attempts/{attemptId}/images/{imageId}')
  Future<void> deleteDescriptiveImage(
    @Path('attemptId') String attemptId,
    @Path('imageId') String imageId,
  );

  @POST('/v1/attempts/{attemptId}/images/finalize')
  Future<ApiDescriptiveAttempt> finalizeDescriptiveAttempt(
    @Path('attemptId') String attemptId,
  );

  @GET('/v1/attempts/{attemptId}/images')
  Future<ApiDescriptiveImageListResponse> listDescriptiveImages(
    @Path('attemptId') String attemptId,
  );

  @GET('/v1/exams/{examId}/descriptive-attempts')
  Future<ApiDescriptiveAttemptListResponse> listDescriptiveAttempts(
    @Path('examId') String examId,
  );

  @GET('/v1/attempts/{attemptId}/images/{imageId}')
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> downloadDescriptiveImage(
    @Path('attemptId') String attemptId,
    @Path('imageId') String imageId,
  );

  @PUT('/v1/attempts/{attemptId}/mark')
  Future<ApiDescriptiveAttempt> markDescriptiveAttempt(
    @Path('attemptId') String attemptId,
    @Body() ApiDescriptiveMarkRequest request,
  );
}
