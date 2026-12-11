import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/theme/theme_context.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/tokens/app_spacing.dart';
import 'package:findo_erp/core/design_system/widgets/app_page_header.dart';
import 'package:findo_erp/core/design_system/widgets/app_toast.dart';
import 'package:findo_erp/core/design_system/widgets/error_state.dart';
import 'package:findo_erp/core/design_system/widgets/metric_tiles_row.dart';
import 'package:findo_erp/core/design_system/widgets/quick_tiles_grid.dart';
import 'package:findo_erp/core/design_system/widgets/section_header.dart';
import 'package:findo_erp/core/design_system/widgets/skeleton_list.dart';
import 'package:findo_erp/core/design_system/widgets/week_bars_card.dart';
import 'package:findo_erp/core/error/failure.dart';
import 'package:findo_erp/core/l10n/weekday_letter.dart';
import 'package:findo_erp/core/state/load_status.dart';
import 'package:findo_erp/features/workspace/domain/attendance_extras.dart';
import 'package:findo_erp/features/workspace/domain/attendance_today.dart';
import 'package:findo_erp/features/workspace/presentation/cubit/attendance_cubit.dart';
import 'package:findo_erp/features/workspace/presentation/widgets/shift_hero.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// The Attendance tab (prototype `attendance()`).
class AttendancePage extends StatelessWidget {
  const AttendancePage({
    super.key,
    required this.createCubit,
    this.onOpenLog,
    this.onOpenLeaves,
  });

  final AttendanceCubit Function() createCubit;
  final VoidCallback? onOpenLog;
  final VoidCallback? onOpenLeaves;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => createCubit()..load(),
      child: AttendanceView(onOpenLog: onOpenLog, onOpenLeaves: onOpenLeaves),
    );
  }
}

class AttendanceView extends StatefulWidget {
  const AttendanceView({super.key, this.onOpenLog, this.onOpenLeaves});

  final VoidCallback? onOpenLog;
  final VoidCallback? onOpenLeaves;

  @override
  State<AttendanceView> createState() => _AttendanceViewState();
}

class _AttendanceViewState extends State<AttendanceView> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The server clock moved on while the app was in the background.
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          unawaited(context.read<AttendanceCubit>().load(preserve: true)),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<AttendanceCubit>();
    return BlocBuilder<AttendanceCubit, AttendanceState>(
      builder: (context, state) {
        if (state.status == LoadStatus.loading) {
          return ListView(
            padding: _padding(context),
            children: const [_Header(), SkeletonList()],
          );
        }
        final today = state.today;
        if (today == null && state.failure is! Offline) {
          return Padding(
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: AppSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const _Header(),
                Expanded(
                  child: Center(
                    child: ErrorState(
                      title: context.tr(
                        state.failure?.messageKey ?? 'common.error_generic',
                      ),
                      onAction: cubit.load,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        final week = state.week;
        return RefreshIndicator(
          onRefresh: () => cubit.load(preserve: true),
          child: ListView(
            padding: _padding(context),
            children: [
              const _Header(),
              ShiftHero(
                state: state,
                onPunch: _punch,
                onRetry: cubit.load,
                onOpenLog: widget.onOpenLog,
                onOpenLeaves: widget.onOpenLeaves,
              ),
              if (today != null) ...[
                const SizedBox(height: AppSpacing.xl),
                SectionHeader(title: context.tr('attendance.shifts_title')),
                const SizedBox(height: AppSpacing.xs),
                _ShiftTimes(today: today),
              ],
              const SizedBox(height: AppSpacing.xs),
              QuickTilesGrid(
                items: [
                  QuickTileData(
                    icon: AppIcons.history,
                    label: context.tr('attendance.history'),
                    onTap: widget.onOpenLog,
                  ),
                  QuickTileData(
                    icon: AppIcons.leave,
                    label: context.tr('attendance.leaves'),
                    onTap: widget.onOpenLeaves,
                  ),
                ],
              ),
              if (week != null) ...[
                const SizedBox(height: AppSpacing.xs),
                _Week(week: week),
              ],
            ],
          ),
        );
      },
    );
  }

  EdgeInsetsGeometry _padding(BuildContext context) =>
      EdgeInsetsDirectional.fromSTEB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.xxl + context.bottomInset,
      );

  Future<void> _punch(PunchAction action) async {
    // One tap punches (user decision 2026-12-11: no confirm sheet). The
    // button is busy until the server answers, so a second tap is ignored.
    final checkIn = action == PunchAction.checkIn;
    final cubit = context.read<AttendanceCubit>();
    // No location fix yet: a geofenced office refuses with the server's
    // message, shown below (location package pending the user's approval).
    final accepted = await cubit.punch(action);
    if (!mounted) return;
    showAppToast(
      context,
      accepted
          ? context.tr(
              checkIn
                  ? 'attendance.checked_in_toast'
                  : 'attendance.checked_out_toast',
            )
          : _refusalText(cubit.state.punchFailure),
    );
    if (!accepted) cubit.dismissPunchFailure();
  }

  /// The server's own message on `action` when there is one, verbatim.
  String _refusalText(Failure? failure) => switch (failure) {
    Validation(:final fieldErrors) when fieldErrors['action'] != null =>
      context.tr(fieldErrors['action']!),
    final Failure f => context.tr(f.messageKey),
    null => context.tr('common.error_generic'),
  };
}

/// The page title: first item of the list, so it scrolls away with the
/// content while the shell's top bar stays (see `ShellRoutes.pageOwnsHeader`).
class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    return AppPageHeader(
      title: context.tr('attendance.title'),
      subtitle: context.tr('attendance.subtitle'),
      padding: const EdgeInsetsDirectional.only(
        top: AppSpacing.sm,
        bottom: AppSpacing.lg,
      ),
    );
  }
}

class _ShiftTimes extends StatelessWidget {
  const _ShiftTimes({required this.today});

  final AttendanceToday today;

  @override
  Widget build(BuildContext context) {
    return MetricTilesRow(
      items: [
        MetricTileData(
          icon: AppIcons.time,
          value: today.shiftStart.hhmm,
          label: context.tr('attendance.shift_start'),
        ),
        MetricTileData(
          icon: AppIcons.info,
          value: today.lateAfter.hhmm,
          label: context.tr('attendance.shift_late'),
          tint: MetricTint.pink,
        ),
        MetricTileData(
          icon: AppIcons.calendar,
          value: today.cutoff?.hhmm ?? '—',
          label: context.tr('attendance.shift_close'),
          tint: MetricTint.olive,
        ),
      ],
    );
  }
}

class _Week extends StatelessWidget {
  const _Week({required this.week});

  final AttendanceWeek week;

  @override
  Widget build(BuildContext context) {
    return WeekBarsCard(
      title: context.tr('attendance.weekly'),
      // FAKE (missing item 3): the percentages have no API source yet.
      summary: '${week.percent}%',
      highlightIndex: week.todayIndex,
      bars: [
        for (final day in week.days)
          WeekBar(
            label: context.tr(weekdayLetterKey(day.date)),
            ratio: day.ratio,
          ),
      ],
    );
  }
}
