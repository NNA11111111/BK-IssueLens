import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../core/locators/locator.dart';
import '../../../core/services/dialog/dialog_service.dart';
import '../../../core/utils/logger.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_page.dart';
import '../../ticket/models/photo_draft.dart';

/// Che thêm trong ảnh: chạm từng ô để tô kín.
@RoutePage()
class MaskScreen extends StatefulWidget {
  const MaskScreen({super.key, required this.photo});

  final PhotoDraft photo;

  @override
  State<MaskScreen> createState() => _MaskScreenState();
}

class _MaskScreenState extends State<MaskScreen> {
  late final Set<int> _cells = {...widget.photo.cells};
  bool _saving = false;

  Future<void> _done() async {
    setState(() => _saving = true);
    try {
      final masked = await photoService.maskCells(
        widget.photo,
        _cells.toList(),
      );
      if (mounted) await context.router.maybePop(masked);
    } catch (error) {
      logger.e('Cannot mask photo: $error');
      if (!mounted) return;
      setState(() => _saving = false);
      await DialogService.toast('Chưa che được ảnh, hãy thử lại');
    }
  }

  String get _intro {
    final photo = widget.photo;
    final auto = photo.faceCheckFailed
        ? 'Máy chưa tự che được khuôn mặt. '
        : photo.faces > 0
        ? 'Máy đã tự che ${photo.faces} khuôn mặt. '
        : 'Máy không thấy khuôn mặt nào. ';
    final targets = photo.faceCheckFailed
        ? 'khuôn mặt, thẻ sinh viên, màn hình hoặc giấy tờ.'
        : 'thẻ sinh viên, màn hình hoặc giấy tờ.';
    return '${auto}Chạm vào từng ô để che thêm $targets';
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      pinnedHeader: CompactHeader(
        title: 'Che thêm trong ảnh',
        onBack: () => context.router.maybePop(),
      ),
      footer: [PrimaryButton('Xong', loading: _saving, onPressed: _done)],
      children: [
        Text(_intro, style: ts(16)),
        Center(
          child: ConstrainedBox(
            // Hiện trọn ảnh, chừa chỗ cho phần còn lại của trang.
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * 0.52,
            ),
            child: AspectRatio(
              aspectRatio: widget.photo.aspectRatio,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.file(
                      photoService.file(widget.photo.base),
                      fit: BoxFit.fill,
                      semanticLabel: 'Ảnh hiện trường',
                    ),
                    _MaskGrid(
                      rows: widget.photo.rows,
                      cells: _cells,
                      onTap: _saving
                          ? null
                          : (cell) => setState(() {
                              if (!_cells.remove(cell)) _cells.add(cell);
                            }),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Row(
          spacing: 12,
          children: [
            Expanded(
              child: Text(
                _cells.isEmpty
                    ? 'Chưa che thêm ô nào'
                    : 'Đã che thêm ${_cells.length} ô',
                style: ts(15, weight: FontWeight.w600),
              ),
            ),
            SizedBox(
              width: 160,
              child: SecondaryButton(
                'Bỏ các ô đã che',
                minHeight: 44,
                fontSize: 14,
                onPressed: _cells.isEmpty || _saving
                    ? null
                    : () => setState(_cells.clear),
              ),
            ),
          ],
        ),
        Text(
          'Phần đã che bị xóa khỏi ảnh trước khi gửi. Không ai xem lại được, '
          'kể cả quản trị viên.',
          style: mutedStyle(14),
        ),
      ],
    );
  }
}

class _MaskGrid extends StatelessWidget {
  const _MaskGrid({
    required this.rows,
    required this.cells,
    required this.onTap,
  });

  final int rows;
  final Set<int> cells;
  final ValueChanged<int>? onTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (var row = 0; row < rows; row++)
          Expanded(
            child: Row(
              children: [
                for (var column = 0; column < PhotoDraft.columns; column++)
                  Expanded(child: _cell(row, column)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _cell(int row, int column) {
    final index = row * PhotoDraft.columns + column;
    final masked = cells.contains(index);
    return Semantics(
      button: true,
      selected: masked,
      label: 'Ô hàng ${row + 1}, cột ${column + 1}',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap == null ? null : () => onTap!(index),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: masked ? ColorName.maskCell : null,
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.55),
              width: 0.5,
            ),
          ),
          child: const SizedBox.expand(),
        ),
      ),
    );
  }
}
