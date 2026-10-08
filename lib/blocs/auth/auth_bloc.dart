import 'package:flutter_bloc/flutter_bloc.dart';
import 'auth_service.dart';
import 'biometric_service.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthService authService;
  final BiometricService biometricService;

  AuthBloc(this.authService, this.biometricService) : super(AuthInitial()) {
    on<AppStarted>(_onAppStarted);
    on<LoggedIn>(_onLoggedIn);
    on<SignedUp>(_onSignedUp);
    on<Verified>(_onVerified);
    on<LoggedOut>(_onLoggedOut);
  }

 Future<void> _onAppStarted(AppStarted event, Emitter<AuthState> emit) async {
  try {
    final result = await authService.checkAuthStatus();
    emit(await _mapResultToState(result, checkBiometric: true));
  } catch (_) {
    emit(Unauthenticated());
  }
}

Future<void> _onLoggedIn(LoggedIn event, Emitter<AuthState> emit) async {
  emit(AuthLoading());
  try {
    final result = await authService.checkAuthStatus();
    emit(await _mapResultToState(result, checkBiometric: false));
  } catch (_) {
    emit(Unauthenticated());
  }
}

  Future<void> _onSignedUp(SignedUp event, Emitter<AuthState> emit) async {
    await authService.markAccountOnDevice();
    emit(Unverified(event.email));
  }

  Future<void> _onVerified(Verified event, Emitter<AuthState> emit) async {
    final uid = authService.currentUser?.uid ?? '';
    emit(Authenticated(uid));
  }

  Future<void> _onLoggedOut(LoggedOut event, Emitter<AuthState> emit) async {
    await authService.signOut();
    emit(Unauthenticated());
  }

  Future<AuthState> _mapResultToState(AuthCheckResult result, {required bool checkBiometric}) async {
    switch (result) {
      case AuthCheckResult.authenticated:
        final requiresUnlock = checkBiometric ? await biometricService.isEnabled() : false;
        return Authenticated(authService.currentUser?.uid ?? '', requiresUnlock: requiresUnlock);
      case AuthCheckResult.unverified:
        return Unverified(authService.currentUser?.email ?? '');
      case AuthCheckResult.unauthenticated:
        return Unauthenticated();
      case AuthCheckResult.newDevice:
        return NewDevice();
    }
  }
}