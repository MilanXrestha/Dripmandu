import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../../core/storage/local/hive_manager.dart';
import '../../../../../core/constants/app_constants.dart';
import '../../domain/entities/auth_entity.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_event.dart';
import 'auth_state.dart';

/// Business Logic Component (BLoC) for handling authentication-related events and states.
class AuthBloc extends Bloc<AuthEvent, AuthState> {
  final AuthUseCases authUseCases;
  Timer? _autoLogoutTimer;
  static const Duration _autoLogoutDuration = Duration(hours: 1);

  /// Constructs an [AuthBloc] with required [AuthUseCases] dependency.
  AuthBloc({required this.authUseCases}) : super(const AuthState()) {
    on<CheckAuthStatusEvent>(_onCheckAuthStatus);
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
    on<AutoLogoutEvent>(_onAutoLogout);
    on<ResetAutoLogoutTimerEvent>(_onResetAutoLogoutTimer);
    on<UpdateUserDataEvent>(_onUpdateUserData);

    /// Loads the "remember me" preference during initialization.
    _loadRememberMePreference();
  }

  /// Loads the "remember me" preference and saved email from [SharedPreferences].
  Future<void> _loadRememberMePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rememberMe = prefs.getBool('remember_me') ?? false;
      if (rememberMe) {
        final savedEmail = prefs.getString('saved_email') ?? '';
        emit(state.copyWith(rememberMe: rememberMe, email: savedEmail));
      }
    } catch (e) {
      // Handle error silently
    }
  }

  /// Handles the [CheckAuthStatusEvent] to verify the current authentication status.
  Future<void> _onCheckAuthStatus(
    CheckAuthStatusEvent event,
    Emitter<AuthState> emit,
  ) async {
    emit(state.copyWith(status: AuthStatus.loading));

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString(AppConstants.prefsAuthTokenKey);
      final isAdmin = prefs.getBool(AppConstants.prefsIsAdminKey) ?? false;
      final isLoggedIn = token != null && token.isNotEmpty && isAdmin;

      if (isLoggedIn) {
        try {
          final user = await authUseCases.getCurrentUser();
          if (user != null) {
            emit(state.copyWith(status: AuthStatus.authenticated, user: user));
            _startAutoLogoutTimer();
          } else {
            emit(state.copyWith(status: AuthStatus.unauthenticated));
            await _clearAuthData();
          }
        } catch (e) {
          await _clearAuthData();
          emit(state.copyWith(status: AuthStatus.unauthenticated));
        }
      } else {
        emit(state.copyWith(status: AuthStatus.unauthenticated));
      }
    } catch (e) {
      emit(
        state.copyWith(status: AuthStatus.error, errorMessage: e.toString()),
      );
    }
  }

  /// Handles the [LoginEvent] to perform user login.
  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    emit(
      state.copyWith(
        status: AuthStatus.loading,
        email: event.email,
        password: event.password,
      ),
    );

    try {
      final user = await authUseCases.login(event.email, event.password);
      await _saveAuthenticationData(user);
      await _handleRememberMe(event.email);
      emit(
        state.copyWith(
          status: AuthStatus.authenticated,
          user: user,
          password: '',
        ),
      );
      _startAutoLogoutTimer();
    } catch (e) {
      emit(
        state.copyWith(status: AuthStatus.error, errorMessage: e.toString()),
      );
    }
  }

  /// Saves the "remember me" preference and email to [SharedPreferences].
  Future<void> _handleRememberMe(String email) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('remember_me', state.rememberMe);
      if (state.rememberMe) {
        await prefs.setString('saved_email', email);
      } else {
        await prefs.remove('saved_email');
      }
    } catch (e) {
      // Handle error silently
    }
  }

  /// Saves authentication data to [SharedPreferences] for router consistency.
  Future<void> _saveAuthenticationData(AuthEntity user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        AppConstants.prefsAuthTokenKey,
        user.token ?? 'admin_token_${DateTime.now().millisecondsSinceEpoch}',
      );
      await prefs.setBool(AppConstants.prefsIsAdminKey, user.isAdmin);
      await prefs.setBool(AppConstants.prefsAdminLoggedInKey, true);
      await prefs.setString(AppConstants.prefsUserIdKey, user.id);
      await prefs.setString(AppConstants.prefsAdminEmailKey, user.email);
      await prefs.setString(
        AppConstants.prefsUserRoleKey,
        user.userRole ?? 'admin',
      );
    } catch (e) {
      // Handle error silently
    }
  }

  /// Handles the [UpdateUserDataEvent] to update user data in the state.
  void _onUpdateUserData(UpdateUserDataEvent event, Emitter<AuthState> emit) {
    if (state.status == AuthStatus.authenticated && state.user != null) {
      final updatedUser = state.user!.copyWith(user: event.user);
      emit(state.copyWith(user: updatedUser));
      _saveUserDataToPrefs(updatedUser);
    }
  }

  /// Saves user data to [SharedPreferences].
  Future<void> _saveUserDataToPrefs(AuthEntity user) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_id', user.id);
      await prefs.setString('user_email', user.email);
      await prefs.setString('user_fullname', user.fullName);
      if (user.phone != null) {
        await prefs.setString('user_phone', user.phone!);
      }
      if (user.userRole != null) {
        await prefs.setString('user_role', user.userRole!);
      }
    } catch (e) {
      // Handle error silently
    }
  }

  /// Handles the [LogoutEvent] to log out the current user.
  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    emit(state.copyWith(status: AuthStatus.loading));

    try {
      _stopAutoLogoutTimer();
      await authUseCases.logout();
      await _clearAuthData();
      await _clearAllCache();
      final currentRememberMe = state.rememberMe;
      final currentEmail = currentRememberMe ? state.email : '';
      emit(
        AuthState(
          status: AuthStatus.unauthenticated,
          user: null,
          email: currentEmail,
          password: '',
          isPasswordVisible: false,
          rememberMe: currentRememberMe,
        ),
      );
    } catch (e) {
      try {
        _stopAutoLogoutTimer();
        await _clearAuthData();
        await _clearAllCache();
        emit(const AuthState(status: AuthStatus.unauthenticated));
      } catch (clearError) {
        emit(
          state.copyWith(
            status: AuthStatus.error,
            errorMessage:
                'Failed to logout completely: ${clearError.toString()}',
          ),
        );
      }
    }
  }

  /// Handles the [AutoLogoutEvent] to trigger an automatic logout.
  Future<void> _onAutoLogout(
    AutoLogoutEvent event,
    Emitter<AuthState> emit,
  ) async {
    add(LogoutEvent());
  }

  /// Handles the [ResetAutoLogoutTimerEvent] to reset the auto-logout timer.
  void _onResetAutoLogoutTimer(
    ResetAutoLogoutTimerEvent event,
    Emitter<AuthState> emit,
  ) {
    if (state.status == AuthStatus.authenticated) {
      _startAutoLogoutTimer();
    }
  }

  /// Starts the auto-logout timer with a predefined duration.
  void _startAutoLogoutTimer() {
    _stopAutoLogoutTimer();
    _autoLogoutTimer = Timer(_autoLogoutDuration, () {
      add(AutoLogoutEvent());
    });
  }

  /// Stops and clears the auto-logout timer.
  void _stopAutoLogoutTimer() {
    _autoLogoutTimer?.cancel();
    _autoLogoutTimer = null;
  }

  /// Clears authentication-related data from [SharedPreferences].
  Future<void> _clearAuthData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final authKeys = [
        AppConstants.prefsAuthTokenKey,
        AppConstants.prefsIsAdminKey,
        AppConstants.prefsAdminLoggedInKey,
        AppConstants.prefsUserIdKey,
        AppConstants.prefsUserRoleKey,
        AppConstants.prefsAdminEmailKey,
        'user_data',
        'user_id',
        'user_email',
        'user_fullname',
        'user_phone',
        'user_role',
        'refresh_token',
        'token_expiry',
        'last_login',
        'session_id',
      ];
      for (final key in authKeys) {
        await prefs.remove(key);
      }
    } catch (e) {
      // Handle error silently
    }
  }

  /// Clears all cache data using [HiveManager].
  Future<void> _clearAllCache() async {
    try {
      await HiveManager.clearAllData();
    } catch (e) {
      try {
        await _clearIndividualBoxes();
      } catch (fallbackError) {
        // Handle error silently
      }
    }
  }

  /// Clears individual Hive boxes as a fallback.
  Future<void> _clearIndividualBoxes() async {
    final boxNames = [
      HiveManager.dashboardBoxName,
      HiveManager.categoriesBoxName,
      HiveManager.usersBoxName,
      HiveManager.bannersBoxName,
      HiveManager.productsBoxName,
      HiveManager.ordersBoxName,
      HiveManager.reviewsBoxName,
      HiveManager.shortsBoxName,
      HiveManager.transactionsBoxName,
      HiveManager.reviewStatsBoxName,
      HiveManager.settingsBoxName,
      HiveManager.contentBoxName,
      HiveManager.timestampsBoxName,
    ];
    for (final boxName in boxNames) {
      try {
        await HiveManager.clearBox(boxName);
      } catch (e) {
        // Handle error silently
      }
    }
  }

  /// Updates the email field in the state.
  void updateEmail(String email) {
    emit(state.copyWith(email: email));
  }

  /// Updates the password field in the state.
  void updatePassword(String password) {
    emit(state.copyWith(password: password));
  }

  /// Toggles the visibility of the password field.
  void togglePasswordVisibility() {
    emit(state.copyWith(isPasswordVisible: !state.isPasswordVisible));
  }

  /// Toggles the "remember me" preference.
  void toggleRememberMe() {
    emit(state.copyWith(rememberMe: !state.rememberMe));
  }

  /// Resets the auto-logout timer on user activity.
  void trackUserActivity() {
    if (state.status == AuthStatus.authenticated) {
      add(ResetAutoLogoutTimerEvent());
    }
  }

  /// Checks if the user is authenticated.
  bool get isAuthenticated => state.status == AuthStatus.authenticated;

  /// Checks if the authentication process is loading.
  bool get isLoading => state.status == AuthStatus.loading;

  /// Checks if there is an error in the authentication state.
  bool get hasError => state.status == AuthStatus.error;

  /// Retrieves the current authenticated user.
  AuthEntity? get currentUser => state.user;

  /// Retrieves the current user's email.
  String? get currentUserEmail => state.user?.email;

  /// Retrieves the current user's role.
  String? get currentUserRole => state.user?.userRole;

  /// Checks if the current user is an admin.
  bool get isAdmin => state.user?.isAdmin ?? false;

  /// Clears the login form, preserving email if "remember me" is enabled.
  void clearForm() {
    emit(
      state.copyWith(
        email: state.rememberMe ? state.email : '',
        password: '',
        isPasswordVisible: false,
        errorMessage: null,
      ),
    );
  }

  /// Clears any error message in the state.
  void clearError() {
    emit(state.copyWith(errorMessage: null));
  }

  /// Forces a logout with an optional reason.
  void forceLogout({String? reason}) {
    add(LogoutEvent());
  }

  /// Refreshes the current user's data.
  Future<void> refreshUserData() async {
    if (state.status == AuthStatus.authenticated) {
      try {
        final user = await authUseCases.getCurrentUser();
        if (user != null) {
          emit(state.copyWith(user: user));
        } else {
          forceLogout(reason: 'User data refresh failed');
        }
      } catch (e) {
        forceLogout(reason: 'Error refreshing user data');
      }
    }
  }

  /// Validates the current session.
  Future<bool> validateSession() async {
    if (state.status != AuthStatus.authenticated) {
      return false;
    }
    try {
      final isValid = await authUseCases.checkAuthStatus();
      if (!isValid) {
        forceLogout(reason: 'Session validation failed');
        return false;
      }
      return true;
    } catch (e) {
      forceLogout(reason: 'Session validation error');
      return false;
    }
  }

  /// Cleans up resources when the BLoC is closed.
  @override
  Future<void> close() {
    _stopAutoLogoutTimer();
    return super.close();
  }

  /// Handles state changes, clearing the password after successful authentication.
  @override
  void onChange(Change<AuthState> change) {
    super.onChange(change);
    if (change.currentState.status == AuthStatus.loading &&
        change.nextState.status == AuthStatus.authenticated) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (state.password.isNotEmpty) {
          emit(state.copyWith(password: ''));
        }
      });
    }
  }

  /// Handles event-to-state transitions.
  @override
  void onTransition(Transition<AuthEvent, AuthState> transition) {
    super.onTransition(transition);
  }
}
