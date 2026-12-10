import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class LocalNotifications {
  static const _channel = MethodChannel('familyshield/notifications');
  static Future<bool> showDemo() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      return await _channel.invokeMethod<bool>('showDemo') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
