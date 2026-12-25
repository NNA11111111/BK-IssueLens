import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../common/mixin/cancelable_base_bloc.dart';
import '../../ticket/models/ticket_model.dart';
import '../../ticket/repositories/ticket_repository.dart';

/// Danh sách lỗi đang chờ sửa của một phòng.
class RoomCubit extends Cubit<List<TicketModel>>
    with CancelableBaseBloc<List<TicketModel>> {
  RoomCubit(this._tickets, this.roomCode)
    : super(TicketRepository.openInRoom(_tickets.all, roomCode)) {
    _subscription = _tickets.watch().listen(
      (all) => emit(TicketRepository.openInRoom(all, roomCode)),
    );
  }

  final TicketRepository _tickets;
  final String roomCode;
  late final StreamSubscription<List<TicketModel>> _subscription;

  Future<void> toggleConfirm(TicketModel ticket) =>
      _tickets.setConfirmed(ticket.code, !ticket.confirmedByMe);

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
