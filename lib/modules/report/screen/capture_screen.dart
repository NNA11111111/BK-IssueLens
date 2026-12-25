import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../core/app/app_router.dart';
import '../../../core/locators/locator.dart';
import '../../../core/services/dialog/dialog_service.dart';
import '../../../core/utils/logger.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/camera_overlay.dart';
import '../../ticket/models/photo_draft.dart';
import '../../ticket/widgets/ticket_photo.dart';

enum CapturePurpose {
  damage(
    title: 'Chụp chỗ hỏng',
    hint:
        'Chụp rõ chỗ hỏng, đứng cách khoảng một sải tay. Đừng chạm vào thiết '
        'bị.',
  ),
  repaired(
    title: 'Chụp sau khi sửa',
    hint: 'Chụp cùng góc với ảnh trước để người báo dễ so sánh.',
  );

  const CapturePurpose({required this.title, required this.hint});

  final String title;
  final String hint;
}

enum _Stage { starting, live, processing, review, blocked, unavailable }

/// Chụp ảnh, che mặt ngay trên máy rồi trả về [PhotoDraft].
///
/// Chụp chỗ hỏng có thêm bước xem lại; chụp sau khi sửa thì trả ảnh về luôn.
@RoutePage()
class CaptureScreen extends StatefulWidget {
  const CaptureScreen({super.key, required this.purpose});

  final CapturePurpose purpose;

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  late final AppLifecycleListener _lifecycle;
  CameraController? _camera;
  _Stage _stage = _Stage.starting;
  bool _torch = false;
  bool _opening = false;

  /// Ảnh chụp trong trang này. Rời trang mà không dùng thì xoá.
  PhotoDraft? _photo;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onInactive: _releaseCamera,
      onResume: () {
        if (_stage != _Stage.review && _stage != _Stage.processing) {
          _open(request: false);
        }
      },
    );
    _open();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _camera?.dispose();
    final photo = _photo;
    if (photo != null) unawaited(photoService.discard(photo));
    super.dispose();
  }

  void _releaseCamera() {
    final camera = _camera;
    if (camera == null || _stage == _Stage.processing) return;
    setState(() {
      _camera = null;
      _torch = false;
      if (_stage == _Stage.live) _stage = _Stage.starting;
    });
    camera.dispose();
  }

  /// Trả về false nếu chưa có quyền camera.
  Future<bool> _open({bool request = true}) async {
    if (_opening || _camera != null) return true;
    _opening = true;
    CameraController? camera;
    try {
      final granted = request
          ? await Permission.camera.request().isGranted
          : await Permission.camera.isGranted;
      if (!mounted) return granted;
      if (!granted) {
        setState(() => _stage = _Stage.blocked);
        return false;
      }
      final cameras = await availableCameras();
      camera = CameraController(
        cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        ),
        ResolutionPreset.high,
        enableAudio: false,
      );
      await camera.initialize();
      if (!mounted) {
        await camera.dispose();
        return true;
      }
      setState(() {
        _camera = camera;
        _torch = false;
        _stage = _Stage.live;
      });
    } catch (error) {
      logger.e('Cannot open camera: $error');
      await camera?.dispose();
      if (mounted) setState(() => _stage = _Stage.unavailable);
    } finally {
      _opening = false;
    }
    return true;
  }

  Future<void> _retryPermission() async {
    if (!await _open()) await DialogService.toast('Quyền camera vẫn đang tắt');
  }

  Future<void> _toggleTorch() async {
    final next = !_torch;
    try {
      await _camera?.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _torch = next);
    } catch (_) {
      await DialogService.toast('Máy này không có đèn');
    }
  }

  Future<void> _shoot() async {
    final camera = _camera;
    if (camera == null || _stage != _Stage.live) return;
    setState(() => _stage = _Stage.processing);
    try {
      final shot = await camera.takePicture();
      final photo = await photoService.importCapture(shot.path);
      if (!mounted) {
        await photoService.discard(photo);
        return;
      }
      _photo = photo;
      if (widget.purpose == CapturePurpose.repaired) {
        _finish(photo);
        return;
      }
      setState(() {
        _camera = null;
        _torch = false;
        _stage = _Stage.review;
      });
      await camera.dispose();
    } catch (error) {
      logger.e('Cannot take picture: $error');
      if (!mounted) return;
      setState(() => _stage = _Stage.live);
      await DialogService.toast('Chưa chụp được, hãy thử lại');
    }
  }

  void _finish(PhotoDraft photo) {
    _photo = null; // Trang gọi giữ ảnh từ đây.
    context.router.maybePop(photo);
  }

  Future<void> _retake() async {
    final photo = _photo;
    setState(() {
      _photo = null;
      _stage = _Stage.starting;
    });
    if (photo != null) await photoService.discard(photo);
    await _open();
  }

  Future<void> _mask(PhotoDraft photo) async {
    final masked = await context.router.push<PhotoDraft>(
      MaskRoute(photo: photo),
    );
    if (masked == null || !mounted) return;
    _finish(masked);
  }

  @override
  Widget build(BuildContext context) {
    void close() => context.router.maybePop();
    final title = widget.purpose.title;

    if (_stage == _Stage.blocked) {
      return CameraBlockedView(
        title: title,
        purpose: 'chụp ảnh',
        onBack: close,
        onRetry: _retryPermission,
        onOpenSettings: openAppSettings,
      );
    }

    final photo = _photo;
    if (_stage == _Stage.review && photo != null) {
      return CameraFrame(
        title: title,
        sheet: true,
        onClose: close,
        preview: Image.file(
          photoService.file(photo.result),
          fit: BoxFit.cover,
          semanticLabel: 'Ảnh vừa chụp',
        ),
        panel: _ReviewPanel(
          photo: photo,
          onUse: () => _finish(photo),
          onRetake: _retake,
          onMask: () => _mask(photo),
        ),
      );
    }

    return CameraFrame(
      title: title,
      onClose: close,
      torchOn: _stage == _Stage.live ? _torch : null,
      onTorch: _toggleTorch,
      preview: _CameraPreviewArea(camera: _camera, stage: _stage),
      panel: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 18,
        children: [
          Text(
            _stage == _Stage.processing
                ? 'Đang che mặt người trong ảnh...'
                : widget.purpose.hint,
            textAlign: TextAlign.center,
            style: ts(15, weight: FontWeight.w500, color: Colors.white),
          ),
          if (_stage == _Stage.unavailable)
            SecondaryButton.onDark('Thử lại', onPressed: _open)
          else
            _ShutterButton(onPressed: _stage == _Stage.live ? _shoot : null),
        ],
      ),
    );
  }
}

class _CameraPreviewArea extends StatelessWidget {
  const _CameraPreviewArea({required this.camera, required this.stage});

  final CameraController? camera;
  final _Stage stage;

  @override
  Widget build(BuildContext context) {
    final camera = this.camera;
    if (stage == _Stage.unavailable) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(
            'Không mở được camera. Hãy đóng app khác đang dùng camera rồi thử '
            'lại.',
            textAlign: TextAlign.center,
            style: ts(16, weight: FontWeight.w600, color: Colors.white),
          ),
        ),
      );
    }
    final previewSize = camera?.value.previewSize;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (camera != null && previewSize != null)
          ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                // Kích thước camera tính theo máy nằm ngang, app khoá màn dọc.
                width: previewSize.height,
                height: previewSize.width,
                child: CameraPreview(camera),
              ),
            ),
          ),
        if (stage != _Stage.live)
          const Center(
            child: CircularProgressIndicator(color: ColorName.secondary),
          ),
      ],
    );
  }
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.onPressed});

  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: 'Chụp',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: Opacity(
          opacity: onPressed == null ? 0.5 : 1,
          child: Container(
            width: 80,
            height: 80,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 4),
            ),
            child: const DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ColorName.secondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReviewPanel extends StatelessWidget {
  const _ReviewPanel({
    required this.photo,
    required this.onUse,
    required this.onRetake,
    required this.onMask,
  });

  final PhotoDraft photo;
  final VoidCallback onUse;
  final VoidCallback onRetake;
  final VoidCallback onMask;

  @override
  Widget build(BuildContext context) {
    final message = photo.faceCheckFailed
        ? 'Máy chưa tự che được khuôn mặt. Nếu trong ảnh có người, hãy bấm Che '
              'thêm trước khi gửi.'
        : photo.faces > 0
        ? 'Máy đã che ${photo.faces} khuôn mặt. Bạn có thể che thêm trước khi '
              'gửi.'
        : 'Máy không thấy khuôn mặt nào. Bạn có thể che thêm trước khi gửi.';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 12,
      children: [
        if (photo.faces > 0)
          const Align(
            alignment: Alignment.centerLeft,
            child: PhotoBadge('Đã che mặt'),
          ),
        Text(
          'Ảnh có rõ chỗ hỏng không?',
          style: ts(22, weight: FontWeight.w800, height: 1.35),
        ),
        Text(message, style: mutedStyle(15)),
        PrimaryButton('Dùng ảnh này', onPressed: onUse),
        Row(
          spacing: 10,
          children: [
            Expanded(child: SecondaryButton('Chụp lại', onPressed: onRetake)),
            Expanded(child: SecondaryButton('Che thêm', onPressed: onMask)),
          ],
        ),
      ],
    );
  }
}
