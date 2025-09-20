import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkService {
  static Future<bool> isConnected() async {
    final connectivityResult = await Connectivity().checkConnectivity();
    return connectivityResult != ConnectivityResult.none;
  }

  static Stream<bool> get connectivityStream {
    return Connectivity().onConnectivityChanged.map((ConnectivityResult result) => result != ConnectivityResult.none);
  }
}
