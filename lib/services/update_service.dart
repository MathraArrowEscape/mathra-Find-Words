import 'dart:convert';
import 'dart:io';

import 'native.dart';

/// Set automatically by the GitHub workflow (--dart-define=GH_REPO=owner/name).
const githubRepo = String.fromEnvironment(
  'GH_REPO',
  defaultValue: 'denuvan-akash/FindWords',
);

class UpdateInfo {
  final String version;
  final String notes;
  final String apkUrl;
  final int size;

  const UpdateInfo(this.version, this.notes, this.apkUrl, this.size);
}

abstract final class UpdateService {
  /// Returns null when already up to date. Throws when the check fails.
  static Future<UpdateInfo?> check() async {
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 10);
    try {
      final request = await client.getUrl(
        Uri.parse('https://api.github.com/repos/$githubRepo/releases/latest'),
      );
      request.headers
        ..set(HttpHeaders.userAgentHeader, 'mathra-find-words')
        ..set(HttpHeaders.acceptHeader, 'application/vnd.github+json');
      final response = await request.close().timeout(const Duration(seconds: 15));
      if (response.statusCode == 404) return null; // no release yet
      if (response.statusCode != 200) {
        throw HttpException('GitHub ${response.statusCode}');
      }
      final json = jsonDecode(await response.transform(utf8.decoder).join())
          as Map<String, dynamic>;
      final latest = (json['tag_name'] as String).replaceFirst('v', '');
      if (!isNewer(latest, await Native.versionName())) return null;
      for (final asset in json['assets'] as List) {
        final name = asset['name'] as String;
        if (name.endsWith('.apk')) {
          return UpdateInfo(
            latest,
            (json['body'] as String?) ?? '',
            asset['browser_download_url'] as String,
            asset['size'] as int,
          );
        }
      }
      return null;
    } finally {
      client.close();
    }
  }

  static bool isNewer(String a, String b) {
    List<int> parts(String v) =>
        v.split(RegExp(r'[.+-]')).map((e) => int.tryParse(e) ?? 0).toList();
    final x = parts(a), y = parts(b);
    for (var i = 0; i < 3; i++) {
      final l = i < x.length ? x[i] : 0;
      final r = i < y.length ? y[i] : 0;
      if (l != r) return l > r;
    }
    return false;
  }

  static Future<String> download(
    UpdateInfo info,
    void Function(double) onProgress,
  ) async {
    final dir = Directory('${await Native.cacheDir()}/updates');
    await dir.create(recursive: true);
    final file = File('${dir.path}/update.apk');
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 15);
    try {
      final request = await client.getUrl(Uri.parse(info.apkUrl));
      request.headers.set(HttpHeaders.userAgentHeader, 'mathra-find-words');
      final response = await request.close();
      if (response.statusCode != 200) {
        throw HttpException('Download ${response.statusCode}');
      }
      final sink = file.openWrite();
      var received = 0;
      try {
        await for (final chunk in response.timeout(const Duration(seconds: 30))) {
          sink.add(chunk);
          received += chunk.length;
          if (info.size > 0) onProgress(received / info.size);
        }
      } finally {
        await sink.close();
      }
      if (info.size > 0 && received != info.size) {
        throw const HttpException('Incomplete download');
      }
      return file.path;
    } finally {
      client.close();
    }
  }
}
