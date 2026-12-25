import 'package:intl/intl.dart';

import 'ticket_model.dart';

/// Cách viết giờ và trạng thái phiếu, dùng chung cho các trang.
abstract final class TicketText {
  static String time(DateTime t) => DateFormat('HH:mm').format(t);
  static String date(DateTime t) => DateFormat('dd/MM').format(t);
  static String dateTime(DateTime t) => '${date(t)}, ${time(t)}';

  static int _daysAgo(DateTime t, DateTime now) => DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(t.year, t.month, t.day)).inDays;

  /// "lúc 08:12 hôm nay", "hôm qua, 14:40", "12/12, 15:10"
  static String relative(DateTime t, {DateTime? now}) {
    return switch (_daysAgo(t, now ?? DateTime.now())) {
      0 => 'lúc ${time(t)} hôm nay',
      1 => 'hôm qua, ${time(t)}',
      _ => dateTime(t),
    };
  }

  /// Bản ngắn: "09:24", "hôm qua", "12/12"
  static String short(DateTime t, {DateTime? now}) {
    return switch (_daysAgo(t, now ?? DateTime.now())) {
      0 => time(t),
      1 => 'hôm qua',
      _ => date(t),
    };
  }
}

extension TicketTextX on TicketModel {
  /// Trạng thái ngắn cho người báo.
  String get statusLabel => switch (status) {
    TicketStatus.waiting => 'Chờ tiếp nhận',
    TicketStatus.assigned => reopened ? 'Đã mở lại' : 'Chờ sửa',
    TicketStatus.doing => 'Đang sửa',
    TicketStatus.paused => 'Tạm dừng',
    TicketStatus.done => 'Đã sửa xong',
  };

  /// Trạng thái trên thẻ lỗi ở trang phòng.
  String get roomStatusLabel => switch (status) {
    TicketStatus.waiting => 'Chờ tiếp nhận',
    TicketStatus.assigned => 'Đã giao Tổ $team',
    TicketStatus.doing => 'Kỹ thuật viên đã nhận',
    TicketStatus.paused => 'Tạm dừng: $pauseReason',
    TicketStatus.done => 'Đã sửa xong',
  };

  /// "1 ổ cắm 3 chấu, 2 cáp HDMI"
  String get usedPartsLabel {
    final used = usedParts.entries.where((e) => e.value > 0);
    if (used.isEmpty) return 'Không thay vật tư';
    return used
        .map((e) => '${e.value} ${e.key[0].toLowerCase()}${e.key.substring(1)}')
        .join(', ');
  }
}
