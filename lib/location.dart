// Copyright 2024 Google LLC
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//      http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:location/location.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalLocation {
  static const String _keyMode = 'location_mode';
  static const String _keyLatitude = 'location_latitude';
  static const String _keyLongitude = 'location_longitude';
  static const String _keyLabel = 'location_label';

  double latitude = 0.0;
  double longitude = 0.0;
  String? label;

  Location location = Location();
  StreamSubscription? listener;
  bool valid = false;
  bool auto_update = true;
  bool isManual = false;

  // Initialize from saved preferences, falling back to the location service.
  Future<void> init({VoidCallback? onUpdated}) async {
    final loadedManual = await loadSaved();
    if (loadedManual) {
      onUpdated?.call();
      return;
    }
    await refresh(onUpdated: onUpdated);
  }

  /// Loads persisted manual location from SharedPreferences if present.
  /// Returns true if a valid saved manual location was restored.
  Future<bool> loadSaved() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final mode = prefs.getString(_keyMode);
      if (mode == 'manual') {
        final savedLat = prefs.getDouble(_keyLatitude);
        final savedLon = prefs.getDouble(_keyLongitude);
        if (savedLat != null &&
            savedLon != null &&
            savedLat >= -90 &&
            savedLat <= 90 &&
            savedLon >= -180 &&
            savedLon <= 180) {
          latitude = savedLat;
          longitude = savedLon;
          final savedLabel = prefs.getString(_keyLabel);
          label = (savedLabel != null && savedLabel.trim().isNotEmpty)
              ? savedLabel.trim()
              : null;
          valid = true;
          auto_update = false;
          isManual = true;
          return true;
        }
      }
    } catch (_) {}
    return false;
  }

  /// Sets and persists a manual location (city or custom coordinates).
  Future<void> setManualLocation({
    required double latitude,
    required double longitude,
    String? label,
  }) async {
    if (latitude < -90 || latitude > 90) {
      throw ArgumentError.value(latitude, 'latitude', 'Must be in [-90, 90]');
    }
    if (longitude < -180 || longitude > 180) {
      throw ArgumentError.value(
        longitude,
        'longitude',
        'Must be in [-180, 180]',
      );
    }

    await listener?.cancel();
    listener = null;

    this.latitude = latitude;
    this.longitude = longitude;
    final trimmed = label?.trim();
    this.label = (trimmed != null && trimmed.isNotEmpty) ? trimmed : null;
    valid = true;
    auto_update = false;
    isManual = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyMode, 'manual');
      await prefs.setDouble(_keyLatitude, latitude);
      await prefs.setDouble(_keyLongitude, longitude);
      if (this.label != null) {
        await prefs.setString(_keyLabel, this.label!);
      } else {
        await prefs.remove(_keyLabel);
      }
    } catch (_) {}
  }

  /// Clears saved manual location and returns to automatic GPS/geolocation.
  Future<void> setAutoLocation({VoidCallback? onUpdated}) async {
    isManual = false;
    label = null;
    auto_update = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_keyMode);
      await prefs.remove(_keyLatitude);
      await prefs.remove(_keyLongitude);
      await prefs.remove(_keyLabel);
    } catch (_) {}
    await refresh(onUpdated: onUpdated);
  }

  void dispose() async {
    await listener?.cancel();
  }

  // Refresh the location from the service, if possible.
  // Also, turn on auto update (unless manual mode is active).
  Future<void> refresh({VoidCallback? onUpdated}) async {
    if (isManual) {
      return;
    }
    auto_update = true;

    await listener?.cancel();
    location = Location();

    try {
      await location.changeSettings(accuracy: LocationAccuracy.low);
    } catch (_) {}

    // On web, location_web 6.0.1's hasPermission() passes a JSBoxedDartObject
    // to navigator.permissions.query() which throws a TypeError. Calling
    // getLocation() directly triggers the browser geolocation prompt.
    if (!kIsWeb) {
      try {
        bool serviceEnabled = await location.serviceEnabled();
        if (!serviceEnabled) {
          serviceEnabled = await location.requestService();
          if (!serviceEnabled) {
            return;
          }
        }
        PermissionStatus permission = await location.hasPermission();
        if (permission == PermissionStatus.denied) {
          permission = await location.requestPermission();
          if (permission != PermissionStatus.granted &&
              permission != PermissionStatus.grantedLimited) {
            return;
          }
        }
      } catch (e) {
        debugPrint("Location permission/service check failed: $e");
        return;
      }
    }

    try {
      LocationData data = await location.getLocation();
      update(data);
      onUpdated?.call();
    } catch (e) {
      debugPrint("getLocation failed: $e");
    }

    try {
      listener = location.onLocationChanged.listen(
        (LocationData data) {
          update(data);
          onUpdated?.call();
        },
        onError: (Object error) {
          debugPrint("Location stream error: $error");
        },
      );
    } catch (e) {
      debugPrint("onLocationChanged failed: $e");
    }
  }

  // Convert the location to a string, for display or debug.
  @override
  String toString() {
    if (valid) {
      return "(${latitude.toStringAsFixed(2)}, "
          "${longitude.toStringAsFixed(2)})";
    }
    return "<unknown location>";
  }

  // Parse the string into a location, for debugging.
  // Also, turn off auto update.
  // Might throw a Parse exception.
  void transport(String locationString) {
    auto_update = false;
    // Trim off extra characters (whitespace and parentheses), and
    // split by the comma.
    locationString = locationString.replaceAll(' ', '');
    locationString = locationString.replaceAll('(', '');
    locationString = locationString.replaceAll(')', '');
    List<String> vals = locationString.split(',');
    print("split $locationString to $vals");
    if (vals.length != 2) {
      throw Exception("Location ($locationString) should have one comma.");
    }
    latitude = double.parse(vals[0]);
    longitude = double.parse(vals[1]);
    print("transport to $latitude, $longitude");
    valid = true;
  }

  void update(LocationData data) {
    if (!auto_update) {
      return;
    }
    if (data.latitude == null || data.longitude == null) {
      return;
    }
    latitude = data.latitude!;
    longitude = data.longitude!;
    valid = true;
  }
}
