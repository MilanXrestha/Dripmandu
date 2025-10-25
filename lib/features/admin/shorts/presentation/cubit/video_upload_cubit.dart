import 'dart:io';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

// States
abstract class VideoUploadState extends Equatable {
  const VideoUploadState();

  @override
  List<Object?> get props => [];
}

class VideoUploadInitial extends VideoUploadState {}

class VideoUploadLoading extends VideoUploadState {
  final double progress;

  const VideoUploadLoading({this.progress = 0.0});

  @override
  List<Object?> get props => [progress];
}

class VideoUploadSuccess extends VideoUploadState {
  final String videoUrl;
  final String thumbnailUrl;

  const VideoUploadSuccess({
    required this.videoUrl,
    required this.thumbnailUrl,
  });

  @override
  List<Object?> get props => [videoUrl, thumbnailUrl];
}

class VideoUploadError extends VideoUploadState {
  final String message;

  const VideoUploadError({required this.message});

  @override
  List<Object?> get props => [message];
}

// Cubit
class VideoUploadCubit extends Cubit<VideoUploadState> {
  VideoUploadCubit() : super(VideoUploadInitial());

  Future<void> uploadVideo(File file) async {
    if (state is VideoUploadLoading) {
      // Prevent multiple simultaneous uploads
      return;
    }

    emit(const VideoUploadLoading(progress: 0.0));

    try {
      // Simulate upload progress
      for (int i = 1; i <= 10; i++) {
        await Future.delayed(const Duration(milliseconds: 200));
        emit(VideoUploadLoading(progress: i / 10));
      }

      // Generate random URLs for demo purposes
      final timestamp = DateTime.now().millisecondsSinceEpoch.toString();
      final videoUrl = 'https://commondatastorage.googleapis.com/gtv-videos-bucket/sample/BigBuckBunny.mp4';
      final thumbnailUrl = 'https://picsum.photos/800/1400?random=$timestamp';

      emit(VideoUploadSuccess(videoUrl: videoUrl, thumbnailUrl: thumbnailUrl));
    } catch (e) {
      emit(VideoUploadError(message: e.toString()));
    }
  }

  void reset() {
    emit(VideoUploadInitial());
  }
}