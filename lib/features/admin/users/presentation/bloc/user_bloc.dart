import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

import '../../domain/entities/user_entity.dart';
import '../../domain/usecases/user_usecases.dart';

part 'user_event.dart';
part 'user_state.dart';

enum UserOperation {
  none,
  create,
  update,
  delete,
  roleChange,
  profilePhotoUpdate,
  passwordChange
}

class UserBloc extends Bloc<UserEvent, UserState> {
  final UserUseCases userUseCases;

  UserBloc({required this.userUseCases}) : super(UserInitial()) {
    on<LoadUsersEvent>(_onLoadUsers);
    on<GetUserEvent>(_onGetUser);
    on<SetUserEvent>(_onSetUser);
    on<SetUsersEvent>(_onSetUsers);
    on<RefreshUsersEvent>(_onRefreshUsers);
    on<UpdateUserRoleEvent>(_onUpdateUserRole);
    on<DeleteUserEvent>(_onDeleteUser);
    on<UpdateProfilePhotoEvent>(_onUpdateProfilePhoto);
    on<UpdateUserProfileEvent>(_onUpdateUserProfile);
    on<UpdateUserPasswordEvent>(_onUpdateUserPassword);
  }

  Future<void> _onLoadUsers(
      LoadUsersEvent event,
      Emitter<UserState> emit,
      ) async {
    emit(UserLoading());
    try {
      final users = await userUseCases.getUsers();
      emit(UsersLoaded(users));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onGetUser(
      GetUserEvent event,
      Emitter<UserState> emit,
      ) async {
    emit(UserLoading());
    try {
      final user = await userUseCases.getUserById(event.id);
      emit(UserLoaded(user));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  void _onSetUser(
      SetUserEvent event,
      Emitter<UserState> emit,
      ) {
    emit(UserLoaded(event.user));
  }

  void _onSetUsers(
      SetUsersEvent event,
      Emitter<UserState> emit,
      ) {
    emit(UsersLoaded(event.users));
  }

  Future<void> _onRefreshUsers(
      RefreshUsersEvent event,
      Emitter<UserState> emit,
      ) async {
    final currentState = state;
    try {
      final users = await userUseCases.getUsers();
      emit(UsersLoaded(users));
    } catch (e) {
      if (currentState is UsersLoaded) {
        // Keep the current users if refresh fails
        emit(currentState);
      } else {
        emit(UserError(e.toString()));
      }
    }
  }

  Future<void> _onUpdateUserRole(
      UpdateUserRoleEvent event,
      Emitter<UserState> emit,
      ) async {
    emit(UserLoading());
    try {
      final user = await userUseCases.updateUserRole(event.id, event.role);
      emit(UserLoaded(user));
      emit(UserOperationSuccess(
        'User role updated successfully',
        operation: UserOperation.roleChange,
      ));

      // Refresh the users list
      try {
        final users = await userUseCases.getUsers();
        emit(UsersLoaded(users));
      } catch (_) {
        // Ignore error during refresh
      }
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onDeleteUser(
      DeleteUserEvent event,
      Emitter<UserState> emit,
      ) async {
    emit(UserLoading());
    try {
      final success = await userUseCases.deleteUser(event.id);
      if (success) {
        emit(UserOperationSuccess(
          'User deleted successfully',
          operation: UserOperation.delete,
        ));

        // Refresh the users list
        try {
          final users = await userUseCases.getUsers();
          emit(UsersLoaded(users));
        } catch (_) {
          // Ignore error during refresh
        }
      } else {
        emit(const UserError('Failed to delete user'));
      }
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onUpdateProfilePhoto(
      UpdateProfilePhotoEvent event,
      Emitter<UserState> emit,
      ) async {
    emit(UserLoading());
    try {
      final user = await userUseCases.updateProfilePhoto(
        event.userId,
        event.imagePath,
      );
      emit(UserLoaded(user));
      emit(UserOperationSuccess(
        'Profile photo updated successfully',
        operation: UserOperation.profilePhotoUpdate,
      ));
    } catch (e) {
      emit(UserError(e.toString()));
    }
  }

  Future<void> _onUpdateUserProfile(
      UpdateUserProfileEvent event,
      Emitter<UserState> emit,
      ) async {
    final currentState = state;
    emit(UserLoading());

    if (currentState is UserLoaded) {
      emit(currentState); // Keep showing current user data during loading
    }

    try {
      final user = await userUseCases.updateUserProfile(
        event.userId,
        fullName: event.fullName,
        email: event.email,
        phone: event.phone,
      );

      emit(UserLoaded(user));
      emit(UserOperationSuccess(
        'Profile updated successfully',
        operation: UserOperation.update,
      ));
    } catch (e) {
      emit(UserError(e.toString()));

      // Restore previous state if available
      if (currentState is UserLoaded) {
        emit(currentState);
      }
    }
  }

  Future<void> _onUpdateUserPassword(
      UpdateUserPasswordEvent event,
      Emitter<UserState> emit,
      ) async {
    final currentState = state;
    emit(UserLoading());

    if (currentState is UserLoaded) {
      emit(currentState); // Keep showing current user data during loading
    }

    try {
      final success = await userUseCases.updateUserPassword(
        event.userId,
        event.currentPassword,
        event.newPassword,
      );

      if (success) {
        emit(UserOperationSuccess(
          'Password updated successfully',
          operation: UserOperation.passwordChange,
        ));

        // Restore previous state if available
        if (currentState is UserLoaded) {
          emit(currentState);
        }
      } else {
        emit(const UserError('Failed to update password'));

        // Restore previous state if available
        if (currentState is UserLoaded) {
          emit(currentState);
        }
      }
    } catch (e) {
      emit(UserError(e.toString()));

      // Restore previous state if available
      if (currentState is UserLoaded) {
        emit(currentState);
      }
    }
  }
}