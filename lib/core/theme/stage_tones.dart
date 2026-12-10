import 'app_colors.dart';

/// Stage index → tone, reproduced from the web client
/// (`resources/js/lib/catalog.ts:139-157`, DESIGN_SYSTEM.md §4). The API does
/// not send colours. Unknown set or index falls back to gray, as on the web.
abstract final class StageTones {
  static const Map<String, List<StatusTone>> _tones = {
    'active': [StatusTone.ok, StatusTone.warn, StatusTone.info, StatusTone.gray],
    'tasks': [StatusTone.gray, StatusTone.info, StatusTone.ok],
    'deals': [
      StatusTone.gray,
      StatusTone.info,
      StatusTone.info,
      StatusTone.violet,
      StatusTone.warn,
      StatusTone.ok,
      StatusTone.bad,
    ],
    'tickets': [
      StatusTone.info,
      StatusTone.violet,
      StatusTone.info,
      StatusTone.warn,
      StatusTone.ok,
      StatusTone.gray,
    ],
    'approval': [
      StatusTone.gray,
      StatusTone.warn,
      StatusTone.ok,
      StatusTone.bad,
    ],
    'project': [
      StatusTone.gray,
      StatusTone.info,
      StatusTone.warn,
      StatusTone.bad,
      StatusTone.ok,
    ],
    'invoice': [
      StatusTone.gray,
      StatusTone.info,
      StatusTone.warn,
      StatusTone.ok,
    ],
    'adStatus': [
      StatusTone.ok,
      StatusTone.warn,
      StatusTone.info,
      StatusTone.gray,
    ],
    'leadTemp': [StatusTone.bad, StatusTone.warn, StatusTone.info],
    'leadFit': [StatusTone.ok, StatusTone.bad],
    'release': [
      StatusTone.gray,
      StatusTone.info,
      StatusTone.ok,
      StatusTone.bad,
    ],
    'priority': [
      StatusTone.gray,
      StatusTone.info,
      StatusTone.warn,
      StatusTone.bad,
    ],
    'health': [StatusTone.ok, StatusTone.warn, StatusTone.bad],
    'attendance': [StatusTone.ok, StatusTone.warn, StatusTone.info],
    'notification': [StatusTone.info, StatusTone.gray],
    'changes': [
      StatusTone.gray,
      StatusTone.violet,
      StatusTone.warn,
      StatusTone.ok,
      StatusTone.info,
      StatusTone.ok,
      StatusTone.gray,
    ],
    'creative': [
      StatusTone.gray,
      StatusTone.info,
      StatusTone.warn,
      StatusTone.ok,
    ],
  };

  static StatusTone of(String stageKey, int index) {
    final list = _tones[stageKey];
    if (list == null || index < 0 || index >= list.length) {
      return StatusTone.gray;
    }
    return list[index];
  }
}
