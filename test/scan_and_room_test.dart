import 'package:flutter_test/flutter_test.dart';
import 'package:rvc_mobile_application/core/locators/locator.dart';
import 'package:rvc_mobile_application/modules/home/cubit/home_cubit.dart';
import 'package:rvc_mobile_application/modules/room/repositories/room_repository.dart';
import 'package:rvc_mobile_application/modules/scan/cubit/scan_cubit.dart';

import 'support/test_app.dart';

void main() {
  setUpAll(setUpTestApp);
  setUp(api.reset);

  test('chỉ nhận mã QR của BK-IssueLens', () {
    const host = 'https://bk-issuelens.example';
    expect(RoomRepository.codeFromQr('$host/r/E201'), 'E201');
    for (final bad in [
      '$host/r/E201/x',
      '$host/p/E201',
      'http://bk-issuelens.example/r/E201',
      'https://bk-issuelens.example.evil.test/r/E201',
      'E201',
      '',
      '::::',
    ]) {
      expect(RoomRepository.codeFromQr(bad), isNull, reason: bad);
    }
  });

  test('quyền camera: từ chối, vẫn từ chối, rồi bật trong cài đặt', () async {
    var granted = false;
    final cubit = ScanCubit(roomRepository)
      ..hasPermission = (() async => granted)
      ..askPermission = () async => granted;
    await cubit.init();
    expect(cubit.state, const ScanState.askPermission());
    expect(await cubit.openCamera(), isFalse);
    expect(cubit.state, const ScanState.blocked());
    await cubit.recheck();
    expect(cubit.state, const ScanState.blocked());
    granted = true;
    await cubit.recheck();
    expect(cubit.state, const ScanState.scanning());
  });

  test('quét sai rồi quét lại; đã thấy phòng thì bỏ qua mã sau', () async {
    final cubit = ScanCubit(roomRepository)..hasPermission = () async => true;
    await cubit.init();
    await cubit.onCodes(['https://vi.du/khac']);
    expect(cubit.state, const ScanState.wrongCode());
    cubit.scanAgain();
    await cubit.onCodes(['https://bk-issuelens.example/r/E999']);
    expect(cubit.state, const ScanState.wrongCode());
    cubit.scanAgain();
    final scanned = cubit.onCodes([
      'https://vi.du/khac',
      'https://bk-issuelens.example/r/F108',
    ]);
    await cubit.onCodes(['https://bk-issuelens.example/r/E201']);
    await scanned;
    final found = cubit.state as ScanFound;
    expect(found.code, 'F108');
    expect(found.room?.description, 'Khu F, tầng 1, phòng lý thuyết');
  });

  test('quét khi mất mạng vẫn nhận ra mã phòng', () async {
    final cubit = ScanCubit(roomRepository)..hasPermission = () async => true;
    await cubit.init();
    api.online = false;
    await cubit.onCodes(['https://bk-issuelens.example/r/C204']);
    expect(cubit.state, const ScanState.found('C204'));
  });

  test('tìm phòng bằng tay', () async {
    final cubit = HomeCubit(roomRepository);
    await cubit.search('e-2');
    expect(cubit.state, const HomeState());
    await cubit.search(' e 201 ');
    expect(cubit.state.room?.code, 'E201');
    await cubit.search('Z999');
    expect(cubit.state.problem, contains('Chưa có phòng này'));
    await cubit.search('Z9', submitted: true);
    expect(cubit.state.problem, contains('Chưa có phòng này'));
    api.online = false;
    await cubit.search('B305');
    expect(cubit.state.problem, contains('mất mạng'));
  });
}
