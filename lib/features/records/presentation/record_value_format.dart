import '../../../core/catalog/catalog.dart';
import '../../../core/l10n/formatters.dart';
import '../domain/records_models.dart';

/// How one field value is shown. [text] is null when the value is empty
/// (the UI then shows the muted "—"); [ltr] marks emails, phones and URLs,
/// which are always left-to-right islands (DESIGN_SYSTEM.md §5.5).
class FieldDisplay {
  const FieldDisplay(this.text, {this.ltr = false});
  final String? text;
  final bool ltr;
}

/// Turns a wire value into display text, driven by the catalog's [FieldDef]
/// (one place for the parsing rules — DATA_MODELS.md §5). Presentation only:
/// it never validates or derives business values.
class FieldValueFormatter {
  const FieldValueFormatter({
    required this.catalog,
    required this.lang,
    required this.yes,
    required this.no,
  });

  final Catalog catalog;
  final String lang;
  final String yes;
  final String no;

  FieldDisplay format(FieldDef f, Object? value, RefIndex refs) {
    if (value == null || (value is String && value.isEmpty)) {
      return const FieldDisplay(null);
    }
    switch (f.type) {
      case FieldType.ref:
        final target = f.ref;
        final brief = target == null ? null : refs.lookup(target, value);
        return FieldDisplay(brief?.name);
      case FieldType.enumeration:
        final set = f.enumSet;
        return value is int && set != null
            ? FieldDisplay(catalog.stageLabel(set, value, lang))
            : const FieldDisplay(null);
      case FieldType.date:
        final d = DateTime.tryParse('$value');
        return FieldDisplay(d == null ? '$value' : AppFormatters.date(d, lang));
      case FieldType.datetime:
        final d = DateTime.tryParse('$value');
        return FieldDisplay(
          d == null
              ? '$value'
              : '${AppFormatters.date(d, lang)} · ${AppFormatters.time(d)}',
        );
      case FieldType.money:
        return value is num
            ? FieldDisplay(
                AppFormatters.money(value, lang, currency: catalog.currency),
              )
            : FieldDisplay('$value');
      case FieldType.percent:
        return value is num
            ? FieldDisplay('${AppFormatters.number(_trim(value))}%')
            : FieldDisplay('$value');
      case FieldType.number:
        return value is num
            ? FieldDisplay(AppFormatters.number(_trim(value)))
            : FieldDisplay('$value');
      case FieldType.rating:
        return FieldDisplay('$value / 5');
      case FieldType.boolean:
        return FieldDisplay(value == true ? yes : no);
      case FieldType.email:
      case FieldType.phone:
      case FieldType.url:
        return FieldDisplay('$value', ltr: true);
      case FieldType.file:
        return const FieldDisplay(null);
      case FieldType.files:
      case FieldType.items:
        return value is List && value.isNotEmpty
            ? FieldDisplay('${value.length}')
            : const FieldDisplay(null);
      case FieldType.text:
      case FieldType.textarea:
      case FieldType.time:
      case FieldType.role:
        return FieldDisplay('$value');
    }
  }

  static num _trim(num v) => v % 1 == 0 ? v.toInt() : v;
}
