import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The in-app "reduce motion" switch, stored locally. The OS setting applies
/// even when this is off.
///
/// Later (after sign-in is wired) it is mirrored to the account's
/// `preferences.reducedMotion` — see DESIGN_SYSTEM.md §9.3.
class ReduceMotionCubit extends Cubit<bool> {
  ReduceMotionCubit(this._prefs) : super(_prefs.getBool(_key) ?? false);

  static const _key = 'reduce_motion';
  final SharedPreferences _prefs;

  Future<void> set(bool value) async {
    emit(value);
    await _prefs.setBool(_key, value);
  }
}
