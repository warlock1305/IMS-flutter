import 'dart:io';

class AppConfig {
  AppConfig._();

  static String get baseUrl {
    // Android emulator uses 10.0.2.2 to reach host machine
    final host = Platform.isAndroid ? '10.0.2.2' : 'localhost';
    return 'http://$host:5050';
  }
}


