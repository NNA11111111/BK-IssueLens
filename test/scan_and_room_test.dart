import 'package:flutter_test/flutter_test.dart';
import 'package:rvc_mobile_application/modules/home/cubit/home_cubit.dart';
import 'package:rvc_mobile_application/modules/room/repositories/room_repository.dart';
import 'package:rvc_mobile_application/modules/scan/cubit/scan_cubit.dart';

void main() {
  final rooms = RoomRepository();

  test('chỉ nhận mã QR của phòng thí điểm', () {
    const host = 'https://bk-issuelens.example';
    expect(rooms.fromQr('$host/r/E201')?.code, 'E201');
    for (final bad in [
      '$host/r/poster-khac',
      '$host/r/E999',
      '$host/r/E201/x',
      '$host/p/E201',
      'http://bk-issuelens.example/r/E201',
      'https://bk-issuelens.example.evil.test/r/E201',
      'E201',
      '',
      '::::',
    ]) {
      expect(rooms.fromQr(bad), isNull, reason: bad);
    }
  });

  test('quyền camera: từ chối, vẫn từ chối, rồi bật trong cài đặt', () async {
    var granted = false;
    final cubit = ScanCubit(rooms)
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
    final cubit = ScanCubit(rooms)..hasPermission = () async => true;
    await cubit.init();
    cubit.onCodes(['https://vi.du/khac']);
    expect(cubit.state, const ScanState.wrongCode());
    cubit.scanAgain();
    cubit.onCodes([
      'https://vi.du/khac',
      'https://bk-issuelens.example/r/F108',
    ]);
    final found = cubit.state;
    expect(found, isA<ScanFound>());
    cubit.onCodes(['https://bk-issuelens.example/r/E201']);
    expect(cubit.state, found);
  });

  test('tìm phòng bằng tay', () {
    final cubit = HomeCubit(rooms)..search('e-2');
    expect(cubit.state, const HomeState());
    cubit.search(' e 201 ');
    expect(cubit.state.room?.code, 'E201');
    cubit.search('Z999');
    expect(cubit.state.notFound, isTrue);
    cubit.search('Z9', submitted: true);
    expect(cubit.state.notFound, isTrue);
  });
}
