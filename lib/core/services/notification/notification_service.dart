import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:injectable/injectable.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../modules/ticket/models/ticket_model.dart';
import '../../app/app_router.dart';
import '../../utils/logger.dart';

/// Thông báo trên máy khi phiếu được sửa xong.
@lazySingleton
class NotificationService {
  NotificationService(this._router);

  final AppRouter _router;
  final _plugin = FlutterLocalNotificationsPlugin();
  bool _ready = false;

  Future<void> _setup() async {
    if (_ready) return;
    await _plugin.initialize(
      const InitializationSettings(
        android: AndroidInitializationSettings('@mipmap/ic_launcher'),
        iOS: DarwinInitializationSettings(
          requestAlertPermission: false,
          requestBadgePermission: false,
          requestSoundPermission: false,
        ),
      ),
      onDidReceiveNotificationResponse: (response) {
        final code = response.payload;
        if (code != null) _router.push(TicketRoute(code: code));
      },
    );
    _ready = true;
  }

  /// Xin quyền hiện thông báo. Trả về false nếu người dùng từ chối.
  Future<bool> requestPermission() async =>
      (await Permission.notification.request()).isGranted;

  Future<void> showRepaired(TicketModel ticket) async {
    try {
      await _setup();
      await _plugin.show(
        ticket.code.hashCode & 0x7fffffff,
        'Phiếu ${ticket.code} đã sửa xong',
        '${ticket.name}, phòng ${ticket.roomCode}. Bấm để xem ảnh sau sửa.',
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'ticket_updates',
            'Tiến độ phiếu',
            channelDescription: 'Báo khi phiếu bạn gửi được sửa xong',
            importance: Importance.high,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        payload: ticket.code,
      );
    } catch (error) {
      // Không hiện được thông báo thì phiếu vẫn phải đóng bình thường.
      logger.e('Cannot show notification: $error');
    }
  }
}
