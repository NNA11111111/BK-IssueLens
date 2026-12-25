import '../../../common/generated/assets.gen.dart';
import '../models/device_type.dart';
import '../models/ticket_model.dart';

/// Phiếu mẫu lấy từ file thiết kế, dùng khi app chưa có dữ liệu.
List<TicketModel> seedTickets(DateTime now) {
  DateTime at(int daysAgo, int hour, int minute) {
    final t = DateTime(now.year, now.month, now.day - daysAgo, hour, minute);
    // Mở app trước giờ đó trong ngày thì lùi lại để không ra giờ tương lai.
    return t.isAfter(now) ? now.subtract(const Duration(minutes: 30)) : t;
  }

  return [
    TicketModel(
      code: 'E201-0145',
      roomCode: 'E201',
      device: DeviceType.cooling,
      symptom: 'Không lạnh',
      name: 'Điều hòa không lạnh',
      reportedAt: at(0, 8, 12),
      assignedAt: at(0, 8, 20),
      startedAt: at(0, 8, 30),
      priority: TicketPriority.high,
      status: TicketStatus.doing,
      team: 'Điện lạnh',
      confirmCount: 6,
    ),
    TicketModel(
      code: 'E201-0139',
      roomCode: 'E201',
      device: DeviceType.projector,
      symptom: 'Hình nhòe',
      name: 'Máy chiếu bị nhòe',
      reportedAt: at(1, 14, 40),
      priority: TicketPriority.high,
      confirmCount: 2,
    ),
    TicketModel(
      code: 'F108-0146',
      roomCode: 'F108',
      device: DeviceType.cooling,
      symptom: 'Chảy nước',
      name: 'Điều hòa chảy nước',
      reportedAt: at(0, 8, 50),
      priority: TicketPriority.high,
      confirmCount: 9,
    ),
    TicketModel(
      code: 'C204-0136',
      roomCode: 'C204',
      device: DeviceType.furniture,
      symptom: 'Gãy, lỏng',
      name: 'Ghế gãy chân',
      reportedAt: at(2, 10, 5),
    ),
    TicketModel(
      code: 'B305-0144',
      roomCode: 'B305',
      device: DeviceType.light,
      symptom: 'Nhấp nháy',
      name: 'Đèn nhấp nháy',
      reportedAt: at(1, 9, 15),
      assignedAt: at(1, 9, 40),
      status: TicketStatus.assigned,
      team: 'Điện',
      confirmCount: 3,
      photo: Assets.images.photoLampFlicker.path,
      aiSummary: 'Một bóng tuýp gần như tắt hẳn, chỉ sáng ở một đầu.',
      bring: 'Bóng tuýp 1,2 m, thang chữ A',
    ),
    TicketModel(
      code: 'E104-0142',
      roomCode: 'E104',
      device: DeviceType.electric,
      symptom: 'Lỏng, nứt vỏ',
      name: 'Ổ cắm lỏng',
      reportedAt: at(2, 13, 30),
      assignedAt: at(2, 14, 0),
      startedAt: at(1, 15, 20),
      closedAt: at(1, 16, 10),
      status: TicketStatus.done,
      team: 'Điện',
      photo: Assets.images.photoOutletLoose.path,
      afterPhoto: Assets.images.photoOutletLoose.path,
      aiSummary: 'Mặt ổ cắm hở khỏi tường, không thấy vết cháy.',
      bring: 'Tua vít, ốc bắt ổ cắm',
    ),
    TicketModel(
      code: 'B305-0098',
      roomCode: 'B305',
      device: DeviceType.light,
      symptom: 'Không sáng',
      name: 'Đèn không sáng',
      reportedAt: at(13, 15, 10),
      assignedAt: at(13, 15, 30),
      startedAt: at(12, 8, 10),
      closedAt: at(12, 8, 40),
      status: TicketStatus.done,
      team: 'Điện',
      mine: true,
      confirmedByMe: true,
      photo: Assets.images.photoLampOff.path,
      afterPhoto: Assets.images.photoLampOn.path,
      usedParts: const {'Bóng tuýp 1,2 m': 1},
      aiSummary: 'Bóng tuýp tắt hẳn.',
      bring: 'Bóng tuýp 1,2 m, thang chữ A',
    ),
  ];
}
