import 'package:flutter_test/flutter_test.dart';
import 'package:rvc_mobile_application/core/locators/locator.dart';
import 'package:rvc_mobile_application/core/services/api_service/api_client.dart';
import 'package:rvc_mobile_application/data/local/shared_prefs/storage.dart';
import 'package:rvc_mobile_application/modules/room/repositories/room_repository.dart';
import 'package:rvc_mobile_application/modules/ticket/models/device_type.dart';
import 'package:rvc_mobile_application/modules/ticket/models/report_draft.dart';
import 'package:rvc_mobile_application/modules/ticket/models/ticket_model.dart';
import 'package:rvc_mobile_application/modules/ticket/models/ticket_text.dart';
import 'package:rvc_mobile_application/modules/ticket/repositories/ticket_repository.dart';

import 'support/test_app.dart';

void main() {
  setUpAll(setUpTestApp);

  const fire = ReportDraft(roomCode: 'E201', symptom: 'Cháy sém, tóe lửa');

  test(
    'phiếu của tôi vẫn còn sau khi mở lại app, phiếu khác thì không',
    () async {
      final tickets = await newTickets();
      await RoomRepository(apiClient, tickets).load('E201');
      final sent = await tickets.submit(fire);
      expect(sent.mine, isTrue);
      expect(tickets.all.length, 3);
      expect(TicketRepository(apiClient, photoService).all, [sent]);
    },
  );

  test(
    'mất mạng thì ném lỗi và không tạo phiếu; phiếu giữ theo phòng',
    () async {
      final tickets = await newTickets();
      api.online = false;
      await expectLater(
        tickets.submit(fire),
        throwsA(isA<NoNetworkException>()),
      );
      expect(tickets.all, isEmpty);

      await tickets.holdDraft(fire);
      expect(tickets.heldDraft('E201'), fire);
      expect(tickets.heldDraft('E104'), isNull);
    },
  );

  test('máy chủ báo trùng thì nhận lại phiếu của người khác', () async {
    final tickets = await newTickets();
    final ticket = await tickets.submit(
      const ReportDraft(
        roomCode: 'C204',
        device: DeviceType.furniture,
        symptom: 'Gãy, lỏng',
      ),
    );
    expect(ticket.code, 'C204-0136');
    expect(ticket.mine, isFalse);
  });

  test('xác nhận hai chiều theo số của máy chủ', () async {
    final tickets = await newTickets();
    await tickets.setConfirmed('E201-0145', true);
    expect(tickets.find('E201-0145')!.confirmCount, 7);
    await tickets.setConfirmed('E201-0145', false);
    expect(tickets.find('E201-0145')!.confirmCount, 6);
  });

  test('phiếu đã đóng ở máy khác thì rời khỏi phòng', () async {
    final tickets = await newTickets();
    final rooms = RoomRepository(apiClient, tickets);
    final sent = await tickets.submit(fire);
    await rooms.load('E201');
    expect(TicketRepository.openInRoom(tickets.all, 'E201').length, 3);

    api.ticket(sent.code)['status'] = 'done';
    api.ticket('E201-0139')['status'] = 'done';
    await rooms.load('E201');
    expect(
      TicketRepository.openInRoom(tickets.all, 'E201').map((t) => t.code),
      ['E201-0145'],
    );
    expect(tickets.find(sent.code)!.status, TicketStatus.done);
  });

  test('phiếu bị xóa trên máy chủ thì mất khỏi phiếu của tôi', () async {
    final tickets = await newTickets();
    final sent = await tickets.submit(fire);
    api.tickets.removeWhere((t) => t['code'] == sent.code);
    await tickets.refreshMine();
    expect(tickets.all, isEmpty);
  });

  test('nhận, tạm dừng, sửa tiếp, đóng, mở lại, hoàn tác', () async {
    final tickets = await newTickets();
    const code = 'B305-0144';
    await tickets.load(code);
    TicketModel ticket() => tickets.find(code)!;

    await tickets.start(code);
    expect(ticket().status, TicketStatus.doing);
    await tickets.pause(code, 'thiếu vật tư');
    expect(ticket().roomStatusLabel, 'Tạm dừng: thiếu vật tư');
    await tickets.start(code);
    expect(ticket().pauseReason, isNull);

    await tickets.close(
      code,
      afterPhoto: 'after.jpg',
      usedParts: {'Bóng tuýp 1,2 m': 2, 'Chấn lưu': 0},
      note: '  xong ',
    );
    expect(ticket().usedPartsLabel, '2 bóng tuýp 1,2 m');
    expect(ticket().closeNote, 'xong');

    await tickets.reopen(code);
    expect(ticket().canUndoReopen, isTrue);
    await tickets.undoReopen(code);
    expect(ticket().status, TicketStatus.done);
  });

  test('dữ liệu hỏng thì coi như chưa có phiếu', () async {
    await newTickets();
    await Storage.setMyTickets('[{"code":');
    expect(TicketRepository(apiClient, photoService).all, isEmpty);
  });

  test('tên vật tư viết tắt không bị viết thường', () {
    final ticket = TicketModel(
      code: 'E201-0001',
      roomCode: 'E201',
      device: DeviceType.projector,
      symptom: 'Mất mạng',
      name: 'Mất mạng',
      reportedAt: DateTime(2026),
      usedParts: const {'Cáp HDMI': 1},
    );
    expect(ticket.usedPartsLabel, '1 cáp HDMI');
  });

  test('cách viết ngày', () {
    final now = DateTime(2026, 12, 25, 10);
    String text(DateTime t) => TicketText.relative(t, now: now);
    expect(text(DateTime(2026, 12, 25, 8, 5)), 'lúc 08:05 hôm nay');
    expect(text(DateTime(2026, 12, 24, 23, 59)), 'hôm qua, 23:59');
    expect(text(DateTime(2026, 12, 12, 15, 10)), '12/12, 15:10');
  });
}
