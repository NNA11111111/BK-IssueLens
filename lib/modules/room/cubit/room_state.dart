part of 'room_cubit.dart';

@freezed
abstract class RoomState with _$RoomState {
  const factory RoomState({
    RoomModel? room,
    @Default(<TicketModel>[]) List<TicketModel> issues,
    String? problem,
  }) = _RoomState;
}
