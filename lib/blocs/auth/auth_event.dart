import 'package:equatable/equatable.dart';

abstract class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

class AppStarted extends AuthEvent {}

class LoggedIn extends AuthEvent {}

class SignedUp extends AuthEvent {
  final String email;
  const SignedUp(this.email);

  @override
  List<Object?> get props => [email];
}

class Verified extends AuthEvent {}

class LoggedOut extends AuthEvent {}