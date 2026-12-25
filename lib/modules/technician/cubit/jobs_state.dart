part of 'jobs_cubit.dart';

enum JobTab {
  fresh('Mới giao'),
  doing('Đang sửa'),
  done('Đã xong');

  const JobTab(this.label);

  final String label;

  bool contains(TicketModel t) => switch (this) {
    fresh => t.status == TicketStatus.assigned,
    doing => t.status == TicketStatus.doing || t.status == TicketStatus.paused,
    done => t.status == TicketStatus.done,
  };
}

@freezed
abstract class JobsState with _$JobsState {
  const JobsState._();

  const factory JobsState({
    @Default(JobTab.fresh) JobTab tab,

    /// Mọi phiếu đã giao cho tổ.
    @Default(<TicketModel>[]) List<TicketModel> jobs,

    /// Kết quả thao tác vừa làm, hiện đầu danh sách.
    String? message,
  }) = _JobsState;

  int count(JobTab tab) => jobs.where(tab.contains).length;

  /// Phiếu mở lại lên đầu, rồi tới việc gấp. Việc đã xong thì mới nhất trước.
  List<TicketModel> get visible {
    final list = jobs.where(tab.contains).toList();
    if (tab == JobTab.done) {
      return list..sort((a, b) => b.closedAt!.compareTo(a.closedAt!));
    }
    return list..sort((a, b) {
      if (a.reopened != b.reopened) return a.reopened ? -1 : 1;
      final byPriority = a.priority.index.compareTo(b.priority.index);
      return byPriority != 0
          ? byPriority
          : a.reportedAt.compareTo(b.reportedAt);
    });
  }

  TicketModel? job(String code) {
    for (final t in jobs) {
      if (t.code == code) return t;
    }
    return null;
  }
}
