import 'package:flutter/widgets.dart';

abstract final class AppRadius {
  static const base = BorderRadiusDirectional.all(Radius.circular(17));
  static const _cardCorner = Radius.circular(28);
  static const card = BorderRadiusDirectional.all(_cardCorner);
  static const sheet = BorderRadiusDirectional.vertical(top: _cardCorner);
  static const button = BorderRadiusDirectional.all(Radius.circular(32));
  static const _pillCorner = Radius.circular(999);
  static const pill = BorderRadiusDirectional.all(_pillCorner);
  static const input = BorderRadius.all(_pillCorner);
}
