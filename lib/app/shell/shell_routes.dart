/// Routes the shell owns outside the catalog modules (the Attendance tab and
/// the More tab), and how the shell titles them and goes back from them.
abstract final class ShellRoutes {
  static const attendance = '/attendance';
  static const attendanceHistory = '/attendance/history';
  static const attendanceLeave = '/attendance/leave';
  static const more = '/more';
  static const search = '/search';

  /// The notifications list (a workspace item of the module registry).
  static const notifications = '/workspace/notifications';

  static const _titles = {
    attendance: 'attendance.title',
    attendanceHistory: 'attendance.history',
    attendanceLeave: 'attendance.leaves',
    more: 'bottom_nav.more',
    search: 'common.search',
  };

  static const _subtitles = {attendance: 'attendance.subtitle'};

  /// Pages that put the title inside their own scroll view, so it scrolls
  /// away with the content while the top bar stays (prototype: the
  /// `screen-head` lives in the scrolling `.screen`).
  static const _scrollingHeader = {attendance};

  static const _parents = {
    attendanceHistory: attendance,
    attendanceLeave: attendance,
  };

  /// Translation key of the header title for [path], if the shell owns it.
  static String? titleKey(String path) => _titles[path];

  /// Translation key of the line under the header title for [path], if any.
  static String? subtitleKey(String path) => _subtitles[path];

  /// Whether the page at [path] draws its own header in its scroll view.
  static bool pageOwnsHeader(String path) => _scrollingHeader.contains(path);

  /// Where the header's back button leads from [path] when there is no page
  /// to pop. Pages reached from the More tab fall back to it.
  static String parentOf(String path) => _parents[path] ?? more;
}
