import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import 'api_models.dart';

part 'azmoon_saz_api.g.dart';

@RestApi()
abstract class AzmoonSazApi {
  factory AzmoonSazApi(Dio dio, {String? baseUrl}) = _AzmoonSazApi;

  @POST('/v1/auth/register')
  Future<ApiSession> register(@Body() ApiRegisterRequest request);

  @POST('/v1/auth/login')
  Future<ApiSession> login(@Body() ApiLoginRequest request);

  @POST('/v1/auth/refresh')
  Future<ApiSession> refresh(@Body() ApiRefreshRequest request);

  @POST('/v1/auth/logout')
  Future<void> logout(@Body() ApiRefreshRequest request);

  @GET('/v1/me')
  Future<ApiAccount> me();

  @GET('/v1/exams')
  Future<ApiExamListResponse> listExams(
    @Query('include_archived') bool includeArchived,
  );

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

  @POST('/v1/exams/{examId}/booklet')
  @MultiPart()
  Future<ApiBookletUploadResponse> uploadBooklet(
    @Path('examId') String examId,
    @Part(name: 'booklet') MultipartFile booklet,
  );

  @POST('/v1/exams/{examId}/publish')
  Future<ApiExam> publishExam(@Path('examId') String examId);
}
