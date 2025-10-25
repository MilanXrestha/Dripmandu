import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../../../core/error/failures.dart';
import '../../../domain/usecases/add_password.dart';
import '../../../domain/usecases/check_password_provider.dart';
import '../../../domain/usecases/update_password.dart';
import '../../../domain/usecases/update_user_profile.dart';
import '../../../domain/usecases/upload_profile_picture.dart';
import 'profile_edit_event.dart';
import 'profile_edit_state.dart';

class ProfileEditBloc extends Bloc<ProfileEditEvent, ProfileEditState> {
  final UploadProfilePicture uploadProfilePicture;
  final UpdateUserProfile updateUserProfile;
  final AddPassword addPassword;
  final UpdatePassword updatePassword;
  final CheckPasswordProvider checkPasswordProvider;

  ProfileEditBloc({
    required this.uploadProfilePicture,
    required this.updateUserProfile,
    required this.addPassword,
    required this.updatePassword,
    required this.checkPasswordProvider,
  }) : super(ProfileEditInitial()) {
    on<UploadProfilePictureEvent>(_onUploadProfilePicture);
    on<UpdateProfileEvent>(_onUpdateProfile);
    on<AddPasswordEvent>(_onAddPassword);
    on<UpdatePasswordEvent>(_onUpdatePassword);
    on<CheckPasswordProviderEvent>(_onCheckPasswordProvider);
    on<ResetProfileEditEvent>(_onReset);
  }

  Future<void> _onUploadProfilePicture(
      UploadProfilePictureEvent event,
      Emitter<ProfileEditState> emit,
      ) async {
    emit(ProfileEditImageUploading(progress: 0.3));
    try {
      emit(ProfileEditImageUploading(progress: 0.5));

      final imageUrl = await uploadProfilePicture(
        event.imageFile,
        event.userId,
      );

      emit(ProfileEditImageUploading(progress: 0.9));

      // Use special state that doesn't trigger pop
      emit(ProfileEditImageUploadSuccess(
        message: 'Profile picture updated successfully',
        imageUrl: imageUrl,
      ));

      // Reset to initial after showing success message
      await Future.delayed(const Duration(milliseconds: 500));
      emit(ProfileEditInitial());
    } on ServerFailure catch (failure) {
      emit(ProfileEditError(message: failure.message));
    } on AuthFailure catch (failure) {
      emit(ProfileEditError(message: failure.message));
    } catch (e) {
      emit(ProfileEditError(message: e.toString()));
    }
  }

  Future<void> _onUpdateProfile(
      UpdateProfileEvent event,
      Emitter<ProfileEditState> emit,
      ) async {
    emit(ProfileEditLoading());
    try {
      final user = await updateUserProfile(
        userId: event.userId,
        fullName: event.fullName,
        email: event.email,
        phone: event.phone,
      );

      //  This SHOULD trigger pop
      emit(ProfileEditSuccess(
        message: 'Profile updated successfully',
        user: user,
        shouldPop: true,
      ));
    } on ServerFailure catch (failure) {
      emit(ProfileEditError(message: failure.message));
    } on AuthFailure catch (failure) {
      emit(ProfileEditError(message: failure.message));
    } catch (e) {
      emit(ProfileEditError(message: e.toString()));
    }
  }

  Future<void> _onAddPassword(
      AddPasswordEvent event,
      Emitter<ProfileEditState> emit,
      ) async {
    emit(ProfileEditLoading());
    try {
      await addPassword(event.newPassword);
      emit(ProfileEditSuccess(
        message: 'Password added successfully',
        shouldPop: false, // Don't pop, just show success
      ));
    } on AuthFailure catch (failure) {
      emit(ProfileEditError(message: failure.message));
    } on ServerFailure catch (failure) {
      emit(ProfileEditError(message: failure.message));
    } catch (e) {
      emit(ProfileEditError(message: e.toString()));
    }
  }

  Future<void> _onUpdatePassword(
      UpdatePasswordEvent event,
      Emitter<ProfileEditState> emit,
      ) async {
    emit(ProfileEditLoading());
    try {
      await updatePassword(
        oldPassword: event.oldPassword,
        newPassword: event.newPassword,
      );
      emit(ProfileEditSuccess(
        message: 'Password updated successfully',
        shouldPop: false, // Don't pop, just show success
      ));
    } on AuthFailure catch (failure) {
      emit(ProfileEditError(message: failure.message));
    } on ServerFailure catch (failure) {
      emit(ProfileEditError(message: failure.message));
    } catch (e) {
      emit(ProfileEditError(message: e.toString()));
    }
  }

  Future<void> _onCheckPasswordProvider(
      CheckPasswordProviderEvent event,
      Emitter<ProfileEditState> emit,
      ) async {
    try {
      final hasPassword = await checkPasswordProvider();
      emit(PasswordProviderChecked(hasPassword: hasPassword));
    } catch (e) {
      emit(PasswordProviderChecked(hasPassword: false));
    }
  }

  void _onReset(
      ResetProfileEditEvent event,
      Emitter<ProfileEditState> emit,
      ) {
    emit(ProfileEditInitial());
  }
}