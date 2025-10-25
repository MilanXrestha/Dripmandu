import 'package:equatable/equatable.dart';

class NotificationEntity extends Equatable {
  final String id;
  final String userId;
  final String title;
  final String body;
  final String type;
  final String referenceId;
  final bool isRead;
  final String createdAt;

  const NotificationEntity({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    this.type = '',
    this.referenceId = '',
    this.isRead = false,
    this.createdAt = '',
  });

  factory NotificationEntity.empty() => const NotificationEntity(
    id: '',
    userId: '',
    title: '',
    body: '',
  );

  // ADD copyWith method in base entity
  NotificationEntity copyWith({
    String? id,
    String? userId,
    String? title,
    String? body,
    String? type,
    String? referenceId,
    bool? isRead,
    String? createdAt,
  }) {
    return NotificationEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      body: body ?? this.body,
      type: type ?? this.type,
      referenceId: referenceId ?? this.referenceId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    title,
    body,
    type,
    referenceId,
    isRead,
    createdAt,
  ];
}

class NotificationListResponse extends Equatable {
  final List<NotificationEntity> notifications;
  final int total;
  final int unreadCount;

  const NotificationListResponse({
    required this.notifications,
    required this.total,
    required this.unreadCount,
  });

  @override
  List<Object?> get props => [notifications, total, unreadCount];
}