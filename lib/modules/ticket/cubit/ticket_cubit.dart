import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/mixin/cancelable_base_bloc.dart';
import '../../../core/services/api_service/api_client.dart';
import '../models/ticket_model.dart';
import '../repositories/ticket_repository.dart';

part 'ticket_state.dart';
part 'ticket_cubit.freezed.dart';

class TicketCubit extends Cubit<TicketState>
    with CancelableBaseBloc<TicketState> {
  TicketCubit(this._tickets, this.code)
    : super(TicketState(ticket: _tickets.find(code))) {
    _subscription = _tickets.watch().listen(
      (_) => emit(state.copyWith(ticket: _tickets.find(code))),
    );
    unawaited(load());
  }

  final TicketRepository _tickets;
  final String code;
  late final StreamSubscription<List<TicketModel>> _subscription;

  Future<void> load() async {
    emit(state.copyWith(problem: null));
    try {
      await _tickets.load(code);
    } catch (error) {
      emit(state.copyWith(problem: problemOf(error)));
    }
  }

  Future<void> setNotify(bool notify) => _tickets.setNotify(code, notify);

  Future<void> verify() => _tickets.verify(code);

  Future<void> reopen() => _tickets.reopen(code);

  Future<void> undoReopen() => _tickets.undoReopen(code);

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
