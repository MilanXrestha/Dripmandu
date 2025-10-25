import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/services/fcm_service.dart';

class NotificationHandler extends StatefulWidget {
  final Widget child;

  const NotificationHandler({
    Key? key,
    required this.child,
  }) : super(key: key);

  @override
  State<NotificationHandler> createState() => _NotificationHandlerState();
}

class _NotificationHandlerState extends State<NotificationHandler> {
  @override
  void initState() {
    super.initState();
    _setupNotificationListener();
  }

  void _setupNotificationListener() {
    FCMService.instance.notificationClickStream.listen((data) {
      if (data != null && mounted) {
        _handleNotificationClick(data);
      }
    });
  }

  void _handleNotificationClick(Map<String, dynamic> data) {
    

    final type = data['type'] ?? '';
    final referenceId = data['reference_id'] ?? '';

    try {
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

        case 'system':
        case 'general':
          context.push('/profile/notifications');
          break;

        default:
          
          context.push('/profile/notifications');
      }
    } catch (e) {
      
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}