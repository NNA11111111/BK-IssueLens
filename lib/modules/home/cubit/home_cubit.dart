import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../../common/mixin/cancelable_base_bloc.dart';
import '../../../core/services/api_service/api_client.dart';
import '../../room/models/room_model.dart';
import '../../room/repositories/room_repository.dart';

part 'home_state.dart';
part 'home_cubit.freezed.dart';

class HomeCubit extends Cubit<HomeState> with CancelableBaseBloc<HomeState> {
  HomeCubit(this._rooms) : super(const HomeState());

  static const _roomCodeLength = 4;

  final RoomRepository _rooms;
  String _code = '';

  Future<void> search(String input, {bool submitted = false}) async {
    final code = _code = RoomRepository.normalize(input);
    final complete = submitted
        ? code.isNotEmpty
        : code.length >= _roomCodeLength;
    if (!complete) return emit(const HomeState());
    HomeState result;
    try {
      result = HomeState(room: _rooms.find(code) ?? await _rooms.load(code));
    } on ApiException catch (error) {
      result = HomeState(
        problem: error.status == 404 ? _unknownRoom : error.message,
      );
    } catch (error) {
      result = HomeState(problem: problemOf(error));
    }
    if (code == _code) emit(result);
  }

  static const _unknownRoom =
      'Chưa có phòng này trong đợt thí điểm. Hãy kiểm tra lại số trên cửa, '
      'hoặc báo văn phòng khoa.';
}
