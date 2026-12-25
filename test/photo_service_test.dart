import 'dart:io';
import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:rvc_mobile_application/core/locators/di/getit_utils.dart';
import 'package:rvc_mobile_application/core/services/photo/photo_service.dart';
import 'package:talker_flutter/talker_flutter.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  getIt.registerSingleton(Talker());

  test('ảnh chụp 12 MP nhiều chi tiết được thu còn dưới 1 MB', () async {
    final folder = await Directory.systemTemp.createTemp('photo_test');
    addTearDown(() => folder.delete(recursive: true));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (_) async => folder.path,
        );
    final random = Random(1);
    final capture = img.Image(width: 4000, height: 3000);
    for (final pixel in capture) {
      final light = (pixel.x ~/ 40 + pixel.y ~/ 40).isEven ? 60 : 180;
      final noise = random.nextInt(60);
      pixel.setRgb(light + noise, light + noise ~/ 2, light);
    }
    final raw = File('${folder.path}/raw.jpg')
      ..writeAsBytesSync(img.encodeJpg(capture));

    final photos = PhotoService();
    await photos.setup();
    final draft = await photos.importCapture(raw.path);
    final masked = await photos.maskCells(draft, [0, 1, 7]);

    for (final name in [draft.result, masked.result]) {
      final bytes = photos.file(name).readAsBytesSync();
      final sent = img.decodeJpg(bytes)!;
      expect(bytes.length, lessThan(1000 * 1000));
      expect((sent.width, sent.height), (1280, 960));
    }
    final corner = img
        .decodeJpg(photos.file(masked.result).readAsBytesSync())!
        .getPixel(50, 50);
    expect(corner.r, closeTo(0x33, 4));
    expect(corner.g, closeTo(0x42, 4));
    expect(corner.b, closeTo(0x4F, 4));
    expect(raw.existsSync(), isFalse);
  });
}
