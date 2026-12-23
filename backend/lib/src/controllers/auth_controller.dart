import '../models/api_exception.dart';
import '../models/user.dart';
import '../services/auth_service.dart';

class AuthController {
  AuthController(this._service);

  final AuthService _service;

  Future<Map<String, Object>> register(Map<String, dynamic> body) {
    final name = _requiredString(body, 'name');
    final email = _email(body);
    final phone = _phone(body);
    final password = _password(body);
    final role = _role(body);
    return _service.register(
      name: name,
      email: email,
      phone: phone,
      password: password,
      role: role,
    );
  }

  Future<Map<String, Object>> login(Map<String, dynamic> body) {
    return _service.login(
      email: _email(body),
      password: _password(body),
      role: _role(body),
    );
  }

  Future<User> updateProfile(User user, Map<String, dynamic> body) {
    return _service.updateProfile(
      currentUser: user,
      name: _requiredString(body, 'name'),
      email: _email(body),
      phone: _phone(body),
    );
  }

  String _requiredString(Map<String, dynamic> body, String key) {
    final value = body[key];
    if (value is! String || value.trim().isEmpty) {
      throw ApiException(400, 'invalid_$key', 'Le champ $key est obligatoire.');
    }
    return value.trim();
  }

  String _email(Map<String, dynamic> body) {
    final email = _requiredString(body, 'email').toLowerCase();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      throw const ApiException(
        400,
        'invalid_email',
        'Adresse e-mail invalide.',
      );
    }
    return email;
  }

  String _phone(Map<String, dynamic> body) {
    final phone = _requiredString(body, 'phone');
    final digits = phone.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 ||
        digits.length > 15 ||
        !RegExp(r'^\+?[0-9().\-\s]+$').hasMatch(phone)) {
      throw const ApiException(
        400,
        'invalid_phone',
        'Saisissez un numéro de téléphone valide.',
      );
    }
    return phone;
  }

  String _password(Map<String, dynamic> body) {
    final password = _requiredString(body, 'password');
    if (password.length < 6) {
      throw const ApiException(
        400,
        'invalid_password',
        'Le mot de passe doit contenir au moins 6 caractères.',
      );
    }
    return password;
  }

  String _role(Map<String, dynamic> body) {
    final role = _requiredString(body, 'role');
    if (role != 'student' && role != 'teacher') {
      throw const ApiException(
        400,
        'invalid_role',
        'Le rôle doit être student ou teacher.',
      );
    }
    return role;
  }
}
