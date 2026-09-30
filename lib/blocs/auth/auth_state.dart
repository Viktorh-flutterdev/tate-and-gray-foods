import 'package:equatable/equatable.dart';

abstract class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

class AuthInitial extends AuthState {}

class AuthLoading extends AuthState {}

class Authenticated extends AuthState {
  final String uid;
  final bool requiresUnlock;
  const Authenticated(this.uid, {this.requiresUnlock = false});

  @override
  List<Object?> get props => [uid, requiresUnlock];
}

class Unverified extends AuthState {
  final String email;
  const Unverified(this.email);

  @override
  List<Object?> get props => [email];
}

class Unauthenticated extends AuthState {} // device has logged in before → show Login

class NewDevice extends AuthState {} // never used the app before → show Signup