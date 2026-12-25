import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rvc_mobile_application/core/locators/locator.dart';
import 'package:rvc_mobile_application/core/services/api_service/api_client.dart';
import 'package:rvc_mobile_application/data/local/shared_prefs/storage.dart';
import 'package:rvc_mobile_application/modules/technician/cubit/jobs_cubit.dart';
import 'package:rvc_mobile_application/modules/ticket/models/photo_draft.dart';
import 'package:rvc_mobile_application/modules/ticket/models/ticket_model.dart';
import 'package:rvc_mobile_application/modules/ticket/models/ticket_text.dart';

import 'support/test_app.dart';

void main() {
  late Directory folder;

  setUpAll(() async {
    await setUpTestApp();
    folder = await Directory.systemTemp.createTemp('jobs');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => folder.path,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('PonnamKarthik/fluttertoast'),
      (_) async => true,
    );
    await photoService.setup();
  });
  tearDownAll(() => folder.delete(recursive: true));

  const code = 'B305-0144';
  TicketModel job() => jobsCubit.state.job(code)!;

  setUp(() async {
    api.reset();
    await authRepository.login(techEmail, techPassword);
    await jobsCubit.open();
  });

  test('đăng nhập sai thì không giữ phiên', () async {
    await authRepository.logout();
    await expectLater(
      authRepository.login(techEmail, 'sai'),
      throwsA(isA<ApiException>()),
    );
    expect(Storage.isLoggedIn, isFalse);
    expect(await Storage.getAccessToken(), isNull);
  });

  test('nhận, tạm dừng, sửa tiếp, đóng phiếu', () async {
    expect(jobsCubit.team, 'Điện');
    expect(job().place, 'Khu B, tầng 3');

    await jobsCubit.start(code);
    expect(jobsCubit.state.tab, JobTab.doing);
    await jobsCubit.pause(code, 'thiếu vật tư');
    expect(job().roomStatusLabel, 'Tạm dừng: thiếu vật tư');
    await jobsCubit.start(code);
    expect(job().pauseReason, isNull);

    final file = photoService.file('sau.jpg')..writeAsBytesSync([1, 2, 3]);
    final done = await jobsCubit.finish(
      code,
      photo: const PhotoDraft(
        base: 'sau.jpg',
        result: 'sau.jpg',
        width: 3,
        height: 4,
      ),
      usedParts: {'Bóng tuýp 1,2 m': 2, 'Chấn lưu': 0},
      note: '  xong ',
    );
    expect(done, isTrue);
    expect(job().status, TicketStatus.done);
    expect(job().usedPartsLabel, '2 bóng tuýp 1,2 m');
    expect(job().closeNote, 'xong');
    expect(job().afterPhoto, '/tickets/$code/after-photo');
    expect(file.existsSync(), isFalse);
  });

  test('mất mạng lúc đóng phiếu thì giữ ảnh để thử lại', () async {
    await jobsCubit.start(code);
    final file = photoService.file('giu.jpg')..writeAsBytesSync([1]);
    api.online = false;
    final done = await jobsCubit.finish(
      code,
      photo: const PhotoDraft(
        base: 'giu.jpg',
        result: 'giu.jpg',
        width: 3,
        height: 4,
      ),
      usedParts: const {},
      note: '',
    );
    expect(done, isFalse);
    expect(file.existsSync(), isTrue);
    expect(job().status, TicketStatus.doing);
  });

  test('phiếu đã đổi ở nơi khác thì tải lại danh sách', () async {
    api.ticket(code)['status'] = 'doing';
    await jobsCubit.start(code);
    expect(job().status, TicketStatus.doing);

    api.ticket(code)['team'] = 'Điện lạnh';
    await jobsCubit.refresh();
    expect(jobsCubit.state.job(code), isNull);
  });
}
