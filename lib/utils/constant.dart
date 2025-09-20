import 'package:flutter/material.dart';

class AppConstants {
  static const String appName = 'Profile & Orders';
  static const String appVersion = '1.0.0';

  // Cache Keys
  static const String userCacheKey = 'cached_user';
  static const String ordersCacheKey = 'cached_orders';
  static const String lastSyncKey = 'last_sync';

  // API Configuration
  static const int apiTimeoutSeconds = 30;
  static const int ordersPageSize = 20;
  static const int maxOrdersCache = 100;

  // UI Constants
  static const double defaultPadding = 16.0;
  static const double cardRadius = 8.0;
  static const double avatarRadius = 60.0;

  // Colors
  static const primaryColor = Colors.blue;
  static const successColor = Colors.green;
  static const warningColor = Colors.orange;
  static const errorColor = Colors.red;
}
