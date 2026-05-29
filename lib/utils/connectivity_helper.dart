import 'dart:async';
import 'dart:io';

class ConnectivityHelper {
  static bool _isConnected = true;
  static final StreamController<bool> _connectionController = 
      StreamController<bool>.broadcast();

  static Stream<bool> get connectionStream => _connectionController.stream;
  static bool get isConnected => _isConnected;

  static Future<bool> checkConnection() async {
    try {
      final result = await InternetAddress.lookup('google.com')
          .timeout(const Duration(seconds: 5));
      
      final connected = result.isNotEmpty && result[0].rawAddress.isNotEmpty;
      _updateConnectionStatus(connected);
      return connected;
    } catch (e) {
      _updateConnectionStatus(false);
      return false;
    }
  }

  static void _updateConnectionStatus(bool connected) {
    if (_isConnected != connected) {
      _isConnected = connected;
      _connectionController.add(connected);
    }
  }

  static void dispose() {
    _connectionController.close();
  }
}