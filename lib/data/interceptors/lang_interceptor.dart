import 'dart:ui';

import 'package:dio/dio.dart';

import '../../../../../../common/extensions/locale_x.dart';
import '../../../core/language/lang_repository_interface.dart';

class LangInterceptor extends QueuedInterceptorsWrapper {
  final ILangRepository _repository;

  LangInterceptor(this._repository);

  @override
  Future onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    options.queryParameters = update(
      data: options.queryParameters,
      update: _extras(),
    );
    return super.onRequest(options, handler);
  }

  Map<String, dynamic> _extras() {
    Locale locale = _repository.getLocale();
    return {
      'lang': _prepareLangForApi(locale)
    };
  }

  String _prepareLangForApi(Locale locale) {
    return locale.apiKey;
  }

  Map<String, dynamic> update({
    required Map<String, dynamic> data,
    required Map<String, dynamic>? update,
  }) {
    if (update == null) return data;
    update.forEach((key, value) {
      data[key] = value;
    });
    return data;
  }
}
