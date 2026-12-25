import 'dart:async';

import 'package:bloc/bloc.dart';

import '../../../common/mixin/cancelable_base_bloc.dart';
import '../models/ticket_model.dart';
import '../repositories/ticket_repository.dart';

/// Theo dõi một phiếu. State null nghĩa là không có phiếu này.
class TicketCubit extends Cubit<TicketModel?>
    with CancelableBaseBloc<TicketModel?> {
  TicketCubit(this._tickets, this.code) : super(_tickets.find(code)) {
    _subscription = _tickets.watch().listen((_) => emit(_tickets.find(code)));
  }

  final TicketRepository _tickets;
  final String code;
  late final StreamSubscription<List<TicketModel>> _subscription;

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
