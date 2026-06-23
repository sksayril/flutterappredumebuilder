import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

class VersionCheckResult {
  final bool shouldUpdate;
  final String updateUrl;
  final String minimumVersion;
  final String currentVersion;

  VersionCheckResult({
    required this.shouldUpdate,
    required this.updateUrl,
    required this.minimumVersion,
    required this.currentVersion,
  });
}

class VersionChecker {
  // Replace this URL with the actual hosted URL of your update configuration JSON file
  static const String updateConfigUrl =
      'https://raw.githubusercontent.com/aryatech-projects/resumemaker-configs/main/update_config.json';

  /// Compares two version strings (e.g. "1.0.0" and "1.1.0").
  /// Returns true if [current] is less than [minimum].
  static bool isVersionLessThan(String current, String minimum) {
    try {
      List<int> currentParts = current.split('.').map((e) => int.tryParse(e) ?? 0).toList();
      List<int> minParts = minimum.split('.').map((e) => int.tryParse(e) ?? 0).toList();

      int maxLen = currentParts.length > minParts.length ? currentParts.length : minParts.length;
      for (int i = 0; i < maxLen; i++) {
        int currentPart = i < currentParts.length ? currentParts[i] : 0;
        int minPart = i < minParts.length ? minParts[i] : 0;
        if (currentPart < minPart) return true;
        if (currentPart > minPart) return false;
      }
    } catch (e) {
      debugPrint("Error comparing versions: $e");
    }
    return false;
  }

  /// Fetches the version configuration from the remote URL and checks if a force update is required.
  static Future<VersionCheckResult> checkForUpdate() async {
    String currentVersion = '1.0.0';
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      currentVersion = packageInfo.version;
    } catch (e) {
      debugPrint("Error getting package info: $e");
    }

    try {
      final response = await http.get(Uri.parse(updateConfigUrl)).timeout(
        const Duration(seconds: 3), // Bounded wait so the app splash screen doesn't hang offline
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final String minVersion = data['min_version'] ?? '1.0.0';
        final String updateUrl = data['update_url'] ??
            'https://play.google.com/store/apps/details?id=resumemaker.resumemaker';

        final bool shouldUpdate = isVersionLessThan(currentVersion, minVersion);

        return VersionCheckResult(
          shouldUpdate: shouldUpdate,
          updateUrl: updateUrl,
          minimumVersion: minVersion,
          currentVersion: currentVersion,
        );
      }
    } catch (e) {
      debugPrint("Failed to fetch update configuration (expected if offline): $e");
    }

    // Fallback: Proceed normally if network call fails/offline
    return VersionCheckResult(
      shouldUpdate: false,
      updateUrl: '',
      minimumVersion: '1.0.0',
      currentVersion: currentVersion,
    );
  }
}
