import 'dart:io';
import 'dart:ui' as ui;

import 'package:google_mlkit_face_detection/google_mlkit_face_detection.dart';
import 'package:injectable/injectable.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../modules/ticket/models/photo_draft.dart';
import '../../utils/logger.dart';

/// Kho ảnh của app. Mọi việc che ảnh làm ngay trên máy, ảnh gốc bị xoá sau khi
/// che mặt.
@lazySingleton
class PhotoService {
  static const _maxSide = 1280;

  Directory? _dir;

  /// Gọi một lần khi mở app để [file] dùng được đồng bộ.
  Future<void> setup() async {
    final docs = await getApplicationDocumentsDirectory();
    _dir = await Directory(p.join(docs.path, 'photos')).create(recursive: true);
  }

  /// Chỉ lưu tên file vì đường dẫn thư mục app trên iOS đổi sau mỗi lần cập
  /// nhật.
  File file(String name) => File(p.join(_dir!.path, name));

  /// Che mặt trong ảnh vừa chụp, lưu vào kho rồi xoá ảnh gốc.
  Future<PhotoDraft> importCapture(String rawPath) async {
    final raw = File(rawPath);
    final temp = file('${const Uuid().v4()}.tmp.png');
    try {
      // Mã hoá lại để ảnh đúng chiều và không còn thông tin EXIF (vị trí, máy).
      final image = await _decode(raw);
      await _write(temp, image);

      List<ui.Rect>? faces;
      try {
        faces = await _findFaces(temp.path);
      } catch (error) {
        logger.e('Face detection failed: $error');
      }

      final masked = faces == null || faces.isEmpty
          ? image
          : await _pixelate(image, faces);
      final name = '${const Uuid().v4()}.png';
      await _write(file(name), masked);

      final draft = PhotoDraft(
        base: name,
        result: name,
        width: image.width,
        height: image.height,
        faces: faces?.length ?? 0,
        faceCheckFailed: faces == null,
      );
      if (!identical(masked, image)) masked.dispose();
      image.dispose();
      return draft;
    } finally {
      await _deleteFile(temp);
      await _deleteFile(raw);
    }
  }

  /// Tô kín các ô [cells] lên ảnh đã che mặt.
  Future<PhotoDraft> maskCells(PhotoDraft draft, List<int> cells) async {
    if (draft.result != draft.base) await delete(draft.result);
    if (cells.isEmpty) return draft.copyWith(result: draft.base, cells: []);

    final image = await _decode(file(draft.base));
    final w = image.width / PhotoDraft.columns;
    final h = image.height / draft.rows;
    final masked = await _draw(image.width, image.height, (canvas) {
      canvas.drawImage(image, ui.Offset.zero, ui.Paint());
      final paint = ui.Paint()
        ..color = ColorName.maskCell
        ..isAntiAlias = false;
      for (final cell in cells) {
        final column = cell % PhotoDraft.columns;
        final row = cell ~/ PhotoDraft.columns;
        canvas.drawRect(
          ui.Rect.fromLTRB(
            (column * w).floorToDouble(),
            (row * h).floorToDouble(),
            ((column + 1) * w).ceilToDouble(),
            ((row + 1) * h).ceilToDouble(),
          ),
          paint,
        );
      }
    });
    final name = '${const Uuid().v4()}.png';
    await _write(file(name), masked);
    image.dispose();
    masked.dispose();
    return draft.copyWith(result: name, cells: [...cells]..sort());
  }

  /// Xoá mọi file của ảnh nháp.
  Future<void> discard(PhotoDraft draft) async {
    await delete(draft.base);
    if (draft.result != draft.base) await delete(draft.result);
  }

  /// Ảnh đã gửi thì chỉ giữ bản cuối, xoá bản chưa có các ô che thêm.
  Future<void> keepResultOnly(PhotoDraft draft) async {
    if (draft.result != draft.base) await delete(draft.base);
  }

  Future<void> delete(String name) => _deleteFile(file(name));

  Future<void> _deleteFile(File f) async {
    if (await f.exists()) await f.delete();
  }

  Future<ui.Image> _decode(File source) async {
    final buffer = await ui.ImmutableBuffer.fromUint8List(
      await source.readAsBytes(),
    );
    final codec = await ui.instantiateImageCodecWithSize(
      buffer,
      getTargetSize: (w, h) {
        if (w <= _maxSide && h <= _maxSide) return const ui.TargetImageSize();
        return w > h
            ? const ui.TargetImageSize(width: _maxSide)
            : const ui.TargetImageSize(height: _maxSide);
      },
    );
    try {
      return (await codec.getNextFrame()).image;
    } finally {
      codec.dispose();
    }
  }

  Future<void> _write(File target, ui.Image image) async {
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    await target.writeAsBytes(data!.buffer.asUint8List(), flush: true);
  }

  Future<List<ui.Rect>> _findFaces(String path) async {
    final detector = FaceDetector(
      options: FaceDetectorOptions(
        performanceMode: FaceDetectorMode.accurate,
        minFaceSize: 0.05,
      ),
    );
    try {
      final faces = await detector.processImage(InputImage.fromFilePath(path));
      return faces.map((f) => f.boundingBox).toList();
    } finally {
      await detector.close();
    }
  }

  /// Thay mỗi khuôn mặt bằng lưới 4x4 màu trung bình.
  Future<ui.Image> _pixelate(ui.Image image, List<ui.Rect> faces) async {
    const blocks = 4;
    const small = ui.Rect.fromLTWH(0, 0, blocks * 1.0, blocks * 1.0);
    final bounds = ui.Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );

    final mosaics = <(ui.Rect, ui.Image)>[];
    for (final face in faces) {
      // Nới khung để che cả tóc và tai.
      final area = ui.Rect.fromCenter(
        center: face.center,
        width: face.width * 1.35,
        height: face.height * 1.45,
      ).intersect(bounds);
      if (area.isEmpty) continue;
      final tiny = await _draw(blocks, blocks, (canvas) {
        canvas.drawImageRect(
          image,
          area,
          small,
          ui.Paint()..filterQuality = ui.FilterQuality.medium,
        );
      });
      mosaics.add((area, tiny));
    }

    final result = await _draw(image.width, image.height, (canvas) {
      canvas.drawImage(image, ui.Offset.zero, ui.Paint());
      for (final (area, tiny) in mosaics) {
        canvas.drawImageRect(
          tiny,
          small,
          area,
          ui.Paint()..filterQuality = ui.FilterQuality.none,
        );
      }
    });
    for (final (_, tiny) in mosaics) {
      tiny.dispose();
    }
    return result;
  }

  Future<ui.Image> _draw(
    int width,
    int height,
    void Function(ui.Canvas canvas) paint,
  ) async {
    final recorder = ui.PictureRecorder();
    paint(ui.Canvas(recorder));
    final picture = recorder.endRecording();
    try {
      return await picture.toImage(width, height);
    } finally {
      picture.dispose();
    }
  }
}
