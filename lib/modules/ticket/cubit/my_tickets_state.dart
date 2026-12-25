part of 'my_tickets_cubit.dart';

@freezed
abstract class MyTicketsState with _$MyTicketsState {
  const factory MyTicketsState({
    required List<TicketModel> mine,

    TicketModel? found,
    @Default(false) bool notFound,
  }) = _MyTicketsState;
}
