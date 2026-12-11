import 'dart:convert';
import 'dart:io';

import 'package:gallery/app/models/app_update_model.dart';
import 'package:gallery/config/env_config.dart';
import 'package:http/http.dart' as http;

class AppUpdateApi {
  static const Duration _timeout = Duration(seconds: 10);
  static const String _downloadDirPath = '/storage/emulated/0/Download';

  Future<AppUpdateModel?> fetchLatestApplication() async {
    await EnvConfig.ensureLoaded();

    final baseUrl = EnvConfig.apiUpdateUrl.replaceAll(RegExp(r'/+$'), '');
    final appCode = Uri.encodeQueryComponent(EnvConfig.apiUpdateCode);
    final uri = Uri.parse('$baseUrl/api/application/detail?code=$appCode');
    final response = await http.get(uri).timeout(_timeout);

    if (response.statusCode != 200) {
      return null;
    }

    final decoded = jsonDecode(response.body);
    if (decoded is! Map<String, dynamic>) {
      return null;
    }

    final status = decoded['status'];
    if (status != true) {
      return null;
    }

    final data = decoded['data'];
    if (data is! Map<String, dynamic>) {
      return null;
    }

    return AppUpdateModel.fromJson(data);
  }

  /// Downloads the update file into Main Storage -> Download (`/storage/emulated/0/Download`).
  Future<File> downloadUpdateFile({
    required String url,
    required String fileName,
    void Function(int receivedBytes, int totalBytes)? onProgress,
  }) async {
    final uri = Uri.parse(url);
    final downloadDir = Directory(_downloadDirPath);
    if (!await downloadDir.exists()) {
      await downloadDir.create(recursive: true);
    }

    final targetFile = File('${downloadDir.path}/$fileName');
    final client = http.Client();
    IOSink? sink;

    try {
      final request = http.Request('GET', uri);
      final response = await client.send(request);

      if (response.statusCode != 200) {
        throw HttpException('Download failed with status ${response.statusCode}', uri: uri);
      }

      final totalBytes = response.contentLength ?? -1;
      var receivedBytes = 0;

      sink = targetFile.openWrite();
      await for (final chunk in response.stream) {
        sink.add(chunk);
        receivedBytes += chunk.length;
        if (onProgress != null) {
          onProgress(receivedBytes, totalBytes);
        }
      }
      await sink.flush();
      return targetFile;
    } finally {
      await sink?.close();
      client.close();
    }
  }
}
