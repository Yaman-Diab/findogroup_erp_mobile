import 'package:findogroup_erp_mobile/core/l10n/locale_holder.dart';
import 'package:findogroup_erp_mobile/core/mock/mock_config.dart';
import 'package:findogroup_erp_mobile/features/auth/data/mock_auth_repository.dart';
import 'package:findogroup_erp_mobile/features/auth/presentation/session_cubit.dart';
import 'package:findogroup_erp_mobile/features/auth/presentation/sign_in_cubit.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late MockAuthRepository auth;
  late SessionCubit session;
  late SignInCubit cubit;

  setUp(() async {
    LocaleHolder.code = 'en';
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    auth = MockAuthRepository(prefs, MockConfig.instant);
    session = SessionCubit(auth);
    cubit = SignInCubit(auth, session);
  });

  tearDown(() async {
    await cubit.close();
    await session.close();
  });

  test('starts unknown, then signed out when nothing is stored', () async {
    expect(session.state, isA<SessionUnknown>());
    await session.start();
    expect(session.state, isA<SessionSignedOut>());
  });

  test('a short password is a 422 shown under the email field', () async {
    await cubit.submit(
      email: 'a@b.co',
      password: '123',
      deviceName: 'test',
    );
    expect(cubit.state.submitting, isFalse);
    expect(cubit.state.emailError, contains('do not match'));
    expect(cubit.state.bannerMessage, isNull);
    expect(session.state, isNot(isA<SessionSignedIn>()));

    cubit.clearError();
    expect(cubit.state.failure, isNull);
  });

  test('the lock message follows the active language', () async {
    LocaleHolder.code = 'ar';
    await cubit.submit(
      email: 'locked@b.co',
      password: 'secret1',
      deviceName: 'test',
    );
    expect(cubit.state.emailError, contains('محاولات'));
  });

  test('valid credentials sign in and the session survives a restart',
      () async {
    await cubit.submit(
      email: 'Ziad@Example.com ',
      password: 'secret1',
      deviceName: 'test',
    );
    final state = session.state;
    expect(state, isA<SessionSignedIn>());
    expect((state as SessionSignedIn).user.email, 'ziad@example.com');
    expect(state.user.employee, isNotNull);

    final restarted = SessionCubit(auth);
    addTearDown(restarted.close);
    await restarted.start();
    expect(restarted.state, isA<SessionSignedIn>());

    await session.signOut();
    expect(session.state, isA<SessionSignedOut>());
    expect(await auth.restore(), isNull);
  });

  test('forgot password always answers with the same neutral message',
      () async {
    final a = await auth.forgotPassword('known@x.co');
    final b = await auth.forgotPassword('unknown@x.co');
    expect(a, b);
  });
}
