import 'package:easy_localization/easy_localization.dart';
import 'package:findo_erp/core/design_system/tokens/app_icons.dart';
import 'package:findo_erp/core/design_system/widgets/hero_card.dart';
import 'package:findo_erp/features/workspace/domain/attendance_today.dart';
import 'package:findo_erp/features/workspace/presentation/cubit/attendance_cubit.dart';
import 'package:flutter/material.dart';

/// The shift card of the Attendance and Today tabs: reads [AttendanceState]
/// and renders a [HeroCard]. It decides nothing; the phase comes from the
/// server's answer.
class ShiftHero extends StatelessWidget {
  const ShiftHero({
    super.key,
    required this.state,
    required this.onPunch,
    required this.onRetry,
    this.onOpenLog,
    this.onOpenLeaves,
  });

  final AttendanceState state;
  final ValueChanged<PunchAction> onPunch;
  final VoidCallback onRetry;
  final VoidCallback? onOpenLog;
  final VoidCallback? onOpenLeaves;

  static const punchKey = ValueKey('shift-hero-punch');

  @override
  Widget build(BuildContext context) {
    final today = state.today;
    final phase = state.phase;
    final time = state.shownTime;
    if (today == null || phase == null || time == null) {
      return HeroCard(
        icon: AppIcons.time,
        eyebrow: context.tr('attendance.today_shift'),
        badge: context.tr('attendance.status.offline'),
        badgeTone: HeroBadgeTone.attention,
        value: '--:--',
        message: context.tr('attendance.message.offline'),
        primary: HeroAction(
          label: context.tr('common.retry'),
          icon: AppIcons.time,
          onPressed: onRetry,
        ),
      );
    }

    final action = state.nextAction;
    final log = onOpenLog == null
        ? null
        : HeroAction(label: context.tr('attendance.log'), onPressed: onOpenLog);
    final primary = switch (action) {
      final PunchAction a => HeroAction(
        key: punchKey,
        label: context.tr(switch (a) {
          PunchAction.checkIn => 'attendance.check_in',
          PunchAction.checkOut => 'attendance.check_out',
        }),
        icon: AppIcons.time,
        busy: state.punching,
        onPressed: () => onPunch(a),
      ),
      null when phase == ShiftPhase.onLeave && onOpenLeaves != null =>
        HeroAction(
          label: context.tr('attendance.view_leaves'),
          icon: AppIcons.leave,
          onPressed: onOpenLeaves,
        ),
      null when onOpenLog != null => HeroAction(
        label: context.tr('attendance.view_log'),
        icon: AppIcons.history,
        onPressed: onOpenLog,
      ),
      null => null,
    };

    return HeroCard(
      icon: AppIcons.time,
      eyebrow: context.tr('attendance.today_shift'),
      badge: context.tr(_statusKey(phase)),
      badgeTone: switch (phase) {
        ShiftPhase.late ||
        ShiftPhase.early ||
        ShiftPhase.cutoff => HeroBadgeTone.attention,
        _ => HeroBadgeTone.calm,
      },
      value: time.hhmm,
      valueSemantics: context.tr(
        'attendance.time_semantics',
        namedArgs: {'time': time.hhmm},
      ),
      message: _message(context, today, phase),
      primary: primary,
      secondary: action == null ? null : log,
    );
  }

  String? _message(
    BuildContext context,
    AttendanceToday today,
    ShiftPhase phase,
  ) {
    if (state.needsLocation && state.nextAction == PunchAction.checkIn) {
      return context.tr('attendance.message.location');
    }
    final opens = today.opens;
    final cutoff = today.cutoff;
    final record = today.record;
    return switch (phase) {
      ShiftPhase.ready when opens != null && cutoff != null => context.tr(
        'attendance.window',
        namedArgs: {'from': opens.hhmm, 'to': cutoff.hhmm},
      ),
      ShiftPhase.ready => null,
      ShiftPhase.early => context.tr(
        'attendance.message.early',
        namedArgs: {'time': opens?.hhmm ?? ''},
      ),
      ShiftPhase.late => context.tr(
        'attendance.message.late',
        namedArgs: {'time': today.lateAfter.hhmm},
      ),
      ShiftPhase.checkedIn => context.tr('attendance.message.checked_in'),
      ShiftPhase.completed => context.tr(
        'attendance.message.completed',
        namedArgs: {
          'in': record?.checkIn?.hhmm ?? '',
          'out': record?.checkOut?.hhmm ?? '',
        },
      ),
      ShiftPhase.cutoff => context.tr(
        'attendance.message.cutoff',
        namedArgs: {'time': cutoff?.hhmm ?? ''},
      ),
      ShiftPhase.onLeave => context.tr('attendance.message.on_leave'),
    };
  }

  static String _statusKey(ShiftPhase phase) => switch (phase) {
    ShiftPhase.onLeave => 'attendance.status.on_leave',
    ShiftPhase.early => 'attendance.status.early',
    ShiftPhase.ready => 'attendance.status.ready',
    ShiftPhase.late => 'attendance.status.late',
    ShiftPhase.checkedIn => 'attendance.status.checked_in',
    ShiftPhase.completed => 'attendance.status.completed',
    ShiftPhase.cutoff => 'attendance.status.cutoff',
  };
}
