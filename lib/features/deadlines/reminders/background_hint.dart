import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ingestion/ingestion_providers.dart' show appKvProvider;

/// Phone brands whose battery manager freezes background apps and DELETES
/// their scheduled alarms (seen on a vivo V30 Pro: `dumpsys alarm` removal
/// reason "frozen"). On these, reminders only arrive after the user allows
/// Backbench to run in the background.
const _strictBrands = {
  'vivo', 'iqoo', 'oppo', 'realme', 'oneplus', //
  'xiaomi', 'redmi', 'poco', 'huawei', 'honor',
};

/// Whether [manufacturer] (Android `Build.MANUFACTURER`) is a strict brand.
bool brandBlocksReminders(String manufacturer) =>
    _strictBrands.contains(manufacturer.trim().toLowerCase());

/// Shared by the Reminders card and the first-reminder dialog.
const kBackgroundHintTitle = 'Your phone may block reminders';
const kBackgroundHintBody =
    'To save battery, your phone can stop Backbench in the background and '
    'drop its reminders. Allow it to run in the background:';

/// Where to find the setting, in the phone's own words where we know them.
String backgroundSettingSteps(String manufacturer) {
  final b = manufacturer.trim().toLowerCase();
  if (b == 'vivo' || b == 'iqoo') {
    return 'Settings → Battery → Background power control → Backbench → '
        'Allow.';
  }
  return 'App info → Battery → allow background activity (No restrictions), '
      'and turn on Auto-start if your phone has it.';
}

/// Tiny platform bridge (MainActivity.kt, channel "com.sanjay.backbench/device").
/// Behind an interface so tests and a later iOS build can swap it.
abstract class DeviceInfo {
  Future<String> manufacturer();

  /// Model and Android version, e.g. "vivo V2319, Android 16".
  Future<String> describe();

  /// Opens Android's App info page for Backbench (it links to Battery on
  /// every brand). We avoid REQUEST_IGNORE_BATTERY_OPTIMIZATIONS: Play
  /// restricts it, and it does not cover vivo's freezer anyway.
  Future<void> openAppSettings();

  /// Deletes everything the app has stored, like "Clear data" in Android's
  /// settings. On success Android also closes the app, so this normally never
  /// returns; false means Android refused.
  Future<bool> deleteAllData();
}

class ChannelDeviceInfo implements DeviceInfo {
  static const _channel = MethodChannel('com.sanjay.backbench/device');

  @override
  Future<String> manufacturer() async =>
      await _channel.invokeMethod<String>('manufacturer') ?? '';

  @override
  Future<String> describe() async =>
      await _channel.invokeMethod<String>('describe') ?? '';

  @override
  Future<void> openAppSettings() => _channel.invokeMethod('openAppSettings');

  @override
  Future<bool> deleteAllData() async =>
      await _channel.invokeMethod<bool>('deleteAllData') ?? false;
}

final deviceInfoProvider = Provider<DeviceInfo>((ref) => ChannelDeviceInfo());

const kBackgroundHintDoneKey = 'background_hint_done';

/// The phone's brand if the "allow background activity" hint should be
/// shown (strict brand and not yet confirmed by the user), else null.
final backgroundHintProvider = FutureProvider<String?>((ref) async {
  try {
    final brand = await ref.watch(deviceInfoProvider).manufacturer();
    if (!brandBlocksReminders(brand)) return null;
    final done = await ref
        .watch(appKvProvider)
        .getString(kBackgroundHintDoneKey);
    return done == 'true' ? null : brand;
  } on PlatformException {
    return null; // No hint is better than a crash.
  } on MissingPluginException {
    return null;
  }
});
