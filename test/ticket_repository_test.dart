import 'package:flutter_test/flutter_test.dart';
import 'package:rvc_mobile_application/data/local/shared_prefs/storage.dart';
import 'package:rvc_mobile_application/modules/ticket/models/device_type.dart';
import 'package:rvc_mobile_application/modules/ticket/models/report_draft.dart';
import 'package:rvc_mobile_application/modules/ticket/models/ticket_model.dart';
import 'package:rvc_mobile_application/modules/ticket/models/ticket_text.dart';
import 'package:rvc_mobile_application/modules/ticket/repositories/ticket_repository.dart';

import 'support/test_app.dart';

void main() {
  setUpAll(setUpTestApp);

  const fire = ReportDraft(roomCode: 'E201', symptom: 'Cháy sém, tóe lửa');

  test('phiếu nguy hiểm được xếp Khẩn, giao Tổ Điện, lên đầu phòng', () async {
    final tickets = await newTickets();
    final ticket = await tickets.submit(fire);

    expect(ticket.code, 'E201-0147');
    expect(ticket.priority, TicketPriority.urgent);
    expect(ticket.team, 'Điện');
    expect(ticket.mine, isTrue);
    expect(
      TicketRepository.openInRoom(tickets.all, 'E201').first.code,
      ticket.code,
    );
  });

  test('phiếu vẫn còn sau khi mở lại app', () async {
    final tickets = await newTickets();
    final ticket = await tickets.submit(fire);
    expect(TicketRepository().find('e201 0147'), ticket);
  });

  test(
    'nước không nguy hiểm thì chờ cán bộ, rò gần điện thì giao tổ',
    () async {
      final tickets = await newTickets();
      const water = ReportDraft(roomCode: 'C204', device: DeviceType.water);
      final tap = await tickets.submit(water.copyWith(symptom: 'Hỏng vòi'));
      final leak = await tickets.submit(
        water.copyWith(symptom: 'Rò gần ổ điện'),
      );
      expect(tap.status, TicketStatus.waiting);
      expect(tap.team, isNull);
      expect(leak.team, 'Điện');
    },
  );

  test(
    'mất mạng thì ném lỗi và không tạo phiếu; phiếu giữ theo phòng',
    () async {
      final tickets = await newTickets(online: false);
      final before = tickets.all.length;
      await expectLater(
        tickets.submit(fire),
        throwsA(isA<NoNetworkException>()),
      );
      expect(tickets.all.length, before);

      await tickets.holdDraft(fire);
      expect(tickets.heldDraft('E201'), fire);
      expect(tickets.heldDraft('E104'), isNull);
    },
  );

  test('xác nhận hai chiều và không đếm trùng', () async {
    final tickets = await newTickets();
    int count() => tickets.find('E201-0145')!.confirmCount;
    await tickets.setConfirmed('E201-0145', true);
    await tickets.setConfirmed('E201-0145', true);
    expect(count(), 7);
    await tickets.setConfirmed('E201-0145', false);
    expect(count(), 6);
  });

  test('nhận, tạm dừng, sửa tiếp, đóng, mở lại, hoàn tác', () async {
    final tickets = await newTickets();
    const code = 'B305-0144';
    TicketModel ticket() => tickets.find(code)!;

    await tickets.start(code);
    expect(ticket().status, TicketStatus.doing);
    await tickets.pause(code, 'thiếu vật tư');
    expect(ticket().roomStatusLabel, 'Tạm dừng: thiếu vật tư');
    await tickets.start(code);
    expect(ticket().pauseReason, isNull);

    await tickets.close(
      code,
      afterPhoto: 'after.png',
      usedParts: {'Bóng tuýp 1,2 m': 2, 'Chấn lưu': 0},
      note: '  xong ',
    );
    expect(ticket().usedPartsLabel, '2 bóng tuýp 1,2 m');
    expect(ticket().closeNote, 'xong');
    expect(TicketRepository.openInRoom(tickets.all, 'B305'), isEmpty);

    await tickets.reopen(code);
    expect(ticket().canUndoReopen, isTrue);
    await tickets.undoReopen(code);
    expect(ticket().status, TicketStatus.done);

    // Tổ đã nhận lại thì không hoàn tác được nữa.
    await tickets.reopen(code);
    await tickets.start(code);
    await tickets.undoReopen(code);
    expect(ticket().status, TicketStatus.doing);
  });

  test('dữ liệu hỏng thì quay về phiếu mẫu', () async {
    final seeded = (await newTickets()).all.length;
    await Storage.setTickets('[{"code":');
    expect(TicketRepository().all.length, seeded);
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
