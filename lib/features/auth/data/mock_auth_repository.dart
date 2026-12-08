import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/errors/failure.dart';
import '../../../core/l10n/locale_holder.dart';
import '../../../core/mock/mock_config.dart';
import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

/// MOCK — stands in for the Dio-backed repository (see STATUS.md → Direction).
///
/// Rules of this fake server, chosen to exercise the UI states:
/// - any well-formed email + a password of at least 6 characters signs in;
/// - a shorter password → 422 "credentials do not match" on `email`
///   (the real server never says which part was wrong);
/// - an email containing `locked` → the 5-failures lock message.
/// The session is kept in plain preferences — real tokens belong in secure
/// storage and are never mocked here.
class MockAuthRepository implements AuthRepository {
  MockAuthRepository(this._prefs, this._config);

  static const _userKey = 'mock_session_user';

  final SharedPreferences _prefs;
  final MockConfig _config;

  /// Fixed demo account (a project manager, so approvals exist on Home).
  static const AuthUser _demoUser = AuthUser(
    id: '01JDMOCK0000000000000USER1',
    code: 'USR-00007',
    name: 'زياد حسن',
    email: 'ziad@example.com',
    role: 'pm',
    roleLabel: 'مدير مشروع',
    employee: EmployeeRef(
      id: MockAuthRepository.demoEmployeeId,
      code: 'EMP-00012',
      name: 'زياد حسن',
      department: 'الهندسة',
    ),
  );

  static const String demoEmployeeId = '01JDMOCK00000000000EMPME01';

  @override
  Future<AuthUser?> restore() async {
    await _config.delay();
    final raw = _prefs.getString(_userKey);
    if (raw == null) return null;
    try {
      return AuthUser.fromJson(
        (jsonDecode(raw) as Map).cast<String, Object?>(),
      );
    } catch (_) {
      await _prefs.remove(_userKey);
      return null;
    }
  }

  @override
  Future<AuthUser> signIn({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    await _config.delay();
    final ar = LocaleHolder.isArabic;
    final normalized = email.trim().toLowerCase();

    if (normalized.contains('locked')) {
      final message = ar
          ? 'محاولات كثيرة. حاول مرة أخرى بعد 58 ثانية.'
          : 'Too many attempts. Try again in 58 seconds.';
      throw ValidationFailure(message, errors: {'email': [message]});
    }
    if (password.length < 6) {
      final message = ar
          ? 'بيانات الدخول غير مطابقة لسجلاتنا.'
          : 'These credentials do not match our records.';
      throw ValidationFailure(message, errors: {'email': [message]});
    }

    final user = AuthUser(
      id: _demoUser.id,
      code: _demoUser.code,
      name: _demoUser.name,
      email: normalized,
      role: _demoUser.role,
      roleLabel: ar ? _demoUser.roleLabel : 'Software Project Manager',
      employee: _demoUser.employee,
    );
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
    return user;
  }

  @override
  Future<void> signOut() async {
    await _config.delay();
    await _prefs.remove(_userKey);
  }

  @override
  Future<String> forgotPassword(String email) async {
    await _config.delay();
    return LocaleHolder.isArabic
        ? 'إذا كان البريد مسجلاً لدينا فستصلك رسالة لتعيين كلمة مرور جديدة.'
        : 'If that email is registered, a reset link is on its way.';
  }
}
