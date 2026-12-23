import 'dart:io';

import 'package:nova_learning_backend/src/config/app_config.dart';
import 'package:nova_learning_backend/src/database/mysql_database.dart';
import 'package:nova_learning_backend/src/http/api_server.dart';
import 'package:nova_learning_backend/src/services/auth_service.dart';
import 'package:nova_learning_backend/src/services/course_service.dart';

Future<void> main() async {
  final config = await AppConfig.load();
  final database = MySqlDatabase(config);

  try {
    await database.initialize();
    final server = ApiServer(
      host: config.host,
      port: config.port,
      authService: AuthService(database),
      courseService: CourseService(
        database,
        mediaDirectory: Directory(config.mediaStoragePath),
      ),
    );
    await server.start();
    stdout.writeln(
      'NOVA Learning API listening on ${config.host}:${config.port}',
    );
  } catch (error, stackTrace) {
    stderr.writeln('Unable to start the API: $error');
    stderr.writeln(stackTrace);
    await database.close();
    exitCode = 1;
  }
}
