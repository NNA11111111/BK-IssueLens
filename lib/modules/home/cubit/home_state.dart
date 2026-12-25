part of 'home_cubit.dart';

@freezed
abstract class HomeState with _$HomeState {
  const factory HomeState({
    /// Phòng khớp với số vừa nhập.
    RoomModel? room,

    /// Đã nhập đủ số phòng nhưng không có trong đợt thí điểm.
    @Default(false) bool notFound,
  }) = _HomeState;
}
