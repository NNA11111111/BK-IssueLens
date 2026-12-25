import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../common/generated/colors.gen.dart';
import '../themes/app_text_style.dart';
import 'app_buttons.dart';
import 'app_page.dart';
import 'line_icon.dart';

/// Khung toàn màn hình cho các trang dùng camera: hình ở dưới, thanh tiêu đề
/// mờ ở trên, bảng điều khiển ở đáy.
class CameraFrame extends StatelessWidget {
  const CameraFrame({
    super.key,
    required this.title,
    required this.preview,
    required this.panel,
    required this.onClose,
    this.torchOn,
    this.onTorch,
    this.sheet = false,
  });

  final String title;
  final Widget preview;
  final Widget panel;
  final VoidCallback onClose;

  /// null thì không hiện nút đèn.
  final bool? torchOn;
  final VoidCallback? onTorch;

  /// true: bảng dưới là tấm trắng bo góc; false: dải mờ trên hình.
  final bool sheet;

  @override
  Widget build(BuildContext context) {
    final insets = MediaQuery.paddingOf(context);
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: sheet
            ? ColorName.surfaceLight
            : ColorName.cameraBackground,
        systemNavigationBarIconBrightness: sheet
            ? Brightness.dark
            : Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: ColorName.cameraBackground,
        body: Stack(
          fit: StackFit.expand,
          children: [
            preview,
            Align(
              alignment: Alignment.topCenter,
              child: Container(
                color: ColorName.cameraOverlay,
                padding: EdgeInsets.fromLTRB(8, 12 + insets.top, 16, 12),
                child: Row(
                  spacing: 4,
                  children: [
                    LineIconButton(
                      LineIcons.close,
                      label: 'Đóng camera',
                      onPressed: onClose,
                    ),
                    Expanded(
                      child: Text(
                        title,
                        style: ts(
                          18,
                          weight: FontWeight.w700,
                          height: 1.3,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    if (torchOn != null)
                      _TorchButton(isOn: torchOn!, onPressed: onTorch),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * 0.7,
                ),
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: sheet
                        ? ColorName.surfaceLight
                        : ColorName.cameraOverlay,
                    borderRadius: sheet
                        ? const BorderRadius.vertical(top: Radius.circular(20))
                        : null,
                  ),
                  child: SingleChildScrollView(
                    padding: EdgeInsets.fromLTRB(
                      20,
                      sheet ? 24 : 20,
                      20,
                      26 + insets.bottom,
                    ),
                    child: ContentWidth(child: panel),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TorchButton extends StatelessWidget {
  const _TorchButton({required this.isOn, required this.onPressed});

  final bool isOn;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final color = isOn ? ColorName.ink : Colors.white;
    return Semantics(
      toggled: isOn,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(0, 44),
          padding: const EdgeInsets.symmetric(horizontal: 12),
          backgroundColor: isOn ? ColorName.secondary : Colors.transparent,
          side: const BorderSide(color: Colors.white, width: 1.5),
          shape: const StadiumBorder(),
        ),
        child: Text(
          isOn ? 'Đèn: bật' : 'Đèn: tắt',
          style: ts(14, weight: FontWeight.w600, height: 1.2, color: color),
        ),
      ),
    );
  }
}

/// Trang hướng dẫn bật lại quyền camera, dùng chung cho quét mã và chụp ảnh.
class CameraBlockedView extends StatelessWidget {
  const CameraBlockedView({
    super.key,
    required this.title,
    required this.purpose,
    required this.onBack,
    required this.onRetry,
    required this.onOpenSettings,
    this.alternative,
  });

  final String title;

  /// Ví dụ: "quét mã", "chụp ảnh".
  final String purpose;
  final VoidCallback onBack;
  final VoidCallback onRetry;
  final VoidCallback onOpenSettings;
  final Widget? alternative;

  static const _steps = [
    'Bấm Mở cài đặt ở bên dưới.',
    'Vào mục Quyền, tìm Camera, chọn "Cho phép".',
    'Quay lại đây và bấm Thử lại.',
  ];

  @override
  Widget build(BuildContext context) {
    return AppPage(
      pinnedHeader: CompactHeader(title: title, onBack: onBack),
      centered: true,
      gap: 14,
      crossAxisAlignment: CrossAxisAlignment.start,
      footer: [
        PrimaryButton('Thử lại', onPressed: onRetry),
        SecondaryButton('Mở cài đặt', onPressed: onOpenSettings),
        ?alternative,
      ],
      children: [
        const CircleIcon(
          LineIcons.cameraOff,
          color: ColorName.error,
          background: ColorName.dangerBg,
        ),
        Text(
          'Camera đang bị chặn',
          style: ts(30, weight: FontWeight.w800, height: 1.2),
        ),
        Text('Để $purpose, hãy bật lại quyền camera:', style: mutedStyle()),
        for (final (i, step) in _steps.indexed)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Text('${i + 1}.', style: ts(16)),
              Expanded(child: Text(step, style: ts(16))),
            ],
          ),
      ],
    );
  }
}
