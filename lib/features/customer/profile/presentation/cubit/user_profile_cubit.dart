import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
// Explicitly import the customer auth datasource - not the admin one
import '../../../authentication/data/datasources/local/auth_local_datasource.dart'
as customer_auth_local;
import '../../../authentication/data/models/user_model.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;

enum UserProfileStatus { initial, loading, loaded, error }

class UserProfileState extends Equatable {
  final UserProfileStatus status;
  final UserModel? user;
  final String? errorMessage;

  const UserProfileState({
    this.status = UserProfileStatus.initial,
    this.user,
    this.errorMessage,
  });

  UserProfileState copyWith({
    UserProfileStatus? status,
    UserModel? user,
    String? errorMessage,
  }) {
    return UserProfileState(
      status: status ?? this.status,
      user: user ?? this.user,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, user, errorMessage];
}

class UserProfileCubit extends Cubit<UserProfileState> {
  // Use the customer auth local data source
  final customer_auth_local.AuthLocalDataSource _localDataSource;

  UserProfileCubit({
    required customer_auth_local.AuthLocalDataSource localDataSource
  }) : _localDataSource = localDataSource,
        super(const UserProfileState()) {
    // Set up auth state listener
    _setupAuthListener();

    // Load user profile when cubit is created
    loadUserProfile();
  }

  void _setupAuthListener() {
    firebase_auth.FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        clearUserProfile();
      } else {
        loadUserProfile();
      }
    });
  }

  Future<void> loadUserProfile() async {
    // Skip loading if already loaded
    if (state.status == UserProfileStatus.loaded && state.user != null) {
      return;
    }

    emit(state.copyWith(status: UserProfileStatus.loading));

    try {
      final user = await _localDataSource.getUser();

      if (user != null) {
        emit(state.copyWith(
          status: UserProfileStatus.loaded,
          user: user,
        ));
      } else {
        // Try getting Firebase user as fallback
        final firebaseUser = firebase_auth.FirebaseAuth.instance.currentUser;
        if (firebaseUser != null) {
          final simpleUser = UserModel.fromFirebaseUser(firebaseUser);
          emit(state.copyWith(
            status: UserProfileStatus.loaded,
            user: simpleUser,
          ));
        } else {
          emit(state.copyWith(
            status: UserProfileStatus.error,
            errorMessage: 'User not found',
          ));
        }
      }
    } catch (e) {
      emit(state.copyWith(
        status: UserProfileStatus.error,
        errorMessage: e.toString(),
      ));
    }
  }

  Future<void> refreshUserProfile() async {
    // Force a refresh by resetting status first
    emit(state.copyWith(status: UserProfileStatus.loading));
    await loadUserProfile();
  }

  void clearUserProfile() {
    emit(const UserProfileState());
  }

  // Clean up any resources when the cubit is closed
  @override
  Future<void> close() {
    // No need to unsubscribe from Firebase Auth since it's a global singleton
    return super.close();
  }
}