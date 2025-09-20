import 'dart:math';
import '../models/user.dart';
import '../models/order.dart';
import '../models/order_item.dart';
import 'cache_manager.dart';
import 'network_service.dart';

class MockApiService {
  final CacheManager _cacheManager;
  final Random _random = Random();

  MockApiService(this._cacheManager);

  // Mock user data
  User get _mockUser => User(
    id: 'user_123',
    name: 'John Doe',
    email: 'john.doe@example.com',
    phone: '+1 (555) 123-4567',
    avatar: 'https://ui-avatars.com/api/?name=Elon+Musk',
    bio: 'Flutter developer passionate about creating amazing mobile experiences.',
    lastUpdated: DateTime.now(),
  );

  // Generate mock orders
  List<Order> _generateMockOrders(int count) {
    final statuses = ['completed', 'pending', 'cancelled', 'delivered'];
    final products = [
      'iPhone 14 Pro',
      'MacBook Pro M2',
      'AirPods Pro',
      'iPad Air',
      'Apple Watch Series 8',
      'Samsung Galaxy S23',
      'Dell XPS 13',
      'Sony WH-1000XM4',
      'Nintendo Switch',
      'Kindle Paperwhite',
    ];

    return List.generate(count, (index) {
      final itemCount = _random.nextInt(3) + 1;
      final items = List.generate(
        itemCount,
        (i) => OrderItem(
          id: 'item_${index}_$i',
          name: products[_random.nextInt(products.length)],
          quantity: _random.nextInt(3) + 1,
          price: (_random.nextDouble() * 500 + 50),
        ),
      );

      return Order(
        id: 'order_${(index + 1).toString().padLeft(3, '0')}',
        date: DateTime.now().subtract(Duration(days: index, hours: _random.nextInt(24))),
        amount: items.fold(0.0, (sum, item) => sum + (item.price * item.quantity)),
        status: statuses[_random.nextInt(statuses.length)],
        items: items,
      );
    });
  }

  // User operations
  Future<User> getUser() async {
    await _simulateDelay();

    if (await NetworkService.isConnected()) {
      final user = _mockUser;
      await _cacheManager.cacheUser(user);
      return user;
    } else {
      final cachedUser = _cacheManager.getCachedUser();
      if (cachedUser != null) return cachedUser;
      throw Exception('No cached user data available');
    }
  }

  Future<User> updateUser(User user) async {
    await _simulateDelay();

    final updatedUser = user.copyWith(lastUpdated: DateTime.now());

    if (await NetworkService.isConnected()) {
      await _cacheManager.cacheUser(updatedUser);
      await _cacheManager.updateLastSync();
      return updatedUser;
    } else {
      // Store for later sync
      await _cacheManager.cacheUser(updatedUser);
      return updatedUser;
    }
  }

  // Order operations
  Future<List<Order>> getOrders({int page = 1, int limit = 20}) async {
    await _simulateDelay();

    if (await NetworkService.isConnected()) {
      final allOrders = _generateMockOrders(100);
      final startIndex = (page - 1) * limit;
      final endIndex = (startIndex + limit).clamp(0, allOrders.length);

      if (startIndex >= allOrders.length) return [];

      final pageOrders = allOrders.sublist(startIndex, endIndex);
      await _cacheManager.cacheOrders(pageOrders, append: page > 1);
      return pageOrders;
    } else {
      final cachedOrders = _cacheManager.getCachedOrders();
      if (cachedOrders.isEmpty) {
        throw Exception('No cached orders available');
      }

      final startIndex = (page - 1) * limit;
      final endIndex = (startIndex + limit).clamp(0, cachedOrders.length);

      if (startIndex >= cachedOrders.length) return [];
      return cachedOrders.sublist(startIndex, endIndex);
    }
  }

  // Sync operations
  Future<void> syncPendingChanges() async {
    if (await NetworkService.isConnected()) {
      final cachedUser = _cacheManager.getCachedUser();
      if (cachedUser != null) {
        await updateUser(cachedUser);
      }
    }
  }

  Future<void> _simulateDelay() async {
    await Future.delayed(Duration(milliseconds: 500 + _random.nextInt(1000)));
  }
}
