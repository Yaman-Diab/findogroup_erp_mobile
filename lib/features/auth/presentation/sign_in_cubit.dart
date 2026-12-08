import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/errors/failure.dart';
import '../domain/auth_repository.dart';
import 'session_cubit.dart';

class SignInState extends Equatable {
  const SignInState({this.submitting = false, this.failure});

  final bool submitting;
  final Failure? failure;

  /// Field error under the email field (the server reports bad credentials
  /// there), falling back to nothing so the banner shows the message.
  String? get emailError =>
      failure is ValidationFailure
          ? (failure! as ValidationFailure).firstError('email')
          : null;

  /// Message for a banner when it is not tied to a field.
  String? get bannerMessage =>
      failure == null || emailError != null ? null : failure!.message;

  @override
  List<Object?> get props => [submitting, failure];
}

class SignInCubit extends Cubit<SignInState> {
  SignInCubit(this._auth, this._session) : super(const SignInState());

  final AuthRepository _auth;
  final SessionCubit _session;

  /// [deviceName] is what the server shows under "signed-in devices".
  Future<void> submit({
    required String email,
    required String password,
    required String deviceName,
  }) async {
    if (state.submitting) return;
    emit(const SignInState(submitting: true));
    try {
      final user = await _auth.signIn(
        email: email,
        password: password,
        deviceName: deviceName,
      );
      emit(const SignInState());
      _session.signedIn(user);
    } on Failure catch (f) {
      emit(SignInState(failure: f));
    }
  }

  void clearError() {
    if (state.failure != null) emit(const SignInState());
  }
}
