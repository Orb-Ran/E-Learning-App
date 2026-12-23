import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:cryptography_plus/cryptography_plus.dart';

import '../database/mysql_database.dart';
import '../models/api_exception.dart';
import '../models/user.dart';

class AuthService {
  AuthService(this._database);

  final MySqlDatabase _database;
  final Random _random = Random.secure();
  final Argon2id _passwordHasher = Argon2id(
    memory: 19 * 1024,
    iterations: 2,
    parallelism: 1,
    hashLength: 32,
  );

  Future<Map<String, Object>> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final existing = await _database.execute(
      'SELECT id FROM users WHERE email = :email LIMIT 1',
      {'email': normalizedEmail},
    );
    if (existing.rows.isNotEmpty) {
      throw const ApiException(
        409,
        'email_in_use',
        'Cette adresse e-mail est déjà utilisée.',
      );
    }

    final passwordHash = await _hashPassword(password);
    final result = await _database.execute(
      '''
      INSERT INTO users (full_name, email, phone, password_hash, role)
      VALUES (:name, :email, :phone, :password_hash, :role)
      ''',
      {
        'name': name.trim(),
        'email': normalizedEmail,
        'phone': phone,
        'password_hash': passwordHash,
        'role': role,
      },
    );
    final user = User(
      id: result.lastInsertID.toInt(),
      name: name.trim(),
      email: normalizedEmail,
      phone: phone,
      role: role,
    );
    return _createSession(user);
  }

  Future<Map<String, Object>> login({
    required String email,
    required String password,
    required String role,
  }) async {
    final result = await _database.execute(
      '''
      SELECT id, full_name, email, phone, password_hash, role
      FROM users
      WHERE email = :email
      LIMIT 1
      ''',
      {'email': email.trim().toLowerCase()},
    );
    if (result.rows.isEmpty) {
      throw const ApiException(
        401,
        'invalid_credentials',
        'Adresse e-mail ou mot de passe invalide.',
      );
    }

    final row = result.rows.first.assoc();
    if (row['role'] != role ||
        !await _verifyPassword(password, row['password_hash'] ?? '')) {
      throw const ApiException(
        401,
        'invalid_credentials',
        'Adresse e-mail ou mot de passe invalide.',
      );
    }
    return _createSession(_userFromRow(row));
  }

  Future<User> userForToken(String token) async {
    if (token.isEmpty || token.length > 200) {
      throw const ApiException(
        401,
        'unauthorized',
        'Une session valide est requise.',
      );
    }
    final tokenHash = sha256.convert(utf8.encode(token)).toString();
    final result = await _database.execute(
      '''
      SELECT u.id, u.full_name, u.email, u.phone, u.role
      FROM sessions s
      JOIN users u ON u.id = s.user_id
      WHERE s.token_hash = :token_hash AND s.expires_at > UTC_TIMESTAMP()
      LIMIT 1
      ''',
      {'token_hash': tokenHash},
    );
    if (result.rows.isEmpty) {
      throw const ApiException(
        401,
        'unauthorized',
        'La session a expiré ou n’est pas valide.',
      );
    }
    return _userFromRow(result.rows.first.assoc());
  }

  Future<void> logout(String token) async {
    if (token.isEmpty) return;
    await _database.execute(
      'DELETE FROM sessions WHERE token_hash = :token_hash',
      {'token_hash': sha256.convert(utf8.encode(token)).toString()},
    );
  }

  Future<User> updateProfile({
    required User currentUser,
    required String name,
    required String email,
    required String phone,
  }) async {
    final normalizedEmail = email.trim().toLowerCase();
    final duplicate = await _database.execute(
      'SELECT id FROM users WHERE email = :email AND id <> :id LIMIT 1',
      {'email': normalizedEmail, 'id': currentUser.id},
    );
    if (duplicate.rows.isNotEmpty) {
      throw const ApiException(
        409,
        'email_in_use',
        'Cette adresse e-mail est déjà utilisée.',
      );
    }
    await _database.execute(
      'UPDATE users SET full_name = :name, email = :email, phone = :phone WHERE id = :id',
      {
        'name': name.trim(),
        'email': normalizedEmail,
        'phone': phone,
        'id': currentUser.id,
      },
    );
    return User(
      id: currentUser.id,
      name: name.trim(),
      email: normalizedEmail,
      phone: phone,
      role: currentUser.role,
    );
  }

  Future<Map<String, Object>> _createSession(User user) async {
    final tokenBytes = List<int>.generate(32, (_) => _random.nextInt(256));
    final token = base64UrlEncode(tokenBytes).replaceAll('=', '');
    final tokenHash = sha256.convert(utf8.encode(token)).toString();
    await _database.execute(
      '''
      INSERT INTO sessions (token_hash, user_id, expires_at)
      VALUES (:token_hash, :user_id, DATE_ADD(UTC_TIMESTAMP(), INTERVAL 30 DAY))
      ''',
      {'token_hash': tokenHash, 'user_id': user.id},
    );
    return {'token': token, 'user': user.toJson()};
  }

  Future<String> _hashPassword(String password) async {
    final salt = List<int>.generate(16, (_) => _random.nextInt(256));
    final key = await _passwordHasher.deriveKeyFromPassword(
      password: password,
      nonce: salt,
    );
    return 'argon2id\$${base64UrlEncode(salt)}\$${base64UrlEncode(await key.extractBytes())}';
  }

  Future<bool> _verifyPassword(String password, String encoded) async {
    final parts = encoded.split('\$');
    if (parts.length != 3 || parts.first != 'argon2id') return false;
    try {
      final salt = base64Url.decode(base64Url.normalize(parts[1]));
      final expected = base64Url.decode(base64Url.normalize(parts[2]));
      final actual = await _passwordHasher.deriveKeyFromPassword(
        password: password,
        nonce: salt,
      );
      final actualBytes = await actual.extractBytes();
      if (actualBytes.length != expected.length) return false;
      var difference = 0;
      for (var index = 0; index < expected.length; index++) {
        difference |= expected[index] ^ actualBytes[index];
      }
      return difference == 0;
    } on FormatException {
      return false;
    }
  }

  User _userFromRow(Map<String, dynamic> row) => User(
    id: int.parse(row['id'].toString()),
    name: row['full_name'].toString(),
    email: row['email'].toString(),
    phone: row['phone']?.toString() ?? '',
    role: row['role'].toString(),
  );
}
