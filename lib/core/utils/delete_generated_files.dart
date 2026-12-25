import 'dart:io';

void _debugPrint(String message) {
  print(message);
}

const List<String> generatedExtensions = [
  '.g.dart',
  '.freezed.dart',
  '.mocks.dart',
  '.gr.dart',
  '.config.dart',
];

String getLibFolderPath() {
  final currentDir = Directory.current;
  return '${currentDir.path}${Platform.pathSeparator}lib';
}

Future<void> deleteGeneratedFiles(String folderPath) async {
  final directory = Directory(folderPath);

  if (!await directory.exists()) {
    _debugPrint('Thư mục không tồn tại: $folderPath');
    return;
  }

  await for (final entity in directory.list(recursive: true)) {
    if (entity is File) {
      final fileName = entity.path.split(Platform.pathSeparator).last;

      if (generatedExtensions.any((ext) => fileName.endsWith(ext))) {
        try {
          await entity.delete();
          _debugPrint('Deleted: ${entity.path}');
        } catch (e) {
          _debugPrint('Error deleting ${entity.path}: $e');
        }
      }
    }
  }
}

Future<void> main() async {
  _debugPrint('Bắt đầu xóa các file generated...');
  final libFolderPath = getLibFolderPath();
  _debugPrint('Đường dẫn thư mục lib: $libFolderPath');
  await deleteGeneratedFiles(libFolderPath);
  _debugPrint('Hoàn thành!');
}
