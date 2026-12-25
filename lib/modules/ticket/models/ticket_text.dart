import 'package:intl/intl.dart';

import 'ticket_model.dart';

abstract final class TicketText {
  static String time(DateTime t) => DateFormat('HH:mm').format(t);
  static String date(DateTime t) => DateFormat('dd/MM').format(t);
  static String dateTime(DateTime t) => '${date(t)}, ${time(t)}';

  static int _daysAgo(DateTime t, DateTime now) => DateTime.utc(
    now.year,
    now.month,
    now.day,
  ).difference(DateTime.utc(t.year, t.month, t.day)).inDays;

  static String relative(DateTime t, {DateTime? now}) {
    return switch (_daysAgo(t, now ?? DateTime.now())) {
      0 => 'lúc ${time(t)} hôm nay',
      1 => 'hôm qua, ${time(t)}',
      _ => dateTime(t),
    };
  }

  static String short(DateTime t, {DateTime? now}) {
    return switch (_daysAgo(t, now ?? DateTime.now())) {
      0 => time(t),
      1 => 'hôm qua',
      _ => date(t),
    };
  }
}

extension TicketTextX on TicketModel {
  String get statusLabel => switch (status) {
    TicketStatus.waiting => reopened ? 'Đã mở lại' : 'Chờ tiếp nhận',
    TicketStatus.assigned => reopened ? 'Đã mở lại' : 'Chờ sửa',
    TicketStatus.doing => 'Đang sửa',
    TicketStatus.paused => 'Tạm dừng',
    TicketStatus.done => 'Đã sửa xong',
    TicketStatus.dropped => 'Không xử lý',
  };

  String get roomStatusLabel => switch (status) {
    TicketStatus.waiting => 'Chờ tiếp nhận',
    TicketStatus.assigned => 'Đã giao Tổ $team',
    TicketStatus.doing => 'Kỹ thuật viên đã nhận',
    TicketStatus.paused => 'Tạm dừng: $pauseReason',
    TicketStatus.done => 'Đã sửa xong',
    TicketStatus.dropped => 'Không xử lý: $dropReason',
  };

  String get usedPartsLabel {
    final used = usedParts.entries.where((e) => e.value > 0);
    if (used.isEmpty) return 'Không thay vật tư';
    return used
        .map((e) => '${e.value} ${e.key[0].toLowerCase()}${e.key.substring(1)}')
        .join(', ');
  }
}
