import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/mixin/cancelable_base_bloc.dart';
import '../../room/models/room_model.dart';
import '../../room/repositories/room_repository.dart';

part 'home_state.dart';
part 'home_cubit.freezed.dart';

class HomeCubit extends Cubit<HomeState> with CancelableBaseBloc<HomeState> {
  HomeCubit(this._rooms) : super(const HomeState());

  static const _roomCodeLength = 4;

  final RoomRepository _rooms;

  /// Tìm phòng ngay khi đang gõ. Chưa đủ 4 ký tự thì chưa báo lỗi, trừ khi
  /// người dùng bấm xong ([submitted]).
  void search(String input, {bool submitted = false}) {
    final code = RoomRepository.normalize(input);
    final room = _rooms.find(code);
    final complete = submitted
        ? code.isNotEmpty
        : code.length >= _roomCodeLength;
    emit(HomeState(room: room, notFound: room == null && complete));
  }
}
