import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/mixin/cancelable_base_bloc.dart';
import '../../../core/services/api_service/api_client.dart';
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
    unawaited(refresh());
  }

  static const _codeLength = 8;

  final TicketRepository _tickets;
  late final StreamSubscription<List<TicketModel>> _subscription;

  static List<TicketModel> _mine(TicketRepository tickets) =>
      tickets.all.where((t) => t.mine).toList()
        ..sort((a, b) => b.reportedAt.compareTo(a.reportedAt));

  String _code = '';

  Future<void> refresh() => _tickets.refreshMine();

  Future<void> search(String input, {bool submitted = false}) async {
    final code = _code = RoomRepository.normalize(input);
    final complete = submitted ? code.isNotEmpty : code.length >= _codeLength;
    if (!complete) return emit(state.copyWith(found: null, problem: null));
    TicketModel? found;
    String? problem;
    try {
      found = await _tickets.load(code);
    } on ApiException catch (error) {
      problem = error.status == 404 ? _unknownTicket : error.message;
    } catch (error) {
      problem = problemOf(error);
    }
    if (code == _code) emit(state.copyWith(found: found, problem: problem));
  }

  static const _unknownTicket =
      'Chưa thấy phiếu này. Mã gồm số phòng và 4 chữ số, ví dụ E201-0147.';

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
