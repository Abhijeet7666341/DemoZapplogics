import 'package:demo/screens/order_history_screen.dart';
import 'package:demo/screens/profile_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../services/mock_api_service.dart';
import '../services/cache_manager.dart';
import '../blocs/profile/profile_bloc.dart';
import '../blocs/profile/profile_event.dart';
import '../blocs/order/order_bloc.dart';
import '../blocs/order/order_event.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  late final List<Widget> _screens;

  @override
  void initState() {
    super.initState();
    _screens = [const ProfileScreen(), const OrderHistoryScreen()];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) => setState(() => _currentIndex = index),
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
          BottomNavigationBarItem(icon: Icon(Icons.shopping_bag), label: 'Orders'),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _syncData(context),
        tooltip: 'Sync Data',
        child: const Icon(Icons.sync),
      ),
    );
  }

  Future<void> _syncData(BuildContext context) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cacheManager = CacheManager(prefs);
      final apiService = MockApiService(cacheManager);
      await apiService.syncPendingChanges();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Sync completed successfully!')));
        context.read<ProfileBloc>().add(LoadProfile());
        context.read<OrderBloc>().add(RefreshOrders());
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sync failed: $e')));
      }
    }
  }
}
