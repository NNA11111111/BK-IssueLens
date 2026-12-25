import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app/app_navigation.dart';
import '../../../core/app/app_router.dart';
import '../../../data/local/shared_prefs/storage.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/labeled_input.dart';
import '../../../shared/widgets/line_icon.dart';
import '../cubit/home_cubit.dart';

class HomeBody extends StatefulWidget {
  const HomeBody({super.key});

  @override
  State<HomeBody> createState() => _HomeBodyState();
}

class _HomeBodyState extends State<HomeBody> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _openRoom(String code) {
    FocusScope.of(context).unfocus();
    context.goToRoom(code);
  }

  void _submit(String value) {
    final cubit = context.read<HomeCubit>()..search(value, submitted: true);
    final room = cubit.state.room;
    if (room != null) _openRoom(room.code);
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      header: const HeroHeader(
        trailing: 'ĐH Bách khoa Đà Nẵng',
        title: 'Bạn đang ở phòng nào?',
        titleSize: 38,
        subtitle: 'Quét mã QR dán ở cửa phòng để bắt đầu.',
      ),
      footerGap: 4,
      footer: [
        LinkButton(
          'Xem phiếu của tôi',
          onPressed: () => context.router.push(const MyTicketsRoute()),
        ),
        LinkButton(
          'Dữ liệu của bạn được dùng thế nào?',
          onPressed: () => context.router.push(const PrivacyRoute()),
        ),
        LinkButton(
          'Dành cho kỹ thuật viên',
          onPressed: () => context.router.push(
            Storage.isLoggedIn
                ? const JobsRoute()
                : const TechnicianLoginRoute(),
          ),
        ),
      ],
      children: [
        PrimaryButton(
          'Quét mã QR',
          icon: LineIcons.scan,
          minHeight: 64,
          onPressed: () => context.router.push(const ScanRoute()),
        ),
        SectionCard(
          children: [
            Text('Không quét được mã?', style: sectionTitleStyle),
            LabeledInput(
              label: 'Nhập số phòng ghi trên cửa',
              hint: 'Ví dụ: E201',
              controller: _controller,
              fontWeight: FontWeight.w700,
              textCapitalization: TextCapitalization.characters,
              textInputAction: TextInputAction.go,
              onChanged: context.read<HomeCubit>().search,
              onSubmitted: _submit,
            ),
            BlocBuilder<HomeCubit, HomeState>(
              builder: (context, state) {
                final room = state.room;
                if (room != null) {
                  return Column(
                    spacing: 12,
                    children: [
                      NoticeBox(
                        'Phòng ${room.code}, khu ${room.block}, '
                        'tầng ${room.floor}',
                      ),
                      PrimaryButton(
                        'Mở trang phòng ${room.code}',
                        minHeight: 52,
                        onPressed: () => _openRoom(room.code),
                      ),
                    ],
                  );
                }
                if (state.notFound) {
                  return const NoticeBox.danger(
                    'Chưa có phòng này trong đợt thí điểm. Hãy kiểm tra lại '
                    'số trên cửa, hoặc báo văn phòng khoa.',
                  );
                }
                return Text(
                  'Đợt thí điểm chỉ có một số phòng học.',
                  style: mutedStyle(14),
                );
              },
            ),
          ],
        ),
      ],
    );
  }
}
