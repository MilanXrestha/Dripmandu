import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/user.dart';
import '../../domain/usecases/sign_in_with_email_password.dart';
import '../../domain/usecases/sign_up_with_email_password.dart';
import '../../domain/usecases/sign_in_with_google.dart';
import '../../domain/usecases/sign_in_with_facebook.dart';
import '../../domain/usecases/sign_out.dart';
import '../../domain/usecases/reset_password.dart';
import '../../domain/usecases/get_auth_state.dart';
import '../../domain/usecases/verify_phone_number.dart';
import '../../domain/usecases/verify_otp.dart';
import '../../../../../core/error/failures.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final SignInWithEmailPassword signInWithEmailPassword;
  final SignUpWithEmailPassword signUpWithEmailPassword;
  final SignInWithGoogle signInWithGoogle;
  final SignInWithFacebook signInWithFacebook;
  final ResetPassword resetPassword;
  final SignOut signOut;
  final GetAuthState getAuthState;
  final VerifyPhoneNumber verifyPhoneNumber;
  final VerifyOTP verifyOTP;

  late StreamSubscription<User?> _authStateSubscription;

  AuthBloc({
    required this.signInWithEmailPassword,
    required this.signUpWithEmailPassword,
    required this.signInWithGoogle,
    required this.signInWithFacebook,
    required this.resetPassword,
    required this.signOut,
    required this.getAuthState,
    required this.verifyPhoneNumber,
    required this.verifyOTP,
  }) : super(const AuthInitial()) {
    on<AuthCheckStatusEvent>(_onAuthCheckStatus);
    on<SignInWithEmailPasswordEvent>(_onSignInWithEmailPassword);
    on<SignUpWithEmailPasswordEvent>(_onSignUpWithEmailPassword);
    on<SignInWithGoogleEvent>(_onSignInWithGoogle);
    on<SignInWithFacebookEvent>(_onSignInWithFacebook);
    on<ResetPasswordEvent>(_onResetPassword);
    on<SignOutEvent>(_onSignOut);
    on<VerifyPhoneNumberEvent>(_onVerifyPhoneNumber);
    on<VerifyOTPEvent>(_onVerifyOTP);


    _authStateSubscription = getAuthState().listen((user) {
      add(AuthCheckStatusEvent());
    });
  }

  @override
  Future<void> close() {
    _authStateSubscription.cancel();
    return super.close();
  }

  Future<void> _onAuthCheckStatus(
      AuthCheckStatusEvent event,
      Emitter<AuthState> emit,
      ) async {
    final user = await getAuthState().first;
    if (user != null) {
      emit(AuthAuthenticated(user: user));
    } else {
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onSignInWithEmailPassword(
      SignInWithEmailPasswordEvent event,
      Emitter<AuthState> emit,
      ) async {
    emit(const AuthLoading());
    try {
      final user = await signInWithEmailPassword(event.email, event.password);
      emit(AuthAuthenticated(user: user));
    } on AuthFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } on ServerFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onSignUpWithEmailPassword(
      SignUpWithEmailPasswordEvent event,
      Emitter<AuthState> emit,
      ) async {
    emit(const AuthLoading());
    try {
      final user = await signUpWithEmailPassword(
        event.email,
        event.password,
        event.displayName,
      );
      emit(AuthAuthenticated(user: user));
    } on AuthFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } on ServerFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onSignInWithGoogle(
      SignInWithGoogleEvent event,
      Emitter<AuthState> emit,
      ) async {
    emit(const AuthLoading());
    try {
      final user = await signInWithGoogle();
      emit(AuthAuthenticated(user: user));
    } on AuthFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } on ServerFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onSignInWithFacebook(
      SignInWithFacebookEvent event,
      Emitter<AuthState> emit,
      ) async {
    emit(const AuthLoading());
    try {
      final user = await signInWithFacebook();
      emit(AuthAuthenticated(user: user));
    } on AuthFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } on ServerFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onResetPassword(
      ResetPasswordEvent event,
      Emitter<AuthState> emit,
      ) async {
    emit(const AuthLoading());
    try {
      await resetPassword(event.email);
      emit(const AuthResetPasswordSent());
    } on AuthFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } on ServerFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onSignOut(
      SignOutEvent event,
      Emitter<AuthState> emit,
      ) async {
    try {
      

      // WAIT for sign out to complete
      await signOut();

      // Then emit unauthenticated state
      emit(const AuthUnauthenticated());

      
    } catch (e) {
      
      // Still emit unauthenticated even on error
      emit(const AuthUnauthenticated());
    }
  }

  Future<void> _onVerifyPhoneNumber(
      VerifyPhoneNumberEvent event,
      Emitter<AuthState> emit,
      ) async {
    emit(const AuthLoading());
    try {
      final completer = Completer<void>();

      await verifyPhoneNumber(
        phoneNumber: event.phoneNumber,
        verificationCompleted: (user) {
          if (!completer.isCompleted) {
            emit(AuthAuthenticated(user: user));
            completer.complete();
          }
        },
        verificationFailed: (e) {
          if (!completer.isCompleted) {
            emit(AuthError(message: e.toString()));
            completer.complete();
          }
        },
        codeSent: (verificationId, resendToken) {
          if (!completer.isCompleted) {
            emit(AuthPhoneCodeSent(
              verificationId: verificationId,
              resendToken: resendToken,
            ));
            completer.complete();
          }
        },
        codeAutoRetrievalTimeout: (verificationId) {
          if (!completer.isCompleted) completer.complete();
        },
      );

      await completer.future;
    } on AuthFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } on ServerFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }

  Future<void> _onVerifyOTP(
      VerifyOTPEvent event,
      Emitter<AuthState> emit,
      ) async {
    emit(const AuthLoading());
    try {
      final user = await verifyOTP(
        verificationId: event.verificationId,
        otp: event.otp,
      );
      emit(AuthAuthenticated(user: user));
    } on AuthFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } on ServerFailure catch (failure) {
      emit(AuthError(message: failure.message));
    } catch (e) {
      emit(AuthError(message: e.toString()));
    }
  }
}