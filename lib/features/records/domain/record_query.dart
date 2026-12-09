import 'package:equatable/equatable.dart';

enum SortDirection { asc, desc }

final class RecordQuery extends Equatable {
  const RecordQuery({
    this.q = '',
    this.statuses = const {},
    this.mine = false,
    this.filters = const {},
    this.from,
    this.to,
    this.sort = 'updated_at',
    this.dir = SortDirection.desc,
    this.page = 1,
    this.perPage = 20,
  });

  final String q;
  final Set<int> statuses;
  final bool mine;
  final Map<String, Object?> filters;
  final DateTime? from;
  final DateTime? to;
  final String sort;
  final SortDirection dir;
  final int page;
  final int perPage;

  RecordQuery copyWith({
    String? q,
    Set<int>? statuses,
    bool? mine,
    Map<String, Object?>? filters,
    DateTime? from,
    DateTime? to,
    bool clearDates = false,
    String? sort,
    SortDirection? dir,
    int? page,
    int? perPage,
  }) {
    return RecordQuery(
      q: q ?? this.q,
      statuses: statuses ?? this.statuses,
      mine: mine ?? this.mine,
      filters: filters ?? this.filters,
      from: clearDates ? from : from ?? this.from,
      to: clearDates ? to : to ?? this.to,
      sort: sort ?? this.sort,
      dir: dir ?? this.dir,
      page: page ?? this.page,
      perPage: perPage ?? this.perPage,
    );
  }

  @override
  List<Object?> get props => [
    q,
    statuses,
    mine,
    filters,
    from,
    to,
    sort,
    dir,
    page,
    perPage,
  ];
}
