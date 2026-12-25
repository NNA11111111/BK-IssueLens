import 'package:dio/dio.dart';

import 'package:injectable/injectable.dart';
import 'package:retrofit/retrofit.dart';
import '../../../common/constants/api_constants.dart';
import '../models/request/signup_request.dart';
import '../models/response/base_response.dart';

part 'auth_service.g.dart';

@RestApi()
@injectable
abstract class AuthService {
  @factoryMethod
  factory AuthService(@Named('baseDioClient') Dio dio) = _AuthService;

  @POST(APIConstants.pathSignUp)
  Future<BaseResponse> signup(@Body() SignUpRequest request);
}
