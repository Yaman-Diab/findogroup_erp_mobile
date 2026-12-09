import 'package:equatable/equatable.dart';

final class RecordDto extends Equatable {
  RecordDto(Map<String, Object?> values) : values = _freezeMap(values);

  final Map<String, Object?> values;

  Object? operator [](String key) => values[key];

  String get id => text('id') ?? '';
  String get code => text('code') ?? '';
  String get name => text('name') ?? '';
  int get status => integer('status') ?? 0;
  int get lockVersion => integer('lock_version') ?? 0;
  DateTime? get createdAt => date('created_at');
  DateTime? get updatedAt => date('updated_at');

  String? text(String key) => switch (values[key]) {
    final String value => value,
    _ => null,
  };

  num? number(String key) => switch (values[key]) {
    final num value => value,
    final String value => num.tryParse(value),
    _ => null,
  };

  int? integer(String key) {
    final value = number(key);
    return value != null && value.isFinite && value == value.truncate()
        ? value.toInt()
        : null;
  }

  DateTime? date(String key) => DateTime.tryParse(text(key) ?? '');

  List<Map<String, Object?>> objects(String key) => switch (values[key]) {
    final List<Object?> entries => List.unmodifiable(
      entries.whereType<Map<String, Object?>>(),
    ),
    _ => const [],
  };

  RecordDto withValues(Map<String, Object?> patch) =>
      RecordDto({...values, ...patch});

  @override
  List<Object?> get props => [values];
}

Map<String, Object?> _freezeMap(Map<String, Object?> map) {
  return Map.unmodifiable(
    map.map((key, value) => MapEntry(key, _freezeValue(value))),
  );
}

Object? _freezeValue(Object? value) => switch (value) {
  final Map<String, Object?> map => _freezeMap(map),
  final List<Object?> list => List<Object?>.unmodifiable(
    list.map(_freezeValue),
  ),
  _ => value,
};
