import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../core/app/app_navigation.dart';
import '../../../core/app/app_router.dart';
import '../../../core/locators/locator.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/labeled_input.dart';
import '../../../shared/widgets/line_icon.dart';
import '../cubit/my_tickets_cubit.dart';
import '../models/ticket_model.dart';
import '../models/ticket_text.dart';

/// Phiếu gửi từ máy này và ô tìm phiếu bằng mã.
@RoutePage()
class MyTicketsScreen extends StatelessWidget {
  const MyTicketsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => MyTicketsCubit(ticketRepository),
      child: const _MyTicketsBody(),
    );
  }
}

class _MyTicketsBody extends StatefulWidget {
  const _MyTicketsBody();

  @override
  State<_MyTicketsBody> createState() => _MyTicketsBodyState();
}

class _MyTicketsBodyState extends State<_MyTicketsBody> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _open(TicketModel ticket) {
    FocusScope.of(context).unfocus();
    context.router.push(TicketRoute(code: ticket.code));
  }

  void _submit(String value) {
    final cubit = context.read<MyTicketsCubit>()
      ..search(value, submitted: true);
    final found = cubit.state.found;
    if (found != null) _open(found);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyTicketsCubit, MyTicketsState>(
      builder: (context, state) => AppPage(
        pinnedHeader: CompactHeader(
          title: 'Phiếu của tôi',
          onBack: () => context.router.maybePop(),
        ),
        footer: [LinkButton('Tìm phòng khác', onPressed: context.goHome)],
        children: [
          Text(
            'Phiếu bạn gửi từ máy này. Không cần tài khoản.',
            style: mutedStyle(15),
          ),
          if (state.mine.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Bạn chưa gửi phiếu nào từ máy này.',
                textAlign: TextAlign.center,
                style: mutedStyle(),
              ),
            )
          else
            Column(
              spacing: 10,
              children: [
                for (final ticket in state.mine)
                  _TicketRow(ticket: ticket, onTap: () => _open(ticket)),
              ],
            ),
          SectionCard(
            children: [
              Text('Tìm phiếu bằng mã', style: sectionTitleStyle),
              LabeledInput(
                label: 'Mã phiếu',
                hint: 'E201-0147',
                controller: _controller,
                textCapitalization: TextCapitalization.characters,
                textInputAction: TextInputAction.search,
                onChanged: context.read<MyTicketsCubit>().search,
                onSubmitted: _submit,
              ),
              if (state.found case final found?)
                SecondaryButton(
                  'Mở phiếu ${found.code}',
                  onPressed: () => _open(found),
                )
              else if (state.notFound)
                Text(
                  'Chưa thấy phiếu này. Mã gồm số phòng và 4 chữ số, ví dụ '
                  'E201-0147.',
                  style: ts(
                    14,
                    weight: FontWeight.w600,
                    color: ColorName.dangerText,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TicketRow extends StatelessWidget {
  const _TicketRow({required this.ticket, required this.onTap});

  final TicketModel ticket;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: ColorName.cardBorder),
    );
    return Material(
      color: ColorName.surfaceLight,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            spacing: 14,
            children: [
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 62),
                child: Text(
                  ticket.roomCode,
                  style: ts(20, weight: FontWeight.w800),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      ticket.name,
                      style: ts(16, weight: FontWeight.w600, height: 1.4),
                    ),
                    Text(
                      ticket.statusLabel,
                      style: ts(
                        14,
                        weight: FontWeight.w600,
                        color: ticket.status.isOpen
                            ? ColorName.primary
                            : ColorName.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const LineIcon(
                LineIcons.forward,
                color: ColorName.primary,
                size: 20,
                strokeWidth: 2,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
