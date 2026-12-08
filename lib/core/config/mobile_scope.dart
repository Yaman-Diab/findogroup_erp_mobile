/// Which catalog modules the app opens, in display order.
///
/// User decision (2026-12-08): start with Engineering & IT, Service desk,
/// Client accounts and Marketing — the modules circled on the web sidebar
/// screenshot. The fifth circled item at the bottom of that screenshot is
/// cut off and unidentified; it is **not** included until confirmed.
/// Everything else in the catalog stays hidden for now.
abstract final class MobileScope {
  static const List<String> modules = [
    'engineering',
    'support',
    'am',
    'marketing',
  ];

  static bool isEnabled(String moduleKey) => modules.contains(moduleKey);
}
