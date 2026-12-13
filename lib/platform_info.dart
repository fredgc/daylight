// Copyright 2026 Google LLC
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

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Queries host platform capabilities (e.g., Android TV Leanback feature).
class PlatformInfo {
  static const MethodChannel _channel = MethodChannel(
    'org.gchouse.daylight/platform',
  );

  static bool _isAndroidTv = false;

  /// True when running on an Android TV / Google TV device.
  static bool get isAndroidTv => _isAndroidTv;

  @visibleForTesting
  static set debugIsAndroidTv(bool value) => _isAndroidTv = value;

  static Future<void> initialize() async {
    if (kIsWeb || defaultTargetPlatform != TargetPlatform.android) {
      _isAndroidTv = false;
      return;
    }
    try {
      final result = await _channel.invokeMethod<bool>('isAndroidTv');
      _isAndroidTv = result ?? false;
    } catch (_) {
      _isAndroidTv = false;
    }
  }
}
