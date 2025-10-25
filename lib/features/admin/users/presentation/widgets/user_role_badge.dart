import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class UserRoleBadge extends StatelessWidget {
  final String role;

  const UserRoleBadge({
    Key? key,
    required this.role,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final roleInfo = _getRoleInfo(role);

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: roleInfo.color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(color: roleInfo.color),
      ),
      child: Text(
        roleInfo.label,
        style: TextStyle(
          color: roleInfo.color,
          fontSize: 12.sp,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  RoleInfo _getRoleInfo(String role) {
    switch (role.toLowerCase()) {
      case 'admin':
        return RoleInfo(
          color: Colors.purple,
          label: 'Admin',
        );
      case 'moderator':
        return RoleInfo(
          color: Colors.blue,
          label: 'Moderator',
        );
      case 'seller':
        return RoleInfo(
          color: Colors.amber,
          label: 'Seller',
        );
      case 'customer':
      case 'user':
        return RoleInfo(
          color: Colors.green,
          label: 'Customer',
        );
      default:
        return RoleInfo(
          color: Colors.grey,
          label: _capitalizeFirstLetter(role),
        );
    }
  }

  String _capitalizeFirstLetter(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}

class RoleInfo {
  final Color color;
  final String label;

  RoleInfo({
    required this.color,
    required this.label,
  });
}