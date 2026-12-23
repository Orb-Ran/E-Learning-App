import 'dart:io';

class AppConfig {
  const AppConfig({
    required this.host,
    required this.port,
    required this.mysqlHost,
    required this.mysqlPort,
    required this.mysqlUser,
    required this.mysqlPassword,
    required this.mysqlDatabase,
    required this.mysqlSecure,
    required this.mediaStoragePath,
  });

  final String host;
  final int port;
  final String mysqlHost;
  final int mysqlPort;
  final String mysqlUser;
  final String mysqlPassword;
  final String mysqlDatabase;
  final bool mysqlSecure;
  final String mediaStoragePath;

  static Future<AppConfig> load() async {
    final values = <String, String>{};
    final envFile = File('.env');
    if (await envFile.exists()) {
      final lines = await envFile.readAsLines();
      for (var index = 0; index < lines.length; index++) {
        final line = lines[index].trim();
        if (line.isEmpty || line.startsWith('#')) continue;
        final separator = line.indexOf('=');
        if (separator <= 0) {
          throw FormatException('Invalid .env entry on line ${index + 1}.');
        }
        final key = line.substring(0, separator).trim();
        var value = line.substring(separator + 1).trim();
        if (value.length >= 2 &&
            ((value.startsWith('"') && value.endsWith('"')) ||
                (value.startsWith("'") && value.endsWith("'")))) {
          value = value.substring(1, value.length - 1);
        }
        values[key] = value;
      }
    }
    values.addAll(Platform.environment);
    return AppConfig._fromValues(values);
  }

  factory AppConfig.fromEnvironment() {
    return AppConfig._fromValues(Platform.environment);
  }

  factory AppConfig._fromValues(Map<String, String> environment) {
    return AppConfig(
      host: environment['HOST'] ?? '0.0.0.0',
      port: _readPort(environment['PORT'], 8080, 'PORT'),
      mysqlHost: environment['MYSQL_HOST'] ?? '127.0.0.1',
      mysqlPort: _readPort(environment['MYSQL_PORT'], 3306, 'MYSQL_PORT'),
      mysqlUser: environment['MYSQL_USER'] ?? 'nova',
      mysqlPassword: environment['MYSQL_PASSWORD'] ?? '',
      mysqlDatabase: environment['MYSQL_DATABASE'] ?? 'nova_learning',
      mysqlSecure: environment['MYSQL_SECURE']?.toLowerCase() == 'true',
      mediaStoragePath: environment['MEDIA_STORAGE_PATH'] ?? 'storage/uploads',
    );
  }

  static int _readPort(String? value, int fallback, String name) {
    if (value == null || value.isEmpty) return fallback;
    final port = int.tryParse(value);
    if (port == null || port < 1 || port > 65535) {
      throw FormatException('$name must be a valid TCP port.');
    }
    return port;
  }
}
