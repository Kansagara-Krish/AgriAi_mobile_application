import 'package:flutter/services.dart';

class DeviceLocation {
  const DeviceLocation({
    required this.latitude,
    required this.longitude,
    this.city,
  });

  final double latitude;
  final double longitude;
  final String? city;
}

/// Android foreground-location bridge used only for farmer planning features.
class DeviceLocationService {
  static const _channel = MethodChannel('com.agriai/location');

  Future<String> permissionStatus() async =>
      await _channel.invokeMethod<String>('permissionStatus') ?? 'denied';

  Future<String> requestPermission() async =>
      await _channel.invokeMethod<String>('requestPermission') ?? 'denied';

  Future<bool> isLocationEnabled() async =>
      await _channel.invokeMethod<bool>('isLocationEnabled') ?? false;

  Future<bool> areNotificationsEnabled() async =>
      await _channel.invokeMethod<bool>('areNotificationsEnabled') ?? false;

  Future<bool> openLocationSettings() async =>
      await _channel.invokeMethod<bool>('openLocationSettings') ?? false;

  Future<bool> openAppSettings() async =>
      await _channel.invokeMethod<bool>('openAppSettings') ?? false;

  Future<bool> openNotificationSettings() async =>
      await _channel.invokeMethod<bool>('openNotificationSettings') ?? false;

  Future<DeviceLocation> currentPosition() async {
    final position = await _channel
        .invokeMapMethod<String, dynamic>('currentPosition')
        .timeout(const Duration(seconds: 20));
    final latitude = (position?['latitude'] as num?)?.toDouble();
    final longitude = (position?['longitude'] as num?)?.toDouble();
    final city = position?['city']?.toString().trim();
    if (latitude == null ||
        longitude == null ||
        latitude < -90 ||
        latitude > 90 ||
        longitude < -180 ||
        longitude > 180) {
      throw PlatformException(
        code: 'location_unavailable',
        message: 'A valid current location was not returned.',
      );
    }
    return DeviceLocation(
      latitude: latitude,
      longitude: longitude,
      city: city == null || city.isEmpty ? null : city,
    );
  }
}
