import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/dashboard_model.dart';

abstract class DashboardLocalDataSource {
  Future<DashboardModel?> getCachedDashboardData();

  Future<void> cacheDashboardData(DashboardModel dashboardData);
}

class DashboardLocalDataSourceImpl implements DashboardLocalDataSource {
  final Box<String> dashboardBox;

  static const String DASHBOARD_BOX = 'dashboard_box';
  static const String DASHBOARD_KEY = 'dashboard_data';

  DashboardLocalDataSourceImpl({required this.dashboardBox});

  static Future<DashboardLocalDataSourceImpl> create() async {
    final box = await Hive.openBox<String>(DASHBOARD_BOX);
    return DashboardLocalDataSourceImpl(dashboardBox: box);
  }

  @override
  Future<DashboardModel?> getCachedDashboardData() async {
    final jsonString = dashboardBox.get(DASHBOARD_KEY);
    if (jsonString != null) {
      try {
        return DashboardModel.fromJson(json.decode(jsonString));
      } catch (e) {
        return null;
      }
    }
    return null;
  }

  @override
  Future<void> cacheDashboardData(DashboardModel dashboardData) async {
    await dashboardBox.put(DASHBOARD_KEY, json.encode(dashboardData.toJson()));
  }
}
