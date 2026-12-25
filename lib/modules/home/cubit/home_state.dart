part of 'home_cubit.dart';

@freezed
abstract class HomeState with _$HomeState {
  const factory HomeState({RoomModel? room, @Default(false) bool notFound}) =
      _HomeState;
}
