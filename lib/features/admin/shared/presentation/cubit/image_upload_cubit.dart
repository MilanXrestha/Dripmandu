import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:cloudinary_public/cloudinary_public.dart';
import 'package:quick_cart/core/constants/app_constants.dart';

abstract class ImageUploadState extends Equatable {
  const ImageUploadState();

  @override
  List<Object> get props => [];
}

class ImageUploadInitial extends ImageUploadState {}

class ImageUploadLoading extends ImageUploadState {}

class ImageUploadSuccess extends ImageUploadState {
  final String imageUrl;

  const ImageUploadSuccess(this.imageUrl);

  @override
  List<Object> get props => [imageUrl];
}

class ImageUploadError extends ImageUploadState {
  final String message;

  const ImageUploadError(this.message);

  @override
  List<Object> get props => [message];
}

class ImageUploadCubit extends Cubit<ImageUploadState> {
  final CloudinaryPublic cloudinary;

  ImageUploadCubit()
      : cloudinary = CloudinaryPublic(
    AppConstants.cloudinaryCloudName,
    AppConstants.cloudinaryUploadPreset,
    cache: false,
  ),
        super(ImageUploadInitial());

  Future<void> uploadImage(File imageFile, {String folder = 'categories'}) async {
    try {
      emit(ImageUploadLoading());

      final CloudinaryResponse response = await cloudinary.uploadFile(
        CloudinaryFile.fromFile(
          imageFile.path,
          folder: folder,
          resourceType: CloudinaryResourceType.Image,
        ),
      );

      emit(ImageUploadSuccess(response.secureUrl));
    } catch (e) {
      emit(ImageUploadError('Failed to upload image: ${e.toString()}'));
    }
  }

  void reset() {
    emit(ImageUploadInitial());
  }
}