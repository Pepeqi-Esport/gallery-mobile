import 'package:flutter/services.dart';

class EnvConfig {
  static const String _defaultGithubRepoUrl = 'https://github.com/Pepeqi-Esport/gallery-mobile';

  static final Map<String, String> _values = <String, String>{};
  static bool _loaded = false;

  static Future<void> ensureLoaded() async {
    if (_loaded) {
      return;
    }
    _loaded = true;

    try {
      final raw = await rootBundle.loadString('.env');
      for (final rawLine in raw.split('\n')) {
        final line = rawLine.trim();
        if (line.isEmpty || line.startsWith('#')) {
          continue;
        }
        final separatorIndex = line.indexOf('=');
        if (separatorIndex <= 0) {
          continue;
        }
        final key = line.substring(0, separatorIndex).trim();
        final value = line.substring(separatorIndex + 1).trim();
        if (key.isNotEmpty) {
          _values[key] = value;
        }
      }
    } catch (_) {
      // Fall back to default values if `.env` cannot be loaded.
    }
  }

  static String _get(String key, String fallback) {
    final value = _values[key];
    if (value != null && value.isNotEmpty) {
      return value;
    }
    return fallback;
  }

  static String get githubRepoUrl => _get('GITHUB_REPO_URL', _defaultGithubRepoUrl);
}
