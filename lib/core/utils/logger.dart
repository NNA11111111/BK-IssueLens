import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../locators/di/getit_utils.dart';

@module
abstract class LoggerModule {
  @singleton
  Talker talker() => TalkerFlutter.init(
        settings: TalkerSettings(
          useConsoleLogs: kDebugMode,
          colors: {
            TalkerLogType.debug.key: AnsiPen()..green(),
            TalkerLogType.warning.key: AnsiPen()..yellow(bold: true),
            TalkerLogType.error.key: AnsiPen()..red(bold: true)
          },
        ),
      );
}

final logger = _Logger(getIt<Talker>());

class _Logger {
  final Talker talker;
  _Logger(this.talker);

  void d(
    dynamic msg, {
    Object? exception,
    StackTrace? stackTrace,
  }) =>
      talker.debug(msg, exception, stackTrace);

  void i(
    dynamic msg, {
    Object? exception,
    StackTrace? stackTrace,
  }) =>
      talker.info(msg, exception, stackTrace);

  void w(
    dynamic msg, {
    Object? exception,
    StackTrace? stackTrace,
  }) =>
      talker.warning(msg, exception, stackTrace);

  void e(
    dynamic msg, {
    Object? exception,
    StackTrace? stackTrace,
  }) =>
      talker.error(msg, exception, stackTrace);
}
