import 'dart:convert';

import 'package:gallery/app/models/app_update_model.dart';
import 'package:gallery/config/env_config.dart';
import 'package:http/http.dart' as http;

class AppUpdateApi {
  static const Duration _timeout = Duration(seconds: 10);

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
}
