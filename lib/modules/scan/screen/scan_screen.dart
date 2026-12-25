import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../core/app/app_navigation.dart';
import '../../../core/locators/locator.dart';
import '../../../core/services/dialog/dialog_service.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/camera_overlay.dart';
import '../../../shared/widgets/line_icon.dart';
import '../cubit/scan_cubit.dart';
import '../widgets/scan_frame.dart';

/// Quét mã QR ở cửa phòng, gồm cả bước xin quyền và báo mã sai.
@RoutePage()
class ScanScreen extends StatelessWidget {
  const ScanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ScanCubit(roomRepository)..init(),
      child: const _ScanView(),
    );
  }
}

class _ScanView extends StatefulWidget {
  const _ScanView();

  @override
  State<_ScanView> createState() => _ScanViewState();
}

class _ScanViewState extends State<_ScanView> {
  static const _title = 'Quét mã ở cửa phòng';

  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () => context.read<ScanCubit>().recheck(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _retry() async {
    final granted = await context.read<ScanCubit>().openCamera();
    if (!granted) await DialogService.toast('Quyền camera vẫn đang tắt');
  }

  @override
  Widget build(BuildContext context) {
    void close() => context.router.maybePop();

    return BlocBuilder<ScanCubit, ScanState>(
      builder: (context, state) => switch (state) {
        ScanChecking() => const ColoredBox(color: ColorName.cameraBackground),
        ScanAskPermission() => _AskPermission(title: _title, onBack: close),
        ScanBlocked() => CameraBlockedView(
          title: _title,
          purpose: 'quét mã',
          onBack: close,
          onRetry: _retry,
          onOpenSettings: openAppSettings,
          alternative: LinkButton(
            'Nhập số phòng thay vì quét',
            onPressed: context.goHome,
          ),
        ),
        ScanScanning() ||
        ScanFound() ||
        ScanWrongCode() => _CameraView(title: _title, state: state),
      },
    );
  }
}

class _AskPermission extends StatelessWidget {
  const _AskPermission({required this.title, required this.onBack});

  final String title;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return AppPage(
      pinnedHeader: CompactHeader(title: title, onBack: onBack),
      centered: true,
      gap: 14,
      crossAxisAlignment: CrossAxisAlignment.start,
      footer: [
        PrimaryButton(
          'Mở camera',
          onPressed: context.read<ScanCubit>().openCamera,
        ),
        LinkButton('Nhập số phòng thay vì quét', onPressed: context.goHome),
      ],
      children: [
        const CircleIcon(
          LineIcons.camera,
          color: ColorName.primary,
          background: ColorName.infoBg,
        ),
        Text(
          'Cho phép dùng camera',
          style: ts(30, weight: FontWeight.w800, height: 1.2),
        ),
        Text(
          'Camera chỉ dùng để đọc mã QR và chụp thiết bị hỏng. Hình lúc quét '
          'không được lưu lại.',
          style: mutedStyle(),
        ),
        Text(
          'Điện thoại sẽ hỏi quyền ở bước sau, hãy chọn "Cho phép".',
          style: mutedStyle(),
        ),
      ],
    );
  }
}

class _CameraView extends StatefulWidget {
  const _CameraView({required this.title, required this.state});

  final String title;
  final ScanState state;

  @override
  State<_CameraView> createState() => _CameraViewState();
}

class _CameraViewState extends State<_CameraView> {
  final _controller = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
  );

  @override
  void didUpdateWidget(_CameraView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final was = oldWidget.state is ScanScanning;
    final now = widget.state is ScanScanning;
    // Đọc được mã thì giữ nguyên khung hình cuối cho tới khi quét lại.
    if (was && !now) _controller.pause();
    if (!was && now) _controller.start();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    context.read<ScanCubit>().onCodes([
      for (final barcode in capture.barcodes) ?barcode.rawValue,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final scanning = state is ScanScanning;

    return ValueListenableBuilder(
      valueListenable: _controller,
      builder: (context, camera, child) => CameraFrame(
        title: widget.title,
        sheet: !scanning,
        onClose: () => context.router.maybePop(),
        torchOn: scanning && camera.torchState != TorchState.unavailable
            ? camera.torchState == TorchState.on
            : null,
        onTorch: _controller.toggleTorch,
        preview: child!,
        panel: switch (state) {
          ScanFound(:final room) => _FoundPanel(
            code: room.code,
            description: room.description,
          ),
          ScanWrongCode() => const _WrongCodePanel(),
          _ => const _ScanningPanel(),
        },
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          MobileScanner(
            controller: _controller,
            tapToFocus: true,
            onDetect: _onDetect,
            placeholderBuilder: (_) => const Center(
              child: CircularProgressIndicator(color: ColorName.secondary),
            ),
            errorBuilder: (_, _) => const _CameraError(),
          ),
          ScanFrame(scanning: scanning, success: state is ScanFound),
        ],
      ),
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          'Không mở được camera. Hãy đóng app khác đang dùng camera, hoặc '
          'nhập số phòng.',
          textAlign: TextAlign.center,
          style: ts(16, weight: FontWeight.w600, color: Colors.white),
        ),
      ),
    );
  }
}

class _ScanningPanel extends StatelessWidget {
  const _ScanningPanel();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Text(
          'Đưa mã QR vào giữa khung',
          textAlign: TextAlign.center,
          style: ts(17, weight: FontWeight.w600, color: Colors.white),
        ),
        Text(
          'Máy tự nhận mã, không cần bấm chụp. Ảnh mờ thì chạm vào khung để '
          'lấy nét.',
          textAlign: TextAlign.center,
          style: ts(14, color: Colors.white),
        ),
        SecondaryButton.onDark('Nhập số phòng', onPressed: context.goHome),
      ],
    );
  }
}

class _FoundPanel extends StatelessWidget {
  const _FoundPanel({required this.code, required this.description});

  final String code;
  final String description;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('Đã nhận ra phòng', style: mutedStyle(15)),
          Text(
            code,
            style: ts(64, weight: FontWeight.w800, height: 1, spacing: -2),
          ),
          Text(description, style: mutedStyle()),
          PrimaryButton(
            'Mở trang phòng',
            onPressed: () => context.goToRoom(code),
          ),
          SecondaryButton(
            'Không đúng phòng, quét lại',
            onPressed: context.read<ScanCubit>().scanAgain,
          ),
        ],
      ),
    );
  }
}

class _WrongCodePanel extends StatelessWidget {
  const _WrongCodePanel();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            'Đây không phải mã báo hỏng',
            style: ts(22, weight: FontWeight.w800, height: 1.35),
          ),
          Text(
            'Hãy tìm tem có viền xanh, ghi số phòng, dán cạnh tay nắm cửa. '
            'App không mở đường dẫn lạ trong mã này.',
            style: mutedStyle(),
          ),
          PrimaryButton(
            'Quét lại',
            onPressed: context.read<ScanCubit>().scanAgain,
          ),
          SecondaryButton('Nhập số phòng', onPressed: context.goHome),
        ],
      ),
    );
  }
}
