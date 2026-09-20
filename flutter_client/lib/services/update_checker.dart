import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';

const _releasesLatest =
    'https://api.github.com/repos/Yash8077/SaveState/releases/latest';

class AppUpdate {
  final String currentVersion;
  final String latestVersion;
  final int currentBuild;
  final int latestBuild;
  final String changelog;
  final String apkUrl;
  final int? apkBytes;

  const AppUpdate({
    required this.currentVersion,
    required this.latestVersion,
    required this.currentBuild,
    required this.latestBuild,
    required this.changelog,
    required this.apkUrl,
    this.apkBytes,
  });
}

int buildFromTag(String tag) {
  final match = RegExp(r'(\d+)\s*$').firstMatch(tag.trim());
  return int.tryParse(match?.group(1) ?? '') ?? 0;
}

int buildFromPackage(String version, String buildNumber) {
  final fromBuild = int.tryParse(buildNumber.trim()) ?? 0;
  if (fromBuild > 0) return fromBuild;
  final parts = version.replaceFirst(RegExp(r'^v'), '').split('.');
  if (parts.length >= 3) return int.tryParse(parts[2]) ?? 0;
  return 0;
}

String displayVersion(String raw, int build) {
  final trimmed = raw.replaceFirst(RegExp(r'^v'), '').trim();
  if (RegExp(r'^\d+\.\d+\.\d+').hasMatch(trimmed)) return trimmed;
  if (build > 0) return '1.0.$build';
  return trimmed.isEmpty ? '1.0.0' : trimmed;
}

Future<AppUpdate?> fetchLatestAppUpdate() async {
  if (kIsWeb) return null;

  final info = await PackageInfo.fromPlatform();
  final currentBuild = buildFromPackage(info.version, info.buildNumber);
  final currentVersion = displayVersion(info.version, currentBuild);

  final response = await http.get(
    Uri.parse(_releasesLatest),
    headers: const {
      'Accept': 'application/vnd.github+json',
      'User-Agent': 'SaveState',
    },
  );
  if (response.statusCode != 200) return null;

  final decoded = json.decode(response.body);
  if (decoded is! Map) return null;
  final body = Map<String, dynamic>.from(decoded);

  final tag = (body['tag_name'] as String?) ?? '';
  final latestBuild = buildFromTag(tag);
  if (latestBuild <= currentBuild) return null;

  String? apkUrl;
  int? apkBytes;
  final assets = body['assets'];
  if (assets is List) {
    for (final raw in assets) {
      if (raw is! Map) continue;
      final name = (raw['name'] as String?) ?? '';
      if (!name.toLowerCase().endsWith('.apk')) continue;
      apkUrl = raw['browser_download_url'] as String?;
      apkBytes = raw['size'] as int?;
      break;
    }
  }
  if (apkUrl == null || apkUrl.isEmpty) return null;

  final latestVersion = displayVersion(
    (body['name'] as String?)?.replaceFirst(RegExp(r'^SaveState\s+'), '') ??
        tag,
    latestBuild,
  );

  return AppUpdate(
    currentVersion: currentVersion,
    latestVersion: latestVersion,
    currentBuild: currentBuild,
    latestBuild: latestBuild,
    changelog: ((body['body'] as String?) ?? '').trim(),
    apkUrl: apkUrl,
    apkBytes: apkBytes,
  );
}
