import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rvc_mobile_application/core/app/app_router.dart';
import 'package:rvc_mobile_application/core/locators/locator.dart';
import 'package:rvc_mobile_application/data/local/shared_prefs/storage.dart';
import 'package:rvc_mobile_application/modules/ticket/models/ticket_model.dart';

import 'support/test_app.dart';

void main() {
  setUpAll(setUpTestApp);
  setUp(api.reset);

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
    await t.openApp(RoomRoute(code: 'E104'));
    await t.tapText('Báo lỗi');
    api.online = false;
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
    api.online = true;
    await t.tapText('Gửi lại');
    expect(find.text('Đã gửi phiếu'), findsOneWidget);
    expect(find.textContaining('nguy cơ điện giật'), findsWidgets);
    expect(ticketRepository.heldDraft('E104'), isNull);

    await t.tapText('Theo dõi phiếu');
    expect(find.text('Chờ tiếp nhận'), findsOneWidget);
    await t.tapText('Phiếu của tôi');
    expect(find.text('Hở dây điện'), findsOneWidget);
    await t.closeApp();
  });

  testWidgets('mở phòng khi mất mạng, có mạng thì thử lại', (t) async {
    api.online = false;
    await t.openApp(RoomRoute(code: 'E201'));
    expect(find.textContaining('mất mạng'), findsOneWidget);
    api.online = true;
    await t.tapText('Thử lại');
    expect(find.text('Điều hòa không lạnh'), findsOneWidget);
    await t.closeApp();
  });

  testWidgets('người khác vừa báo cùng lỗi thì không tạo phiếu mới', (t) async {
    await t.openApp(ReportRoute(roomCode: 'F108'));
    api.ticket('F108-0146')['symptom'] = 'Kêu to';
    await t.tapText('Điều hòa, quạt');
    await t.tapText('Kêu to');
    await t.tapText('Gửi không kèm ảnh');
    expect(find.text('Lỗi này đã có người báo'), findsOneWidget);
    expect(find.text('Tôi cũng gặp'), findsOneWidget);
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

  testWidgets('phiếu bị bỏ thì người báo thấy lý do', (t) async {
    api.ticket('E201-0139')
      ..['status'] = 'dropped'
      ..['dropReason'] = 'Báo sai phòng';
    await t.openApp(TicketRoute(code: 'E201-0139'));
    expect(find.text('Không xử lý'), findsOneWidget);
    expect(find.text('Lý do: Báo sai phòng'), findsOneWidget);
    expect(find.text('Bật thông báo'), findsNothing);
    await t.closeApp();
  });

  testWidgets('phiếu đã xong: mở lại, hoàn tác, xác nhận hết lỗi', (t) async {
    await t.openApp(TicketRoute(code: 'B305-0098'));
    expect(find.text('1 bóng tuýp 1,2 m'), findsOneWidget);
    await t.tapText('Vẫn còn lỗi');
    expect(ticketRepository.find('B305-0098')!.status, TicketStatus.waiting);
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

    await t.tapText('Đã sửa xong');
    final close = t.widget<FilledButton>(find.byType(FilledButton).last);
    expect(close.onPressed, isNull);
    await t.tap(find.byTooltip('Quay lại').hitTestable());
    await t.settle();

    await t.tapText('Chưa sửa được');
    await t.tapText('Không phải việc của tổ');
    expect(find.textContaining('Đã trả phiếu B305-0144'), findsOneWidget);
    expect(jobsCubit.state.job('B305-0144'), isNull);

    await t.tapText('Đăng xuất');
    expect(router.current.name, TechnicianLoginRoute.name);
    expect(Storage.isLoggedIn, isFalse);
    expect(api.session, isNull);
    await t.closeApp();
  });

  testWidgets('việc mới giao tự hiện ra, hết phiên thì về đăng nhập', (t) async {
    await t.runAsync(() => authRepository.login(techEmail, techPassword));
    await t.openApp(const JobsRoute());
    expect(find.text('Mới giao (1)'), findsOneWidget);

    api.ticket('C204-0136').addAll({'status': 'assigned', 'team': 'Điện'});
    await t.pump(const Duration(seconds: 15));
    await t.settle();
    expect(find.text('Mới giao (2)'), findsOneWidget);

    api.online = false;
    await t.pump(const Duration(seconds: 15));
    await t.settle();
    expect(find.textContaining('mất mạng'), findsOneWidget);
    expect(find.text('Mới giao (2)'), findsOneWidget);

    api
      ..online = true
      ..session = null;
    await t.pump(const Duration(seconds: 15));
    await t.settle();
    expect(router.current.name, TechnicianLoginRoute.name);
    expect(Storage.isLoggedIn, isFalse);
    await t.closeApp();
  });
}
