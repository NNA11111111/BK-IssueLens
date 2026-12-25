import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/mixin/cancelable_base_bloc.dart';
import '../../room/repositories/room_repository.dart';
import '../models/ticket_model.dart';
import '../repositories/ticket_repository.dart';

part 'my_tickets_state.dart';
part 'my_tickets_cubit.freezed.dart';

class MyTicketsCubit extends Cubit<MyTicketsState>
    with CancelableBaseBloc<MyTicketsState> {
  MyTicketsCubit(this._tickets) : super(MyTicketsState(mine: _mine(_tickets))) {
    _subscription = _tickets.watch().listen(
      (_) => emit(state.copyWith(mine: _mine(_tickets))),
    );
  }

  /// Mã đủ dài gồm 4 ký tự số phòng và 4 chữ số.
  static const _codeLength = 8;

  final TicketRepository _tickets;
  late final StreamSubscription<List<TicketModel>> _subscription;

  static List<TicketModel> _mine(TicketRepository tickets) =>
      tickets.all.where((t) => t.mine).toList()
        ..sort((a, b) => b.reportedAt.compareTo(a.reportedAt));

  void search(String input, {bool submitted = false}) {
    final code = RoomRepository.normalize(input);
    final found = code.isEmpty ? null : _tickets.find(code);
    final complete = submitted ? code.isNotEmpty : code.length >= _codeLength;
    emit(state.copyWith(found: found, notFound: found == null && complete));
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
