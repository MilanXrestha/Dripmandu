import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/notification_entity.dart';
import '../../domain/usecases/notification_usecases.dart';

// ==================== EVENTS ====================
abstract class NotificationEvent extends Equatable {
  const NotificationEvent();

  @override
  List<Object?> get props => [];
}

class LoadNotificationsEvent extends NotificationEvent {}

class RefreshNotificationsEvent extends NotificationEvent {}

class SendNotificationEvent extends NotificationEvent {
  final String title;
  final String body;
  final String type;
  final String referenceId;
  final List<String>? userIds;
  final bool sendToAll;
  final Map<String, dynamic>? customData;

  const SendNotificationEvent({
    required this.title,
    required this.body,
    required this.type,
    this.referenceId = '',
    this.userIds,
    this.sendToAll = false,
    this.customData,
  });

  @override
  List<Object?> get props => [
    title,
    body,
    type,
    referenceId,
    userIds ?? [],
    sendToAll,
    customData ?? {},
  ];
}

class MarkNotificationsReadEvent extends NotificationEvent {
  final List<String> notificationIds;

  const MarkNotificationsReadEvent({required this.notificationIds});

  @override
  List<Object?> get props => [notificationIds];
}

class MarkAllNotificationsReadEvent extends NotificationEvent {}

class DeleteNotificationEvent extends NotificationEvent {
  final String notificationId;

  const DeleteNotificationEvent({required this.notificationId});

  @override
  List<Object?> get props => [notificationId];
}

class SetNotificationsEvent extends NotificationEvent {
  final List<NotificationEntity> notifications;
  final int total;
  final int unreadCount;

  const SetNotificationsEvent({
    required this.notifications,
    required this.total,
    required this.unreadCount,
  });

  @override
  List<Object?> get props => [notifications, total, unreadCount];
}

class UpdateFcmTokenEvent extends NotificationEvent {
  final String token;

  const UpdateFcmTokenEvent({required this.token});

  @override
  List<Object?> get props => [token];
}

class RemoveFcmTokenEvent extends NotificationEvent {}

class ClearNotificationCacheEvent extends NotificationEvent {}

// ==================== STATES ====================
abstract class NotificationState extends Equatable {
  const NotificationState();

  @override
  List<Object?> get props => [];
}

class NotificationInitial extends NotificationState {}

class NotificationLoading extends NotificationState {}

class NotificationsLoaded extends NotificationState {
  final List<NotificationEntity> notifications;
  final int total;
  final int unreadCount;

  const NotificationsLoaded({
    required this.notifications,
    required this.total,
    required this.unreadCount,
  });

  @override
  List<Object?> get props => [notifications, total, unreadCount];
}

class NotificationSent extends NotificationState {
  final String message;

  const NotificationSent({required this.message});

  @override
  List<Object?> get props => [message];
}

class NotificationsMarkedRead extends NotificationState {
  final int unreadCount;

  const NotificationsMarkedRead({required this.unreadCount});

  @override
  List<Object?> get props => [unreadCount];
}

class NotificationDeleted extends NotificationState {
  final String message;

  const NotificationDeleted({required this.message});

  @override
  List<Object?> get props => [message];
}

class NotificationError extends NotificationState {
  final String message;

  const NotificationError({required this.message});

  @override
  List<Object?> get props => [message];
}

class FcmTokenUpdated extends NotificationState {}

class FcmTokenRemoved extends NotificationState {}

// ==================== BLOC ====================
class NotificationBloc extends Bloc<NotificationEvent, NotificationState> {
  final NotificationUseCases notificationUseCases;

  // Cache
  List<NotificationEntity>? _cachedNotifications;
  int _total = 0;
  int _unreadCount = 0;

  NotificationBloc({required this.notificationUseCases})
      : super(NotificationInitial()) {
    on<LoadNotificationsEvent>(_onLoadNotifications);
    on<RefreshNotificationsEvent>(_onRefreshNotifications);
    on<SendNotificationEvent>(_onSendNotification);
    on<MarkNotificationsReadEvent>(_onMarkNotificationsRead);
    on<MarkAllNotificationsReadEvent>(_onMarkAllNotificationsRead);
    on<DeleteNotificationEvent>(_onDeleteNotification);
    on<SetNotificationsEvent>(_onSetNotifications);
    on<UpdateFcmTokenEvent>(_onUpdateFcmToken);
    on<RemoveFcmTokenEvent>(_onRemoveFcmToken);
    on<ClearNotificationCacheEvent>(_onClearCache);
  }

  Future<void> _onLoadNotifications(
      LoadNotificationsEvent event,
      Emitter<NotificationState> emit,
      ) async {
    // Return cached data if available
    if (_cachedNotifications != null) {
      emit(NotificationsLoaded(
        notifications: _cachedNotifications!,
        total: _total,
        unreadCount: _unreadCount,
      ));
      return;
    }

    emit(NotificationLoading());
    try {
      final result = await notificationUseCases.getNotifications();
      _cachedNotifications = result.notifications;
      _total = result.total;
      _unreadCount = result.unreadCount;

      emit(NotificationsLoaded(
        notifications: result.notifications,
        total: result.total,
        unreadCount: result.unreadCount,
      ));
    } catch (e) {
      emit(NotificationError(message: e.toString()));
    }
  }

  Future<void> _onRefreshNotifications(
      RefreshNotificationsEvent event,
      Emitter<NotificationState> emit,
      ) async {
    try {
      final result = await notificationUseCases.getNotifications();
      _cachedNotifications = result.notifications;
      _total = result.total;
      _unreadCount = result.unreadCount;

      emit(NotificationsLoaded(
        notifications: result.notifications,
        total: result.total,
        unreadCount: result.unreadCount,
      ));
    } catch (e) {
      emit(NotificationError(message: e.toString()));
    }
  }

  Future<void> _onSendNotification(
      SendNotificationEvent event,
      Emitter<NotificationState> emit,
      ) async {
    emit(NotificationLoading());
    try {
      final success = await notificationUseCases.sendNotification(
        title: event.title,
        body: event.body,
        type: event.type,
        referenceId: event.referenceId,
        userIds: event.userIds,
        sendToAll: event.sendToAll,
        customData: event.customData,
      );

      if (success) {
        emit(const NotificationSent(message: 'Notification sent successfully'));

        // Reload notifications after sending
        final result = await notificationUseCases.getNotifications();
        _cachedNotifications = result.notifications;
        _total = result.total;
        _unreadCount = result.unreadCount;

        emit(NotificationsLoaded(
          notifications: result.notifications,
          total: result.total,
          unreadCount: result.unreadCount,
        ));
      } else {
        emit(const NotificationError(message: 'Failed to send notification'));
      }
    } catch (e) {
      emit(NotificationError(message: e.toString()));
    }
  }

  Future<void> _onMarkNotificationsRead(
      MarkNotificationsReadEvent event,
      Emitter<NotificationState> emit,
      ) async {
    try {
      final unreadCount = await notificationUseCases.markNotificationsAsRead(
        event.notificationIds,
      );

      _unreadCount = unreadCount;

      // Update cached notifications
      if (_cachedNotifications != null) {
        _cachedNotifications = _cachedNotifications!.map((notification) {
          if (event.notificationIds.contains(notification.id)) {
            return notification.copyWith(isRead: true);
          }
          return notification;
        }).toList();
      }

      emit(NotificationsMarkedRead(unreadCount: unreadCount));

      // Reload to show updated state
      if (_cachedNotifications != null) {
        emit(NotificationsLoaded(
          notifications: _cachedNotifications!,
          total: _total,
          unreadCount: _unreadCount,
        ));
      }
    } catch (e) {
      emit(NotificationError(message: e.toString()));
    }
  }

  Future<void> _onMarkAllNotificationsRead(
      MarkAllNotificationsReadEvent event,
      Emitter<NotificationState> emit,
      ) async {
    try {
      if (_cachedNotifications == null || _cachedNotifications!.isEmpty) {
        return;
      }

      final unreadIds = _cachedNotifications!
          .where((n) => !n.isRead)
          .map((n) => n.id)
          .toList();

      if (unreadIds.isEmpty) {
        return;
      }

      final unreadCount = await notificationUseCases.markNotificationsAsRead(unreadIds);
      _unreadCount = unreadCount;

      // Update all as read
      _cachedNotifications = _cachedNotifications!
          .map((n) => n.copyWith(isRead: true))
          .toList();

      emit(NotificationsMarkedRead(unreadCount: unreadCount));

      emit(NotificationsLoaded(
        notifications: _cachedNotifications!,
        total: _total,
        unreadCount: _unreadCount,
      ));
    } catch (e) {
      emit(NotificationError(message: e.toString()));
    }
  }

  Future<void> _onDeleteNotification(
      DeleteNotificationEvent event,
      Emitter<NotificationState> emit,
      ) async {
    try {
      final success = await notificationUseCases.deleteNotification(event.notificationId);

      if (success) {
        // Remove from cache
        if (_cachedNotifications != null) {
          _cachedNotifications = _cachedNotifications!
              .where((n) => n.id != event.notificationId)
              .toList();
          _total = _cachedNotifications!.length;
          _unreadCount = _cachedNotifications!.where((n) => !n.isRead).length;
        }

        emit(const NotificationDeleted(message: 'Notification deleted'));

        if (_cachedNotifications != null) {
          emit(NotificationsLoaded(
            notifications: _cachedNotifications!,
            total: _total,
            unreadCount: _unreadCount,
          ));
        }
      } else {
        emit(const NotificationError(message: 'Failed to delete notification'));
      }
    } catch (e) {
      emit(NotificationError(message: e.toString()));
    }
  }

  void _onSetNotifications(
      SetNotificationsEvent event,
      Emitter<NotificationState> emit,
      ) {
    _cachedNotifications = event.notifications;
    _total = event.total;
    _unreadCount = event.unreadCount;

    emit(NotificationsLoaded(
      notifications: event.notifications,
      total: event.total,
      unreadCount: event.unreadCount,
    ));
  }

  Future<void> _onUpdateFcmToken(
      UpdateFcmTokenEvent event,
      Emitter<NotificationState> emit,
      ) async {
    try {
      await notificationUseCases.updateFcmToken(event.token);
      emit(FcmTokenUpdated());
      
    } catch (e) {
      
      emit(NotificationError(message: 'Failed to update FCM token'));
    }
  }

  Future<void> _onRemoveFcmToken(
      RemoveFcmTokenEvent event,
      Emitter<NotificationState> emit,
      ) async {
    try {
      await notificationUseCases.removeFcmToken();
      emit(FcmTokenRemoved());
      
    } catch (e) {
      
      emit(NotificationError(message: 'Failed to remove FCM token'));
    }
  }

  Future<void> _onClearCache(
      ClearNotificationCacheEvent event,
      Emitter<NotificationState> emit,
      ) async {
    try {
      await notificationUseCases.clearLocalCache();
      _cachedNotifications = null;
      _total = 0;
      _unreadCount = 0;
      emit(NotificationInitial());
      
    } catch (e) {
      
    }
  }

  // Getters for current state
  int get currentUnreadCount => _unreadCount;
  List<NotificationEntity>? get currentNotifications => _cachedNotifications;
}