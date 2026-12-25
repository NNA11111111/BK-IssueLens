import 'package:injectable/injectable.dart';

import '../../../common/constants/constants.dart';
import '../models/room_model.dart';

/// Danh sách phòng thí điểm. Hiện để sẵn trong app, khi có API thì thay ở đây.
@lazySingleton
class RoomRepository {
  static const List<RoomModel> _rooms = [
    RoomModel(code: 'E201', block: 'E', floor: 2),
    RoomModel(code: 'E104', block: 'E', floor: 1),
    RoomModel(code: 'F108', block: 'F', floor: 1),
    RoomModel(code: 'F207', block: 'F', floor: 2),
    RoomModel(code: 'B305', block: 'B', floor: 3),
    RoomModel(code: 'C204', block: 'C', floor: 2),
  ];

  /// Bỏ khoảng trắng, dấu gạch và viết hoa: " e-201 " thành "E201".
  static String normalize(String input) =>
      input.toUpperCase().replaceAll(RegExp('[^A-Z0-9]'), '');

  RoomModel? find(String input) {
    final code = normalize(input);
    for (final room in _rooms) {
      if (room.code == code) return room;
    }
    return null;
  }

  /// Đọc nội dung tem QR ở cửa phòng: `https://{linkHost}/r/{số phòng}`.
  /// Mã khác, kể cả đường dẫn lạ, đều trả về null.
  RoomModel? fromQr(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme != 'https') return null;
    if (uri.host != AppConstants.linkHost) return null;
    final path = uri.pathSegments;
    if (path.length != 2 || path.first != 'r') return null;
    return find(path.last);
  }
}
