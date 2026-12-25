part of 'my_tickets_cubit.dart';

@freezed
abstract class MyTicketsState with _$MyTicketsState {
  const factory MyTicketsState({
    /// Phiếu gửi từ máy này, mới nhất trước.
    required List<TicketModel> mine,

    /// Phiếu khớp với mã đang nhập.
    TicketModel? found,
    @Default(false) bool notFound,
  }) = _MyTicketsState;
}
