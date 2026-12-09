import 'package:flutter_screenutil/flutter_screenutil.dart';

final class AppSpacing {
  const AppSpacing();

  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 10.0;
  static const md = 12.0;
  static const lg = 15.0;
  static const link = 16.0;
  static const xl = 20.0;
  static const xxl = 24.0;
  static const xxxl = 32.0;

  static const borderWidth = 0.8;
  static const highlightWidth = 1.0;
  static const touchTarget = 48.0;
  static const progressStroke = 2.0;
  static const skeletonRow = 64.0;
  static const paginationThreshold = 160.0;
  static const segmentWidth = 104.0;
  static const recordFactMinWidth = 132.0;
  static const boardGalleryHeight = 340.0;
  static const boardViewportFraction = 0.82;
  static const boardFeedbackWidth = 220.0;
  static const sidebarMaxWidth = 320.0;
  static const sidebarWidthFraction = 0.86;

  double scaled(double value) => value.w;
}
