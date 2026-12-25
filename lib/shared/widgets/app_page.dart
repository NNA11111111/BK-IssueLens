import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../common/generated/colors.gen.dart';
import '../themes/app_text_style.dart';
import 'app_buttons.dart';
import 'line_icon.dart';

/// Bề rộng tối đa của nội dung, để trang không bị kéo giãn trên máy tính bảng.
const double kMaxContentWidth = 560;

/// Giới hạn bề rộng và canh giữa nội dung.
class ContentWidth extends StatelessWidget {
  const ContentWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.topCenter,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: kMaxContentWidth),
        child: SizedBox(width: double.infinity, child: child),
      ),
    );
  }
}

/// Khung chung của mọi trang: đầu trang xanh, nội dung cuộn, chân trang nằm
/// sát đáy khi nội dung ngắn và trôi theo nội dung khi nội dung dài.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    this.pinnedHeader,
    this.header,
    required this.children,
    this.footer = const [],
    this.gap = 18,
    this.footerGap = 10,
    this.centered = false,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
  });

  /// Đầu trang gọn, luôn đứng yên khi cuộn.
  final Widget? pinnedHeader;

  /// Đầu trang lớn, cuộn cùng nội dung.
  final Widget? header;
  final List<Widget> children;
  final List<Widget> footer;
  final double gap;
  final double footerGap;

  /// Đặt nội dung vào giữa khoảng trống (trang trống, trang xin quyền).
  final bool centered;
  final CrossAxisAlignment crossAxisAlignment;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    final main = ContentWidth(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: crossAxisAlignment,
          spacing: gap,
          children: children,
        ),
      ),
    );
    final foot = ContentWidth(
      child: Padding(
        padding: EdgeInsets.fromLTRB(20, 16, 20, 22 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          // Cột rỗng mà có spacing thì Flutter tính chiều cao bị âm.
          spacing: footer.isEmpty ? 0 : footerGap,
          children: footer,
        ),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: ColorName.backgroundLight,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: ColorName.backgroundLight,
        body: Column(
          children: [
            ?pinnedHeader,
            // Đầu trang lớn cuộn được, nền thanh trạng thái thì đứng yên để
            // giờ và pin luôn đọc được.
            if (header != null)
              Container(
                height: MediaQuery.paddingOf(context).top,
                color: ColorName.primary,
              ),
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: CustomScrollView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  slivers: [
                    if (header != null) SliverToBoxAdapter(child: header),
                    if (!centered) SliverToBoxAdapter(child: main),
                    SliverFillRemaining(
                      hasScrollBody: false,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          if (centered) ...[
                            const Spacer(),
                            main,
                            const Spacer(),
                          ],
                          foot,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Đầu trang gọn: nút quay lại, tiêu đề, phần phụ bên phải.
class CompactHeader extends StatelessWidget {
  const CompactHeader({
    super.key,
    required this.title,
    this.onBack,
    this.trailing,
  });

  final String title;
  final VoidCallback? onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ColorName.primary,
        border: Border(
          bottom: BorderSide(color: ColorName.secondary, width: 5),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        onBack == null ? 20 : 8,
        MediaQuery.paddingOf(context).top,
        20,
        0,
      ),
      child: ContentWidth(
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Row(
            spacing: 4,
            children: [
              if (onBack != null)
                LineIconButton(
                  LineIcons.back,
                  label: 'Quay lại',
                  onPressed: onBack!,
                ),
              Expanded(
                child: Semantics(
                  header: true,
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
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}

/// Đầu trang lớn: dòng nhỏ trên cùng, tiêu đề to, dòng mô tả.
class HeroHeader extends StatelessWidget {
  const HeroHeader({
    super.key,
    this.leading = 'BK-IssueLens',
    required this.trailing,
    required this.title,
    required this.subtitle,
    this.titleSize = 44,
  });

  final String leading;
  final String trailing;
  final String title;
  final String subtitle;
  final double titleSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: ColorName.primary,
        border: Border(
          bottom: BorderSide(color: ColorName.secondary, width: 8),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        20,
        20 + MediaQuery.paddingOf(context).top,
        20,
        26,
      ),
      child: ContentWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              spacing: 12,
              children: [
                Text(
                  leading,
                  style: ts(14, weight: FontWeight.w600, color: Colors.white),
                ),
                Expanded(
                  child: Text(
                    trailing,
                    textAlign: TextAlign.end,
                    style: ts(14, weight: FontWeight.w500, color: Colors.white),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),
            Semantics(
              header: true,
              child: Text(
                title,
                style: ts(
                  titleSize,
                  weight: FontWeight.w800,
                  height: 1.1,
                  spacing: -1,
                  color: Colors.white,
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(
              subtitle,
              style: ts(16, weight: FontWeight.w500, color: Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}
