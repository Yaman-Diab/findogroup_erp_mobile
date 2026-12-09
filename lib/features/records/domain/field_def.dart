enum FieldType {
  text,
  longText,
  number,
  money,
  percent,
  date,
  time,
  enumChoice,
  relation,
  file,
  lineItems,
  email,
  phone,
  link,
}

final class FieldChoice {
  const FieldChoice({
    required this.value,
    required this.labelAr,
    required this.labelEn,
  });

  final int value;
  final String labelAr;
  final String labelEn;
}

final class FieldDef {
  const FieldDef({
    required this.key,
    required this.type,
    this.entityKey,
    this.choices = const [],
  }) : assert(type != FieldType.relation || entityKey != null);

  final String key;
  final FieldType type;
  final String? entityKey;
  final List<FieldChoice> choices;

  String labelKey(String entity) => 'field.$entity.$key';

  String choiceKey(String entity, int value) => 'choice.$entity.$key.$value';
}
