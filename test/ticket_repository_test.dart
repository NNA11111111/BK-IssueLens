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

  test('chỉ báo sửa xong một lần, đúng phiếu đã bật thông báo', () async {
    final tickets = await newTickets();
    final sent = await tickets.submit(fire);
    await tickets.load('E201-0145');
    await tickets.setNotify('E201-0145', true);
    expect(await tickets.newlyRepaired(), isEmpty);
    expect(tickets.isWatching, isTrue);

    api.ticket(sent.code)['status'] = 'done';
    api.ticket('E201-0145')['status'] = 'done';
    final reopened = TicketRepository(apiClient, photoService);
    expect((await reopened.newlyRepaired()).map((t) => t.code), ['E201-0145']);
    expect(await reopened.newlyRepaired(), isEmpty);
    expect(reopened.isWatching, isFalse);
  });

  test('mở lại rồi hoàn tác; phiếu đóng lần nữa thì hỏi lại từ đầu', () async {
    final tickets = await newTickets();
    const code = 'B305-0098';
    await tickets.load(code);
    await tickets.verify(code);
    await tickets.reopen(code);
    expect(tickets.find(code)!.canUndoReopen, isTrue);
    expect(tickets.find(code)!.statusLabel, 'Đã mở lại');
    await tickets.undoReopen(code);
    expect(tickets.find(code)!.status, TicketStatus.done);
    expect(tickets.find(code)!.verified, isTrue);

    api.ticket(code)['closedAt'] = '2030-01-01T00:00:00Z';
    await tickets.load(code);
    expect(tickets.find(code)!.verified, isFalse);
  });

  test('đọc gợi ý của AI trong phiếu của tổ', () {
    TicketModel read(Object? ai) =>
        TicketModel.fromApi({...api.ticket('B305-0144'), 'ai': ai});

    final ticket = read({
      'summary': 'Một bóng gần như tắt hẳn.',
      'hazard': 'none',
      'priority': 'normal',
      'bring': ['Bóng tuýp 1,2 m', 'Thang chữ A'],
    });
    expect(ticket.aiSummary, 'Một bóng gần như tắt hẳn.');
    expect(ticket.bring, 'Bóng tuýp 1,2 m, Thang chữ A');
    expect(read(null).aiSummary, isNull);
    expect(read({'summary': 'Không rõ.', 'bring': <String>[]}).bring, isNull);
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
