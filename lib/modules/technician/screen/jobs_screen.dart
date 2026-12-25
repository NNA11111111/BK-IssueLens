import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../common/generated/colors.gen.dart';
import '../../../core/app/app_navigation.dart';
import '../../../core/app/app_router.dart';
import '../../../core/locators/locator.dart';
import '../../../core/services/dialog/dialog_service.dart';
import '../../../shared/themes/app_text_style.dart';
import '../../../shared/widgets/app_buttons.dart';
import '../../../shared/widgets/app_cards.dart';
import '../../../shared/widgets/app_page.dart';
import '../../report/widgets/choice_tiles.dart';
import '../../ticket/models/ticket_model.dart';
import '../../ticket/widgets/priority_badge.dart';
import '../cubit/jobs_cubit.dart';
import '../widgets/job_text.dart';

@RoutePage()
class JobsScreen extends StatefulWidget {
  const JobsScreen({super.key});

  @override
  State<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends State<JobsScreen> {
  static const _refreshEvery = Duration(seconds: 15);

  late final _timer = Timer.periodic(
    _refreshEvery,
    (_) => jobsCubit.refresh(),
  );
  late final _lifecycle = AppLifecycleListener(onResume: jobsCubit.refresh);

  @override
  void initState() {
    super.initState();
    unawaited(jobsCubit.open());
    _timer;
    _lifecycle;
  }

  @override
  void dispose() {
    _timer.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _logout() async {
    _timer.cancel();
    final appRouter = context.router;
    await authCubit.logout();
    appRouter.replaceAll([const MainRoute(), const TechnicianLoginRoute()]);
  }

  Future<void> _sessionEnded() async {
    await DialogService.toast('Phiên đăng nhập đã hết, hãy đăng nhập lại');
    await _logout();
  }

  void _open(TicketModel job) {
    jobsCubit.clearMessage();
    context.router.push(JobDetailRoute(code: job.code));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<JobsCubit, JobsState>(
      bloc: jobsCubit,
      listenWhen: (before, now) => now.signedOut && !before.signedOut,
      listener: (_, _) => _sessionEnded(),
      builder: (context, state) {
        final jobs = state.visible;
        return AppPage(
          pinnedHeader: CompactHeader(
            title: 'Việc của Tổ ${jobsCubit.team}',
            onBack: context.goHome,
            trailing: LinkButton(
              'Đăng xuất',
              fontSize: 14,
              color: Colors.white,
              padding: const EdgeInsets.only(left: 8),
              onPressed: _logout,
            ),
          ),
          onRefresh: jobsCubit.refresh,
          children: [
            EqualGrid(
              columns: 3,
              children: [
                for (final tab in JobTab.values)
                  ChoiceTile(
                    label: '${tab.label} (${state.count(tab)})',
                    minHeight: 48,
                    selected: tab == state.tab,
                    onPressed: () => jobsCubit.pickTab(tab),
                  ),
              ],
            ),
            if (state.message case final message?) NoticeBox(message),
            if (state.problem case final problem?) NoticeBox.danger(problem),
            if (jobs.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Text(
                  state.loading
                      ? 'Đang tải việc…'
                      : 'Không có việc nào ở mục này.',
                  textAlign: TextAlign.center,
                  style: mutedStyle(),
                ),
              )
            else
              Column(
                spacing: 10,
                children: [
                  for (final job in jobs)
                    _JobCard(job: job, onTap: () => _open(job)),
                ],
              ),
          ],
        );
      },
    );
  }
}

class _JobCard extends StatelessWidget {
  const _JobCard({required this.job, required this.onTap});

  final TicketModel job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(14),
      side: const BorderSide(color: ColorName.cardBorder),
    );
    return Material(
      color: ColorName.surfaceLight,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 8,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      job.roomCode,
                      style: ts(26, weight: FontWeight.w800, height: 1.3),
                    ),
                  ),
                  PriorityBadge(job.priority),
                ],
              ),
              Text(
                job.name,
                style: ts(17, weight: FontWeight.w600, height: 1.4),
              ),
              Text(job.jobMeta, style: mutedStyle(14)),
            ],
          ),
        ),
      ),
    );
  }
}
