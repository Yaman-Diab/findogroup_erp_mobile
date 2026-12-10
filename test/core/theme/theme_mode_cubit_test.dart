import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:findogroup_erp_mobile/core/theme/theme_mode_cubit.dart';

void main() {
  test('defaults to system and persists the chosen mode', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();

    final cubit = ThemeModeCubit(prefs);
    expect(cubit.state, ThemeMode.system);

    await cubit.set(ThemeMode.dark);
    expect(cubit.state, ThemeMode.dark);
    expect(ThemeModeCubit(prefs).state, ThemeMode.dark);
  });

  test('ignores an unknown stored value', () async {
    SharedPreferences.setMockInitialValues({'theme_mode': 'nonsense'});
    final prefs = await SharedPreferences.getInstance();
    expect(ThemeModeCubit(prefs).state, ThemeMode.system);
  });
}
