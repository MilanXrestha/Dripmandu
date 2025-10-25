import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../generated/app_localizations.dart';
import '../../../../admin/notifications/presentation/bloc/notification_bloc.dart' hide RefreshNotificationsEvent;
import '../../../../admin/notifications/domain/entities/notification_entity.dart';
import '../../../main/presentation/bloc/customer_data_bloc.dart';
import '../../../main/presentation/bloc/customer_data_event.dart';
import '../../../main/presentation/bloc/customer_data_state.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({Key? key}) : super(key: key);

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    // Load from CustomerDataBloc (instant)
    // No need to call LoadNotificationsEvent - already loaded
  }

  Future<void> _onRefresh() async {
    context.read<CustomerDataBloc>().add(const RefreshNotificationsEvent());
    await Future.delayed(const Duration(milliseconds: 500));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final colors = context.colors;

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.notifications),
        elevation: 0,
        actions: [
          BlocBuilder<CustomerDataBloc, CustomerDataState>(
            builder: (context, state) {
              if (state.notificationUnreadCount > 0) {
                return TextButton.icon(
                  onPressed: () {
                    context.read<NotificationBloc>().add(
                      MarkAllNotificationsReadEvent(),
                    );

                    // Update customer data bloc
                    context.read<CustomerDataBloc>().add(
                      const UpdateNotificationCountEvent(0),
                    );
                  },
                  icon: Icon(Icons.done_all, size: 18.sp),
                  label: Text(l10n.markAllAsRead),
                );
              }
              return const SizedBox.shrink();
            },
          ),
          SizedBox(width: 8.w),
        ],
      ),
      body: BlocConsumer<NotificationBloc, NotificationState>(
        listener: (context, notificationState) {
          if (notificationState is NotificationError) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(notificationState.message),
                backgroundColor: Colors.red,
              ),
            );
          } else if (notificationState is NotificationDeleted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(notificationState.message),
                backgroundColor: Colors.green,
              ),
            );
            // Refresh notifications after delete
            context.read<CustomerDataBloc>().add(const RefreshNotificationsEvent());
          } else if (notificationState is NotificationsMarkedRead) {
            // Update unread count in CustomerDataBloc
            context.read<CustomerDataBloc>().add(
              UpdateNotificationCountEvent(notificationState.unreadCount),
            );
            // Refresh to show updated state
            context.read<CustomerDataBloc>().add(const RefreshNotificationsEvent());
          }
        },
        builder: (context, notificationState) {
          return BlocBuilder<CustomerDataBloc, CustomerDataState>(
            builder: (context, dataState) {
              // Show loading only on initial load
              if (dataState.status == CustomerDataStatus.loading &&
                  dataState.notifications.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              if (dataState.notifications.isEmpty) {
                return _buildEmptyState(context);
              }

              return RefreshIndicator(
                onRefresh: _onRefresh,
                child: ListView.separated(
                  padding: EdgeInsets.all(16.w),
                  itemCount: dataState.notifications.length,
                  separatorBuilder: (context, index) => SizedBox(height: 12.h),
                  itemBuilder: (context, index) {
                    final notification = dataState.notifications[index];
                    return _buildNotificationCard(context, notification);
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 80.sp,
            color: Colors.grey,
          ),
          SizedBox(height: 16.h),
          Text(
            l10n.noNotifications,
            style: TextStyle(
              fontSize: 18.sp,
              color: Colors.grey,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            'You\'re all caught up!',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationCard(
      BuildContext context,
      NotificationEntity notification,
      ) {
    final colors = context.colors;
    final dateFormat = DateFormat('MMM dd, yyyy • HH:mm');

    DateTime? createdAt;
    try {
      createdAt = DateTime.parse(notification.createdAt);
    } catch (_) {
      createdAt = DateTime.now();
    }

    return Dismissible(
      key: Key(notification.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: EdgeInsets.only(right: 20.w),
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Icon(
          Icons.delete,
          color: Colors.white,
          size: 24.sp,
        ),
      ),
      confirmDismiss: (direction) async {
        return await showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: const Text('Delete Notification'),
              content: const Text(
                  'Are you sure you want to delete this notification?'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(true),
                  child: const Text('Delete'),
                ),
              ],
            );
          },
        );
      },
      onDismissed: (direction) {
        context.read<NotificationBloc>().add(
          DeleteNotificationEvent(notificationId: notification.id),
        );
      },
      child: Card(
        elevation: notification.isRead ? 0 : 2,
        color: notification.isRead
            ? colors.surface
            : colors.primary.withOpacity(0.05),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12.r),
          side: BorderSide(
            color: notification.isRead
                ? colors.surface
                : colors.primary.withOpacity(0.2),
            width: 1,
          ),
        ),
        child: InkWell(
          onTap: () {
            // Mark as read
            if (!notification.isRead) {
              context.read<NotificationBloc>().add(
                MarkNotificationsReadEvent(
                  notificationIds: [notification.id],
                ),
              );
            }

            // Navigate based on type
            _handleNotificationTap(context, notification);
          },
          borderRadius: BorderRadius.circular(12.r),
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Icon
                Container(
                  width: 48.w,
                  height: 48.w,
                  decoration: BoxDecoration(
                    color: _getNotificationColor(notification.type)
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(24.r),
                  ),
                  child: Icon(
                    _getNotificationIcon(notification.type),
                    color: _getNotificationColor(notification.type),
                    size: 24.sp,
                  ),
                ),
                SizedBox(width: 16.w),

                // Content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              notification.title,
                              style: TextStyle(
                                fontSize: 16.sp,
                                fontWeight: notification.isRead
                                    ? FontWeight.normal
                                    : FontWeight.bold,
                                color: colors.textPrimary,
                              ),
                            ),
                          ),
                          if (!notification.isRead)
                            Container(
                              width: 8.w,
                              height: 8.w,
                              decoration: BoxDecoration(
                                color: colors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: 4.h),
                      Text(
                        notification.body,
                        style: TextStyle(
                          fontSize: 14.sp,
                          color: colors.textSecondary,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Icon(
                            Icons.access_time,
                            size: 12.sp,
                            color: colors.textSecondary,
                          ),
                          SizedBox(width: 4.w),
                          Text(
                            _getRelativeTime(createdAt),
                            style: TextStyle(
                              fontSize: 12.sp,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleNotificationTap(
      BuildContext context,
      NotificationEntity notification,
      ) {
    final type = notification.type;
    final referenceId = notification.referenceId;

    switch (type) {
      case 'order':
        if (referenceId.isNotEmpty) {
          context.push('/profile/orders/$referenceId');
        } else {
          context.push('/profile/orders');
        }
        break;

      case 'product':
        if (referenceId.isNotEmpty) {
          context.push('/product/$referenceId');
        }
        break;

      case 'promotion':
        context.push('/products/best-deals');
        break;

      default:
      // Show details in dialog
        _showNotificationDetails(context, notification);
    }
  }

  void _showNotificationDetails(
      BuildContext context,
      NotificationEntity notification,
      ) {
    final l10n = AppLocalizations.of(context)!;
    final dateFormat = DateFormat('MMM dd, yyyy • HH:mm');

    DateTime? createdAt;
    try {
      createdAt = DateTime.parse(notification.createdAt);
    } catch (_) {
      createdAt = DateTime.now();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(notification.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(notification.body),
              SizedBox(height: 16.h),
              if (notification.type.isNotEmpty)
                Text(
                  'Type: ${notification.type}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey,
                  ),
                ),
              if (notification.referenceId.isNotEmpty)
                Text(
                  'Reference: ${notification.referenceId}',
                  style: TextStyle(
                    fontSize: 12.sp,
                    color: Colors.grey,
                  ),
                ),
              Text(
                dateFormat.format(createdAt!),
                style: TextStyle(
                  fontSize: 12.sp,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l10n.close),
          ),
        ],
      ),
    );
  }

  IconData _getNotificationIcon(String type) {
    switch (type) {
      case 'order':
        return Icons.shopping_bag_outlined;
      case 'product':
        return Icons.inventory_outlined;
      case 'promotion':
        return Icons.local_offer_outlined;
      case 'system':
        return Icons.info_outline;
      default:
        return Icons.notifications_outlined;
    }
  }

  Color _getNotificationColor(String type) {
    switch (type) {
      case 'order':
        return Colors.blue;
      case 'product':
        return Colors.green;
      case 'promotion':
        return Colors.orange;
      case 'system':
        return Colors.purple;
      default:
        return Colors.grey;
    }
  }

  String _getRelativeTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays > 7) {
      return DateFormat('MMM dd').format(dateTime);
    } else if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}