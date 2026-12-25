import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/locators/locator.dart';
import '../cubit/ticket_cubit.dart';
import '../models/ticket_model.dart';
import '../widgets/ticket_done_view.dart';
import '../widgets/ticket_not_found.dart';
import '../widgets/ticket_progress_view.dart';

/// Theo dõi phiếu. Phiếu đã sửa xong hiện ảnh trước/sau và câu hỏi xác nhận.
@RoutePage()
class TicketScreen extends StatelessWidget {
  const TicketScreen({super.key, @PathParam('code') required this.code});

  final String code;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => TicketCubit(ticketRepository, code),
      child: BlocBuilder<TicketCubit, TicketModel?>(
        builder: (context, ticket) {
          if (ticket == null) return const TicketNotFound();
          return ticket.status == TicketStatus.done || ticket.canUndoReopen
              ? TicketDoneView(ticket: ticket)
              : TicketProgressView(ticket: ticket);
        },
      ),
    );
  }
}
