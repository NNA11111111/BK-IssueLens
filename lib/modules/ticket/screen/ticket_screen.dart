import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/app/app_navigation.dart';
import '../../../core/locators/locator.dart';
import '../../../shared/widgets/load_page.dart';
import '../cubit/ticket_cubit.dart';
import '../models/ticket_model.dart';
import '../widgets/ticket_done_view.dart';
import '../widgets/ticket_progress_view.dart';

@RoutePage()
class TicketScreen extends StatelessWidget {
  const TicketScreen({super.key, @PathParam('code') required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TicketCubit(ticketRepository, code),
      child: BlocBuilder<TicketCubit, TicketState>(
        builder: (context, state) {
          final ticket = state.ticket;
          if (ticket == null) {
            return LoadPage(
              title: 'Phiếu',
              problem: state.problem,
              onBack: context.goHome,
              onRetry: context.read<TicketCubit>().load,
            );
          }
          return ticket.status == TicketStatus.done || ticket.canUndoReopen
              ? TicketDoneView(ticket: ticket)
              : TicketProgressView(ticket: ticket);
        },
      ),
    );
  }
}
