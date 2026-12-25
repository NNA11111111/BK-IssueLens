import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_page.dart';

/// Dữ liệu của bạn được dùng thế nào.
@RoutePage()
class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  // Hai mục có ngoặc vuông là chỗ thiết kế để trống, chờ Nhà trường cung cấp.
  static const _items = [
    (
      'Chúng tôi lưu gì',
      'Số phòng, loại lỗi, ảnh đã che và giờ gửi. Không hỏi họ tên hay mã '
          'sinh viên.',
    ),
    (
      'Ảnh được che ở đâu',
      'Ngay trên điện thoại, trước khi tải lên. Bạn xem lại và che thêm được.',
    ),
    (
      'Ai xem được ảnh',
      'Cán bộ Phòng Cơ sở vật chất và tổ kỹ thuật được giao việc.',
    ),
    (
      'AI đọc ảnh thế nào',
      'Ảnh đã che được gửi tới dịch vụ AI để gợi ý lỗi và vật tư. Phòng nào '
          'Nhà trường không cho phép thì ảnh không gửi ra ngoài.',
    ),
    (
      'Vì sao có mã trên máy',
      'Một mã ngẫu nhiên giúp bạn xem lại phiếu và chặn gửi phá. Gỡ app hoặc '
          'xóa dữ liệu app là mất mã này.',
    ),
    ('Lưu trong bao lâu', '[Thời hạn lưu, chờ Nhà trường duyệt]'),
    ('Muốn xóa phiếu', 'Gửi mã phiếu tới [email phụ trách].'),
  ];

  @override
  Widget build(BuildContext context) {
    void back() => context.router.maybePop();
    return AppPage(
      pinnedHeader: CompactHeader(title: 'Dữ liệu của bạn', onBack: back),
      footer: [PrimaryButton('Tôi đã hiểu', onPressed: back)],
      children: [
        for (final (title, body) in _items)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(title, style: sectionTitleStyle),
              Text(body, style: mutedStyle(15)),
            ],
          ),
      ],
    );
  }
}
