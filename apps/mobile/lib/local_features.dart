import 'dart:io';
import 'package:flutter/services.dart';

class LocalFeatures {
  static const channel = MethodChannel('ai.anuvach/local_features');
  Future<bool> startMicrophone(String language) async =>
      await channel.invokeMethod<bool>('startMic', {'language': language}) ??
      false;
  Future<void> stopMicrophone() => channel.invokeMethod<void>('stopMic');
  Future<List<Map<String, dynamic>>> apps() async {
    if (!Platform.isAndroid) throw UnsupportedError('iOS');
    final list = await channel.invokeListMethod<dynamic>('listApps') ?? [];
    return list.map((item) => Map<String, dynamic>.from(item as Map)).toList();
  }

  Future<Uint8List?> appIcon(String package) =>
      channel.invokeMethod<Uint8List>('appIcon', {'package': package});
  Future<String> securityBriefing() async {
    final settings = await channel.invokeMapMethod<String, dynamic>(
      'securitySettings',
    );
    if (settings == null) throw StateError('Device settings unavailable');
    final services = (settings['services'] as List).cast<Map>();
    final serviceDetails = [
      for (final service in services)
        switch ((service['readsScreen'], service['performsGestures'])) {
          (true, true) => '• ${service['label']}: can read screen content and perform gestures.',
          (true, _) => '• ${service['label']}: can read screen content.',
          (_, true) => '• ${service['label']}: can perform gestures.',
          _ => '• ${service['label']}',
        },
    ].join('\n');
    return [
      settings['screenLock'] == true
          ? 'A secure screen lock is configured.'
          : 'Set a PIN, pattern, or password in Android Settings to protect this device.',
      if (services.isEmpty)
        'Android reports no enabled accessibility services.'
      else ...[
        'Enabled accessibility services:\n$serviceDetails',
        'Review unfamiliar services in Settings → Accessibility, especially those that can read screen content or perform gestures. Keep any services you rely on.',
      ],
      'These checks cover screen lock and accessibility only. An enabled service alone does not establish misuse.',
    ].join('\n\n');
  }

  Future<void> openAccessibility() =>
      channel.invokeMethod<void>('openAccessibility');
  Future<void> openLink(Uri uri) =>
      channel.invokeMethod<void>('openLink', {'url': uri.toString()});
  Future<void> openApp(String package) =>
      channel.invokeMethod<void>('openApp', {'package': package});
}
