part of 'ticket_cubit.dart';

@freezed
abstract class TicketState with _$TicketState {
  const factory TicketState({TicketModel? ticket, String? problem}) =
      _TicketState;
}
