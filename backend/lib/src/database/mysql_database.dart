import 'package:mysql_client_plus/mysql_client_plus.dart';

import '../config/app_config.dart';

class MySqlDatabase {
  MySqlDatabase(this.config);

  final AppConfig config;
  late final MySQLConnectionPool _pool = MySQLConnectionPool(
    host: config.mysqlHost,
    port: config.mysqlPort,
    userName: config.mysqlUser,
    password: config.mysqlPassword,
    databaseName: config.mysqlDatabase,
    maxConnections: 10,
    secure: config.mysqlSecure,
    allowPublicKeyRetrieval:
        !config.mysqlSecure && _isLoopback(config.mysqlHost),
    collation: 'utf8mb4_general_ci',
  );

  Future<void> initialize() async {
    await _pool.execute('''
      CREATE TABLE IF NOT EXISTS users (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
        full_name VARCHAR(120) NOT NULL,
        email VARCHAR(254) NOT NULL UNIQUE,
        password_hash VARCHAR(512) NOT NULL,
        role ENUM('student', 'teacher') NOT NULL,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
      ) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
    ''');
    final phoneColumn = await _pool.execute('''
      SELECT COUNT(*) AS total
      FROM information_schema.COLUMNS
      WHERE TABLE_SCHEMA = DATABASE()
        AND TABLE_NAME = 'users'
        AND COLUMN_NAME = 'phone'
    ''');
    if (int.parse(phoneColumn.rows.first.assoc()['total'].toString()) == 0) {
      await _pool.execute(
        "ALTER TABLE users ADD COLUMN phone VARCHAR(32) NOT NULL DEFAULT '' AFTER email",
      );
    }
    await _pool.execute('''
      CREATE TABLE IF NOT EXISTS sessions (
        token_hash CHAR(64) NOT NULL PRIMARY KEY,
        user_id BIGINT UNSIGNED NOT NULL,
        expires_at DATETIME NOT NULL,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_sessions_user FOREIGN KEY (user_id)
          REFERENCES users(id) ON DELETE CASCADE,
        INDEX idx_sessions_expiration (expires_at)
      ) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
    ''');
    await _pool.execute('''
      CREATE TABLE IF NOT EXISTS courses (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
        teacher_id BIGINT UNSIGNED NOT NULL,
        title VARCHAR(180) NOT NULL,
        description TEXT NOT NULL,
        category VARCHAR(60) NOT NULL,
        lesson_count INT UNSIGNED NOT NULL DEFAULT 1,
        modules_json LONGTEXT NOT NULL,
        resources_json LONGTEXT NOT NULL,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_courses_teacher FOREIGN KEY (teacher_id)
          REFERENCES users(id) ON DELETE CASCADE,
        INDEX idx_courses_category (category)
      ) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
    ''');
    await _pool.execute('''
      CREATE TABLE IF NOT EXISTS course_resources (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
        course_id BIGINT UNSIGNED NOT NULL,
        uploader_id BIGINT UNSIGNED NOT NULL,
        original_file_name VARCHAR(180) NOT NULL,
        storage_key CHAR(36) NOT NULL UNIQUE,
        resource_type ENUM('pdf', 'video') NOT NULL,
        content_type VARCHAR(80) NOT NULL,
        size_bytes BIGINT UNSIGNED NOT NULL,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        CONSTRAINT fk_resources_course FOREIGN KEY (course_id)
          REFERENCES courses(id) ON DELETE CASCADE,
        CONSTRAINT fk_resources_uploader FOREIGN KEY (uploader_id)
          REFERENCES users(id) ON DELETE CASCADE,
        INDEX idx_resources_course (course_id, resource_type)
      ) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
    ''');
    await _pool.execute('''
      CREATE TABLE IF NOT EXISTS enrollments (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
        student_id BIGINT UNSIGNED NOT NULL,
        course_id BIGINT UNSIGNED NOT NULL,
        progress DECIMAL(5,2) NOT NULL DEFAULT 0,
        created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        UNIQUE KEY uq_enrollment_student_course (student_id, course_id),
        CONSTRAINT fk_enrollments_student FOREIGN KEY (student_id)
          REFERENCES users(id) ON DELETE CASCADE,
        CONSTRAINT fk_enrollments_course FOREIGN KEY (course_id)
          REFERENCES courses(id) ON DELETE CASCADE
      ) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
    ''');
    await _pool.execute('''
      CREATE TABLE IF NOT EXISTS completed_lessons (
        id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
        enrollment_id BIGINT UNSIGNED NOT NULL,
        lesson_index INT UNSIGNED NOT NULL,
        completed_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
        UNIQUE KEY uq_completed_enrollment_lesson (enrollment_id, lesson_index),
        CONSTRAINT fk_completed_lesson_enrollment FOREIGN KEY (enrollment_id)
          REFERENCES enrollments(id) ON DELETE CASCADE
      ) CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci
    ''');
    await _seedCatalog();
  }

  Future<void> _seedCatalog() async {
    final teacherResult = await _pool.execute('''
      INSERT INTO users (full_name, email, password_hash, role)
      VALUES ('NOVA Learning', 'catalog@nova.local', 'system-seed', 'teacher')
      ON DUPLICATE KEY UPDATE id = LAST_INSERT_ID(id)
    ''');
    final teacherId = teacherResult.lastInsertID;
    const seedCourses = [
      (
        'Fondamentaux du design',
        'Découvrir les bases de la composition, de la couleur et de la typographie.',
        'Design',
        12,
      ),
      (
        'Développement mobile',
        'Concevoir une application mobile avec Flutter.',
        'Programmation',
        24,
      ),
      (
        'Stratégie d’entreprise',
        'Construire une stratégie claire et durable.',
        'Business',
        18,
      ),
      (
        'Marketing digital',
        'Créer une stratégie digitale efficace et mesurable.',
        'Business',
        16,
      ),
    ];
    for (final course in seedCourses) {
      await _pool.execute(
        '''
        INSERT INTO courses
          (teacher_id, title, description, category, lesson_count,
           modules_json, resources_json)
        SELECT :teacher_id, :title, :description, :category, :lessons, '[]', '{}'
        WHERE NOT EXISTS (SELECT id FROM courses WHERE title = :existing_title)
        ''',
        {
          'teacher_id': teacherId,
          'title': course.$1,
          'existing_title': course.$1,
          'description': course.$2,
          'category': course.$3,
          'lessons': course.$4,
        },
      );
    }
  }

  Future<void> close() => _pool.close();

  Future<T> transaction<T>(Future<T> Function(MySQLConnection) action) =>
      _pool.transactional(action);

  Future<IResultSet> execute(
    String query, [
    Map<String, dynamic> parameters = const {},
  ]) => _pool.execute(query, parameters);

  bool _isLoopback(String host) {
    final normalizedHost = host.toLowerCase();
    return normalizedHost == 'localhost' ||
        normalizedHost == '127.0.0.1' ||
        normalizedHost == '::1';
  }
}
