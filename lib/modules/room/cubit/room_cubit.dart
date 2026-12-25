import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/mixin/cancelable_base_bloc.dart';
import '../../../core/services/api_service/api_client.dart';
import '../../../core/services/dialog/dialog_service.dart';
import '../../ticket/models/ticket_model.dart';
import '../../ticket/repositories/ticket_repository.dart';
import '../models/room_model.dart';
import '../repositories/room_repository.dart';

part 'room_state.dart';
part 'room_cubit.freezed.dart';

class RoomCubit extends Cubit<RoomState> with CancelableBaseBloc<RoomState> {
  RoomCubit(this._rooms, this._tickets, this.code)
    : super(
        RoomState(
          room: _rooms.find(code),
          issues: TicketRepository.openInRoom(
            _tickets.all,
            RoomRepository.normalize(code),
          ),
        ),
      ) {
    _subscription = _tickets.watch().listen(
      (all) =>
          emit(state.copyWith(issues: TicketRepository.openInRoom(all, _code))),
    );
    unawaited(load());
  }

  final RoomRepository _rooms;
  final TicketRepository _tickets;
  final String code;
  late final StreamSubscription<List<TicketModel>> _subscription;

  String get _code => RoomRepository.normalize(code);

  Future<void> load() async {
    emit(state.copyWith(problem: null));
    try {
      final room = await _rooms.load(code);
      emit(state.copyWith(room: room));
    } catch (error) {
      emit(state.copyWith(problem: problemOf(error)));
    }
  }

  Future<void> toggleConfirm(TicketModel ticket) async {
    try {
      await _tickets.setConfirmed(ticket.code, !ticket.confirmedByMe);
    } catch (error) {
      await DialogService.toast(problemOf(error));
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
