import 'package:nova_learning_backend/src/config/app_config.dart';
import 'package:nova_learning_backend/src/controllers/auth_controller.dart';
import 'package:nova_learning_backend/src/controllers/course_controller.dart';
import 'package:nova_learning_backend/src/database/mysql_database.dart';
import 'package:nova_learning_backend/src/models/api_exception.dart';
import 'package:nova_learning_backend/src/services/auth_service.dart';
import 'package:nova_learning_backend/src/services/course_service.dart';
import 'package:test/test.dart';

void main() {
  final config = AppConfig(
    host: '127.0.0.1',
    port: 8080,
    mysqlHost: '127.0.0.1',
    mysqlPort: 3306,
    mysqlUser: 'test',
    mysqlPassword: '',
    mysqlDatabase: 'test',
    mysqlSecure: false,
    mediaStoragePath: 'test-storage',
  );
  final database = MySqlDatabase(config);

  group('AuthController validation', () {
    final controller = AuthController(AuthService(database));

    test('rejects unsupported account roles before database access', () {
      expect(
        () => controller.register({
          'name': 'Test User',
          'email': 'test@example.com',
          'phone': '+33123456789',
          'password': 'secret123',
          'role': 'administrator',
        }),
        throwsA(
          isA<ApiException>().having(
            (error) => error.code,
            'code',
            'invalid_role',
          ),
        ),
      );
    });

    test('requires a phone number when creating an account', () {
      expect(
        () => controller.register({
          'name': 'Test User',
          'email': 'test@example.com',
          'password': 'secret123',
          'role': 'student',
        }),
        throwsA(
          isA<ApiException>().having(
            (error) => error.code,
            'code',
            'invalid_phone',
          ),
        ),
      );
    });

    test('rejects phone numbers outside the supported range', () {
      expect(
        () => controller.register({
          'name': 'Test User',
          'email': 'test@example.com',
          'phone': '123',
          'password': 'secret123',
          'role': 'student',
        }),
        throwsA(
          isA<ApiException>().having(
            (error) => error.code,
            'code',
            'invalid_phone',
          ),
        ),
      );
    });

    test('rejects passwords shorter than six characters', () {
      expect(
        () => controller.login({
          'email': 'test@example.com',
          'password': 'short',
          'role': 'student',
        }),
        throwsA(isA<ApiException>()),
      );
    });
  });

  test('CourseController requires a teacher before creating a course', () {
    final controller = CourseController(CourseService(database));
    expect(
      () => controller.create(null, const {}),
      throwsA(isA<ApiException>()),
    );
  });
}
