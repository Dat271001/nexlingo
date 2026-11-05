import 'package:dio/dio.dart';
import 'package:nexlingo/features/profile/data/image_upload_response.dart';
import 'package:retrofit/retrofit.dart';

part 'profile_image_api.g.dart';

@RestApi()
abstract class ProfileImageApi {
  factory ProfileImageApi(Dio dio, {String? baseUrl}) = _ProfileImageApi;

  @POST('/api/v1/upload-image')
  @MultiPart()
  Future<ImageUploadResponse> uploadImage(
    @Part(name: 'file') MultipartFile file,
    @Extras() Map<String, dynamic> extras,
  );
}
