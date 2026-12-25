import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../common/generated/colors.gen.dart';
import 'app_buttons.dart';

/// Nút sao chép, đổi chữ để báo kết quả.
class CopyButton extends StatefulWidget {
  const CopyButton({
    super.key,
    required this.label,
    required this.text,
    this.borderColor = ColorName.primary,
  });

  final String label;
  final String text;
  final Color borderColor;

  @override
  State<CopyButton> createState() => _CopyButtonState();
}

class _CopyButtonState extends State<CopyButton> {
  String? _result;

  Future<void> _copy() async {
    String result;
    try {
      await Clipboard.setData(ClipboardData(text: widget.text));
      result = 'Đã sao chép';
    } catch (_) {
      result = 'Chưa chép được, hãy ghi lại mã phiếu';
    }
    if (mounted) setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: SecondaryButton(
        _result ?? widget.label,
        borderColor: widget.borderColor,
        onPressed: _copy,
      ),
    );
  }
}
