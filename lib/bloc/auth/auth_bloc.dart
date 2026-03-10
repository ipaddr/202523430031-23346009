import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../services/auth/auth_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService authService;

  AuthBloc(this.authService) : super(AuthStateLoggedOut()) {
    // INITIALIZE
    on<AuthEventInitialize>((event, emit) {
      final user = authService.currentUser;

      if (user != null) {
        emit(AuthStateLoggedIn(user));
      } else {
        emit(AuthStateLoggedOut());
      }
    });

    // LOGIN
    on<AuthEventLogin>((event, emit) async {
      emit(AuthStateLoading());

      try {
        final user = await authService.login(
          email: event.email,
          password: event.password,
        );

        if (user != null) {
          emit(AuthStateLoggedIn(user));
        } else {
          emit(AuthStateLoggedOut());
        }
      } catch (e) {
        emit(AuthStateLoggedOut());
      }
    });

    // REGISTER
    on<AuthEventRegister>((event, emit) async {
      emit(AuthStateLoading());

      try {
        final user = await authService.register(
          email: event.email,
          password: event.password,
        );

        if (user != null) {
          emit(AuthStateLoggedIn(user));
        } else {
          emit(AuthStateLoggedOut());
        }
      } catch (e) {
        emit(AuthStateLoggedOut());
      }
    });

    // LOGOUT
    on<AuthEventLogout>((event, emit) async {
      await authService.logout();

      emit(AuthStateLoggedOut());
    });
  }
}
