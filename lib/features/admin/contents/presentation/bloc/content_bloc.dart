import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../domain/entities/content_entity.dart';
import '../../domain/usecases/content_usecases.dart';
import '../../../main/presentation/bloc/admin_data_bloc.dart';

// Events
abstract class ContentEvent extends Equatable {
  const ContentEvent();

  @override
  List<Object?> get props => [];
}

class LoadContentEvent extends ContentEvent {
  final String type;

  const LoadContentEvent(this.type);

  @override
  List<Object?> get props => [type];
}

class UpdateContentEvent extends ContentEvent {
  final ContentEntity content;

  const UpdateContentEvent(this.content);

  @override
  List<Object?> get props => [content];
}

// States
abstract class ContentState extends Equatable {
  const ContentState();

  @override
  List<Object?> get props => [];
}

class ContentInitial extends ContentState {}

class ContentLoading extends ContentState {}

class ContentLoaded extends ContentState {
  final ContentEntity content;

  const ContentLoaded(this.content);

  @override
  List<Object?> get props => [content];
}

class ContentUpdated extends ContentState {
  final String message;

  const ContentUpdated(this.message);

  @override
  List<Object?> get props => [message];
}

class ContentError extends ContentState {
  final String message;

  const ContentError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class ContentBloc extends Bloc<ContentEvent, ContentState> {
  final ContentUseCases contentUseCases;
  final Map<String, ContentEntity> _cachedContent = {};

  // Add AdminDataBloc reference
  final AdminDataBloc adminDataBloc;

  ContentBloc({required this.contentUseCases, required this.adminDataBloc})
    : super(ContentInitial()) {
    on<LoadContentEvent>(_onLoadContent);
    on<UpdateContentEvent>(_onUpdateContent);
  }

  Future<void> _onLoadContent(
    LoadContentEvent event,
    Emitter<ContentState> emit,
  ) async {
    emit(ContentLoading());

    try {
      

      // Step 1: Check AdminDataBloc first (fastest)
      final adminState = adminDataBloc.state;
      if (adminState.contentItems.containsKey(event.type)) {
        final content = adminState.contentItems[event.type]!;
        _cachedContent[event.type] = content;
        
        emit(ContentLoaded(content));
        return;
      }

      // Step 2: Check local memory cache next (fast)
      if (_cachedContent.containsKey(event.type)) {
        
        emit(ContentLoaded(_cachedContent[event.type]!));
        return;
      }

      // Step 3: Trigger AdminDataBloc to load content
      // This will handle Hive caching and API fetching
      
      adminDataBloc.add(LoadContentItemEvent(event.type));

      // Wait for AdminDataBloc to update with the content
      await _waitForContentInAdminDataBloc(event.type);

      // Check if content is now available
      final updatedState = adminDataBloc.state;
      if (updatedState.contentItems.containsKey(event.type)) {
        final content = updatedState.contentItems[event.type]!;
        _cachedContent[event.type] = content;
        
        emit(ContentLoaded(content));
        return;
      }

      // Step 4: If all else fails, do a direct API call
      
      final apiContentType = _normalizeContentTypeForApi(event.type);
      final content = await contentUseCases.getContent(apiContentType);

      // Cache the result
      _cachedContent[event.type] = content;

      // Also update the AdminDataBloc
      adminDataBloc.add(UpdateContentItemEvent(content));

      emit(ContentLoaded(content));
      
    } catch (e) {
      
      emit(ContentError(e.toString()));
    }
  }

  Future<void> _onUpdateContent(
    UpdateContentEvent event,
    Emitter<ContentState> emit,
  ) async {
    emit(ContentLoading());
    try {
      
      final now = DateTime.now();
      final formattedDate = DateFormat('yyyy-MM-dd HH:mm:ss').format(now);

      final updatedContent = event.content.copyWith(updatedAt: formattedDate);

      final success = await contentUseCases.updateContent(updatedContent);
      if (success) {
        // Update memory cache
        _cachedContent[updatedContent.type] = updatedContent;

        // Update AdminDataBloc
        adminDataBloc.add(UpdateContentItemEvent(updatedContent));

        emit(const ContentUpdated('Content updated successfully'));
        emit(ContentLoaded(updatedContent));
        print(
          'ContentBloc: Content updated successfully: ${event.content.type}',
        );
      } else {
        emit(const ContentError('Failed to update content'));
        
      }
    } catch (e) {
      
      emit(ContentError(e.toString()));
    }
  }

  String _normalizeContentTypeForApi(String type) {
    return type.replaceAll('_', '-');
  }

  // Helper method to wait for content to be loaded in AdminDataBloc
  Future<void> _waitForContentInAdminDataBloc(String contentType) async {
    // Set a timeout to prevent infinite waiting
    final timeout = DateTime.now().add(const Duration(seconds: 5));

    while (DateTime.now().isBefore(timeout)) {
      // Check if content is available
      if (adminDataBloc.state.contentItems.containsKey(contentType)) {
        return;
      }

      // Wait a bit before checking again
      await Future.delayed(const Duration(milliseconds: 100));
    }

    print(
      'ContentBloc: Timeout waiting for content in AdminDataBloc: $contentType',
    );
  }
}
