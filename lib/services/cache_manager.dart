import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../models/order.dart';

class CacheManager {
  static const String _userKey = 'cached_user';
  static const String _ordersKey = 'cached_orders';
  static const String _lastSyncKey = 'last_sync';

  final SharedPreferences _prefs;

  CacheManager(this._prefs);

  // User cache operations
  Future<void> cacheUser(User user) async {
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  User? getCachedUser() {
    final userJson = _prefs.getString(_userKey);
    if (userJson != null) {
      try {
        return User.fromJson(jsonDecode(userJson));
      } catch (e) {
        print('Error deserializing cached user: $e');
        return null;
      }
    }
    return null;
  }

  // Orders cache operations
  Future<void> cacheOrders(List<Order> orders, {bool append = false}) async {
    List<Order> ordersToCache = orders;

    if (append) {
      final existing = getCachedOrders();
      // Avoid duplicates
      final existingIds = existing.map((order) => order.id).toSet();
      final newOrders = orders.where((order) => !existingIds.contains(order.id)).toList();
      ordersToCache = [...existing, ...newOrders];
    }

    final ordersJson = ordersToCache.map((order) => order.toJson()).toList();
    await _prefs.setString(_ordersKey, jsonEncode(ordersJson));
  }

  List<Order> getCachedOrders() {
    final ordersJson = _prefs.getString(_ordersKey);
    if (ordersJson != null) {
      try {
        final List<dynamic> ordersList = jsonDecode(ordersJson);
        return ordersList.map((json) => Order.fromJson(json)).toList();
      } catch (e) {
        print('Error deserializing cached orders: $e');
        return [];
      }
    }
    return [];
  }

  // Sync operations
  Future<void> updateLastSync() async {
    await _prefs.setInt(_lastSyncKey, DateTime.now().millisecondsSinceEpoch);
  }

  DateTime? getLastSync() {
    final timestamp = _prefs.getInt(_lastSyncKey);
    return timestamp != null ? DateTime.fromMillisecondsSinceEpoch(timestamp) : null;
  }

  // Clear cache
  Future<void> clearAllCache() async {
    await _prefs.remove(_userKey);
    await _prefs.remove(_ordersKey);
    await _prefs.remove(_lastSyncKey);
  }
}
