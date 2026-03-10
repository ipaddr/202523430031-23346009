import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthStateUninitialized extends AuthState {}

class AuthStateLoading extends AuthState {}

class AuthStateLoggedOut extends AuthState {}

class AuthStateLoggedIn extends AuthState {
  final User user;

  const AuthStateLoggedIn(this.user);

  @override
  List<Object?> get props => [user];
}
