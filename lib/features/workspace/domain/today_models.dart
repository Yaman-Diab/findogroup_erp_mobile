import 'package:equatable/equatable.dart';
import 'package:findo_erp/features/workspace/domain/attendance_today.dart';

/// `collection` of `GET /home`. Developers → `tasks`, designers → `requests`,
/// managers → `approvals`; anything else falls back to projects on the server.
enum HomeCollection {
  tasks('tasks'),
  requests('requests'),
  approvals('approvals'),
  projects('projects');

  const HomeCollection(this.wire);

  final String wire;

  static HomeCollection fromWire(Object? raw) => values.firstWhere(
    (value) => value.wire == raw,
    orElse: () => HomeCollection.projects,
  );
}

/// One element of `home.recommended`: a `Brief`, plus `subtitle` for
/// tasks/projects, or the `ApprovalRow` extras for approvals.
final class HomeItem extends Equatable {
  const HomeItem({
    required this.brief,
    this.subtitle,
    this.updatedAt,
    this.amount,
    this.requesterId,
  });

  factory HomeItem.fromJson(Map<String, Object?> json) => HomeItem(
    brief: Brief.fromJson(json),
    subtitle: json['subtitle'] is String ? json['subtitle']! as String : null,
    updatedAt: json['updated_at'] is String
        ? DateTime.tryParse(json['updated_at']! as String)
        : null,
    amount: json['amount'] is num ? (json['amount']! as num).toDouble() : null,
    requesterId: json['requester'] is String
        ? json['requester']! as String
        : null,
  );

  final Brief brief;
  final String? subtitle;
  final DateTime? updatedAt;
  final double? amount;
  final String? requesterId;

  @override
  List<Object?> get props => [brief, subtitle, updatedAt, amount, requesterId];
}

/// `GET /home` → `{ collection, recommended (≤ 3), bookmarks (≤ 12), pending }`.
final class HomeDesk extends Equatable {
  const HomeDesk({
    required this.collection,
    this.recommended = const [],
    this.bookmarks = const [],
    this.pending = 0,
  });

  factory HomeDesk.fromJson(Map<String, Object?> json) => HomeDesk(
    collection: HomeCollection.fromWire(json['collection']),
    recommended: _maps(json['recommended']).map(HomeItem.fromJson).toList(),
    bookmarks: _maps(json['bookmarks']).map(Brief.fromJson).toList(),
    pending: json['pending'] is int ? json['pending']! as int : 0,
  );

  final HomeCollection collection;
  final List<HomeItem> recommended;
  final List<Brief> bookmarks;

  /// Same number as `counts.approvals`.
  final int pending;

  @override
  List<Object?> get props => [collection, recommended, bookmarks, pending];
}

/// Numbers for the "Today" stat cards.
///
/// FAKE as one call — missing item 6. With the real API each number is the
/// `meta.total` of a list call with `per_page=1`:
/// - [tasksDueToday]: `GET /records/tasks?mine=1&filter[due]=<today>`
/// - [eventsToday]: `GET /calendar?from=<today>&to=<today>` (needs `view calendar`)
/// - [activeProjects]: `GET /records/projects?status=<open stages>`
/// - [teamTasks]: `GET /records/tasks?status=<open stages>`
///
/// `null` = not available to this account (403 / no permission).
final class TodayCounts extends Equatable {
  const TodayCounts({
    this.tasksDueToday,
    this.eventsToday,
    this.activeProjects,
    this.teamTasks,
  });

  final int? tasksDueToday;
  final int? eventsToday;
  final int? activeProjects;
  final int? teamTasks;

  @override
  List<Object?> get props => [
    tasksDueToday,
    eventsToday,
    activeProjects,
    teamTasks,
  ];
}

/// The manager's hero card: the most recently updated visible project and its
/// `progress` field (`GET /records/projects?sort=updated_at&dir=desc&per_page=1`).
final class FocusProject extends Equatable {
  const FocusProject({required this.brief, required this.progress});

  final Brief brief;

  /// 0…100.
  final int progress;

  @override
  List<Object?> get props => [brief, progress];
}

// FAKE (user decision 2026-12-11): no endpoint gives these yet.
final class TodayExtras extends Equatable {
  const TodayExtras({required this.recentFiles, required this.weeklyActivity});

  /// FAKE — missing item 4: "recent files" count.
  final int recentFiles;

  /// FAKE — missing item 5: seven values 0…100, oldest first.
  final List<int> weeklyActivity;

  @override
  List<Object?> get props => [recentFiles, weeklyActivity];
}

Iterable<Map<String, Object?>> _maps(Object? raw) =>
    raw is List ? raw.whereType<Map<String, Object?>>() : const [];
