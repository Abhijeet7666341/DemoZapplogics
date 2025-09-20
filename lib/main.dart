import 'package:demo/blocs/order/order_bloc.dart';
import 'package:demo/blocs/order/order_event.dart';
import 'package:demo/blocs/profile/profile_bloc.dart';
import 'package:demo/blocs/profile/profile_event.dart';
import 'package:demo/screens/main_screen.dart';
import 'package:demo/services/cache_manager.dart';
import 'package:demo/services/mock_api_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final cacheManager = CacheManager(prefs);
  final apiService = MockApiService(cacheManager);

  runApp(MyApp(apiService: apiService));
}

class MyApp extends StatelessWidget {
  final MockApiService apiService;

  const MyApp({super.key, required this.apiService});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Profile & Orders Demo',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
        appBarTheme: const AppBarTheme(backgroundColor: Colors.blue, foregroundColor: Colors.white, elevation: 0),
      ),
      home: MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => ProfileBloc(apiService)..add(LoadProfile())),
          BlocProvider(create: (context) => OrderBloc(apiService)..add(LoadOrders())),
        ],
        child: const MainScreen(),
      ),
    );
  }
}
