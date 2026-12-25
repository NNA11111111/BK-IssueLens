import '../../ticket/models/ticket_model.dart';
import '../../ticket/models/ticket_text.dart';

extension JobTextX on TicketModel {
  /// Dòng phụ dưới tên việc.
  String get jobMeta {
    final confirms = confirmCount > 1 ? ', $confirmCount người xác nhận' : '';
    final reported = 'Báo ${TicketText.relative(reportedAt)}$confirms';
    return switch (status) {
      TicketStatus.paused => 'Tạm dừng: $pauseReason',
      TicketStatus.doing => 'Đang sửa. $reported',
      TicketStatus.done => 'Xong ${TicketText.relative(closedAt!)}',
      _ => reopened ? 'Mở lại: sửa rồi vẫn còn lỗi' : reported,
    };
  }

  /// Nhắc an toàn cho việc mức Khẩn.
  String get safetyNote => device.team == 'Điện'
      ? 'Ngắt điện ổ cắm trước khi tháo. Kiểm tra lại bằng bút thử điện.'
      : 'Ngắt điện khu vực này trước khi sửa. Kiểm tra lại bằng bút thử điện.';
}
