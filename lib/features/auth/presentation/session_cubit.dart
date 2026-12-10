import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/auth_repository.dart';
import '../domain/auth_user.dart';

sealed class SessionState extends Equatable {
  const SessionState();
  @override
  List<Object?> get props => const [];
}

/// Start-up: no answer yet.
class SessionUnknown extends SessionState {
  const SessionUnknown();
}

class SessionSignedOut extends SessionState {
  const SessionSignedOut();
}

class SessionSignedIn extends SessionState {
  const SessionSignedIn(this.user);
  final AuthUser user;
  @override
  List<Object?> get props => [user];
}

/// App-scope session. The router's redirect reads it, and a single place
/// handles 401 so parallel failures cause one sign-out
/// (FLUTTER_ARCHITECTURE.md §8).
class SessionCubit extends Cubit<SessionState> {
  SessionCubit(this._auth) : super(const SessionUnknown());

  final AuthRepository _auth;

  Future<void> start() async {
    final user = await _auth.restore();
    emit(user == null ? const SessionSignedOut() : SessionSignedIn(user));
  }

  void signedIn(AuthUser user) => emit(SessionSignedIn(user));

  Future<void> signOut() async {
    await _auth.signOut();
    emit(const SessionSignedOut());
  }

  /// A 401 from anywhere: drop the session without waiting for the server.
  Future<void> unauthorized() async {
    if (state is SessionSignedOut) return;
    await signOut();
  }
}
