import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rvc_mobile_application/core/app/app_router.dart';
import 'package:rvc_mobile_application/core/locators/locator.dart';
import 'package:rvc_mobile_application/data/local/shared_prefs/storage.dart';
import 'package:rvc_mobile_application/modules/ticket/models/ticket_model.dart';

import 'support/test_app.dart';

/// Các luồng chính trên app thật. Các test dùng chung một kho phiếu nên mỗi
/// test làm việc với phòng riêng.
void main() {
  setUpAll(setUpTestApp);
  setUp(() => ticketRepository.isOnline = () async => true);

  testWidgets('nhập số phòng, mở phòng trống, xem quyền riêng tư', (t) async {
    await t.openApp(const MainRoute());
    await t.enterText(find.byType(TextField), 'z999');
    await t.settle();
    expect(find.textContaining('Chưa có phòng này'), findsOneWidget);

    await t.enterText(find.byType(TextField), 'f207');
    await t.settle();
    await t.tapText('Mở trang phòng F207');
    expect(find.text('Phòng này chưa có lỗi nào'), findsOneWidget);

    await t.tapText('Dữ liệu của bạn được dùng thế nào?');
    expect(router.current.name, PrivacyRoute.name);
    await t.closeApp();
  });

  testWidgets('xác nhận lỗi của người khác rồi bỏ xác nhận', (t) async {
    await t.openApp(RoomRoute(code: 'F108'));
    await t.tapText('Tôi cũng gặp (9 người)');
    await t.tapText('Đã xác nhận, 10 người');
    expect(find.text('Tôi cũng gặp (9 người)'), findsOneWidget);
    await t.closeApp();
  });

  testWidgets('báo lỗi trùng thì chỉ thêm xác nhận', (t) async {
    await t.openApp(RoomRoute(code: 'C204'));
    await t.tapText('Báo lỗi khác');
    expect(find.text('Chọn triệu chứng để gửi'), findsOneWidget);
    await t.tapText('Bàn ghế, cửa');
    await t.tapText('Gãy, lỏng');
    expect(find.text('Lỗi này đã có người báo'), findsOneWidget);
    await t.tapText('Tôi cũng gặp');
    expect(find.text('Đã thêm xác nhận của bạn.'), findsOneWidget);
    await t.tapText('Về trang phòng');
    expect(find.text('Đã xác nhận, 2 người'), findsOneWidget);
    await t.closeApp();
  });

  testWidgets('mất mạng: giữ phiếu, sửa, thoát ra vào lại, gửi lại', (t) async {
    ticketRepository.isOnline = () async => false;
    await t.openApp(RoomRoute(code: 'E104'));
    await t.tapText('Báo lỗi');
    await t.tapText('Hở dây điện');
    expect(find.textContaining('Đừng chạm vào thiết bị'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'cạnh cửa sổ');
    await t.tapText('Gửi không kèm ảnh');
    expect(find.text('Chưa gửi được'), findsOneWidget);
    expect(find.textContaining('đừng chờ mạng'), findsOneWidget);
    await t.tapText('Sửa phiếu');
    expect(find.text('cạnh cửa sổ'), findsOneWidget);

    await t.openApp(ReportRoute(roomCode: 'E104'));
    expect(find.text('cạnh cửa sổ'), findsOneWidget);
    await t.tapText('Gửi không kèm ảnh');
    ticketRepository.isOnline = () async => true;
    await t.tapText('Gửi lại');
    expect(find.text('Đã gửi phiếu'), findsOneWidget);
    expect(find.textContaining('nguy cơ điện giật'), findsWidgets);
    expect(ticketRepository.heldDraft('E104'), isNull);

    await t.tapText('Theo dõi phiếu');
    expect(find.text('Chờ sửa'), findsOneWidget);
    await t.tapText('Phiếu của tôi');
    expect(find.text('Hở dây điện'), findsOneWidget);
    await t.closeApp();
  });

  testWidgets('tìm phiếu bằng mã', (t) async {
    await t.openApp(const MyTicketsRoute());
    await t.enterText(find.byType(TextField), 'E201-9999');
    await t.settle();
    expect(find.textContaining('Chưa thấy phiếu này'), findsOneWidget);
    await t.enterText(find.byType(TextField), 'e201 0145');
    await t.settle();
    await t.tapText('Mở phiếu E201-0145');
    expect(find.text('Kỹ thuật viên đang sửa'), findsOneWidget);
    await t.closeApp();
  });

  testWidgets('phiếu đã xong: mở lại, hoàn tác, xác nhận hết lỗi', (t) async {
    await t.openApp(TicketRoute(code: 'B305-0098'));
    expect(find.text('1 bóng tuýp 1,2 m'), findsOneWidget);
    await t.tapText('Vẫn còn lỗi');
    expect(ticketRepository.find('B305-0098')!.status, TicketStatus.assigned);
    await t.tapText('Bấm nhầm, hoàn tác');
    await t.tapText('Đã hết lỗi');
    expect(find.text('Cảm ơn bạn đã xác nhận'), findsOneWidget);
    await t.closeApp();
  });

  testWidgets('kỹ thuật viên: đăng nhập, tạm dừng, trả phiếu, thoát', (
    t,
  ) async {
    await t.openApp(const TechnicianLoginRoute());
    final fields = find.byType(TextField);
    await t.tapText('Đăng nhập');
    expect(find.text('Hãy nhập cả email và mật khẩu.'), findsOneWidget);
    await t.enterText(fields.first, 'abc');
    await t.enterText(fields.last, 'x');
    await t.tapText('Đăng nhập');
    expect(find.textContaining('Email chưa đúng'), findsOneWidget);
    await t.enterText(fields.first, techEmail);
    await t.tapText('Đăng nhập');
    expect(find.text('Email hoặc mật khẩu không đúng.'), findsOneWidget);
    await t.enterText(fields.last, techPassword);
    await t.tapText('Đăng nhập');
    expect(find.text('Việc của Tổ Điện'), findsOneWidget);

    await t.tapText('Đèn nhấp nháy');
    await t.tapText('Nhận việc');
    await t.tapText('Chưa sửa được');
    await t.tapText('Thiếu vật tư');
    expect(find.text('Tạm dừng: thiếu vật tư'), findsWidgets);
    await t.tapText('Sửa tiếp');

    // Chưa có ảnh sau sửa thì không đóng được phiếu.
    await t.tapText('Đã sửa xong');
    final close = t.widget<FilledButton>(find.byType(FilledButton).last);
    expect(close.onPressed, isNull);
    await t.tap(find.byTooltip('Quay lại').hitTestable());
    await t.settle();

    await t.tapText('Chưa sửa được');
    await t.tapText('Không phải việc của tổ');
    expect(find.textContaining('Đã trả phiếu B305-0144'), findsOneWidget);
    expect(ticketRepository.find('B305-0144')!.team, isNull);

    await t.tapText('Đăng xuất');
    expect(router.current.name, TechnicianLoginRoute.name);
    expect(Storage.isLoggedIn, isFalse);
    await t.closeApp();
  });
}
