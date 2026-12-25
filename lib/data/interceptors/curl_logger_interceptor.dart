import 'package:dio/dio.dart';

import '../../core/locators/locator.dart';

class CurlLoggerInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final curlCommand = _generateCurlCommand(options);
    talker.info(
      '━━━━━━━ cURL Command ━━━━━━━\n$curlCommand\n━━━━━━━━━━━━━━━━━━━━━━━━━━━━',
    );
    super.onRequest(options, handler);
  }

  String _generateCurlCommand(RequestOptions options) {
    final buffer = StringBuffer();
    buffer.write('curl -X ${options.method}');

    options.headers.forEach((key, value) {
      buffer.write(' -H "$key: $value"');
    });

    final uri = options.uri;
    buffer.write(' "${uri.toString()}"');

    if (options.data != null) {
      if (options.data is FormData) {
        final formData = options.data as FormData;

        for (final field in formData.fields) {
          buffer.write(' -F "${field.key}=${field.value}"');
        }

        for (final file in formData.files) {
          final multipartFile = file.value;
          buffer.write(
            ' -F "${file.key}=@${multipartFile.filename ?? 'file'}"',
          );
        }
      } else if (options.data is Map) {
        buffer.write(' -d \'${options.data}\'');
      } else {
        buffer.write(' -d \'${options.data.toString()}\'');
      }
    }

    return buffer.toString();
  }
}
