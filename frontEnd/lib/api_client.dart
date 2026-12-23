import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'course_model.dart';

class AppUser {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.phone,
    required this.role,
  });

  final int id;
  final String name;
  final String email;
  final String phone;
  final String role;

  factory AppUser.fromJson(Map<String, dynamic> json) => AppUser(
    id: json['id'] as int,
    name: json['name'] as String,
    email: json['email'] as String,
    phone: json['phone'] as String? ?? '',
    role: json['role'] as String,
  );
}

class ApiClientException implements Exception {
  const ApiClientException(this.message);

  final String message;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient({http.Client? client, Uri? baseUri})
    : _client = client ?? http.Client(),
      _baseUri =
          baseUri ??
          Uri.parse(
            const String.fromEnvironment(
              'API_BASE_URL',
              defaultValue: 'http://localhost:8080',
            ),
          );

  static final ApiClient instance = ApiClient();

  http.Client _client;
  final Uri _baseUri;

  String? token;
  AppUser? currentUser;
  Map<String, String> get authorizationHeaders {
    final sessionToken = token;
    return sessionToken == null
        ? const {}
        : {'Authorization': 'Bearer $sessionToken'};
  }

  void setClientForTesting(http.Client client) {
    _client = client;
  }

  Future<void> login({
    required String email,
    required String password,
    required String role,
  }) async {
    await _setSession(
      await _send(
        'POST',
        '/api/auth/login',
        body: {'email': email, 'password': password, 'role': role},
      ),
    );
  }

  Future<void> register({
    required String name,
    required String email,
    required String phone,
    required String password,
    required String role,
  }) async {
    await _setSession(
      await _send(
        'POST',
        '/api/auth/register',
        body: {
          'name': name,
          'email': email,
          'phone': phone,
          'password': password,
          'role': role,
        },
      ),
    );
  }

  Future<void> updateProfile({
    required String name,
    required String email,
    required String phone,
  }) async {
    final response = await _send(
      'PATCH',
      '/api/me',
      authenticated: true,
      body: {'name': name, 'email': email, 'phone': phone},
    );
    currentUser = AppUser.fromJson(response['user'] as Map<String, dynamic>);
  }

  Future<void> logout() async {
    if (token != null) {
      await _send('POST', '/api/auth/logout', authenticated: true);
    }
    token = null;
    currentUser = null;
  }

  Future<List<AppCourse>> loadCourses() async {
    final response = await _send('GET', '/api/courses', authenticated: true);
    final courses = (response['courses'] as List<dynamic>)
        .map((item) => _courseFromJson(item as Map<String, dynamic>))
        .toList();
    CourseCatalog.courses
      ..clear()
      ..addAll(courses);
    return courses;
  }

  Future<List<AppCourse>> loadEnrolledCourses() async {
    final response = await _send('GET', '/api/me/courses', authenticated: true);
    return (response['courses'] as List<dynamic>)
        .map((item) => _courseFromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<AppCourse> createCourse({
    required String title,
    required String description,
    required String category,
    required List<String> modules,
  }) async {
    final response = await _send(
      'POST',
      '/api/courses',
      authenticated: true,
      body: {
        'title': title,
        'description': description,
        'category': category,
        'modules': modules,
      },
    );
    final course = _courseFromJson(response['course'] as Map<String, dynamic>);
    CourseCatalog.courses.add(course);
    return course;
  }

  Future<void> enroll(int courseId) async {
    await _send('POST', '/api/courses/$courseId/enroll', authenticated: true);
  }

  Future<Map<String, dynamic>> updateLessonProgress({
    required int courseId,
    required int lessonIndex,
    required bool completed,
  }) async {
    final response = await _send(
      'PATCH',
      '/api/courses/$courseId/lessons/$lessonIndex/progress',
      authenticated: true,
      body: {'completed': completed},
    );
    return response['progress'] as Map<String, dynamic>;
  }

  Future<AppResource> uploadResource({
    required int courseId,
    required String fileName,
    required int sizeBytes,
    required String resourceType,
    required Stream<List<int>> data,
  }) async {
    final uri = _baseUri.replace(
      path: '${_baseUri.path}/api/courses/$courseId/resources',
      queryParameters: {'name': fileName, 'type': resourceType},
    );
    final request = http.StreamedRequest('POST', uri)
      ..contentLength = sizeBytes
      ..headers['Accept'] = 'application/json'
      ..headers['Content-Type'] = resourceType == 'pdf'
          ? 'application/pdf'
          : fileName.toLowerCase().endsWith('.webm')
          ? 'video/webm'
          : 'video/mp4';
    final sessionToken = token;
    if (sessionToken == null) {
      throw const ApiClientException('Connectez-vous pour continuer.');
    }
    request.headers['Authorization'] = 'Bearer $sessionToken';
    try {
      final responseFuture = _client
          .send(request)
          .timeout(const Duration(minutes: 5));
      try {
        await request.sink
            .addStream(data)
            .timeout(const Duration(minutes: 5));
      } finally {
        await request.sink.close();
      }
      final response = await responseFuture;
      final decoded = await _decodeResponse(response);
      return _resourceFromJson(decoded['resource'] as Map<String, dynamic>);
    } on TimeoutException {
      throw const ApiClientException(
        'L’envoi du fichier a expiré. Réessayez.',
      );
    } on ApiClientException {
      rethrow;
    } catch (error) {
      throw ApiClientException('Échec de l’envoi du fichier : $error');
    }
  }

  Uri resourceUri(String path) => _baseUri.resolve(path);

  Future<Map<String, dynamic>> loadTeacherSummary() async {
    final response = await _send(
      'GET',
      '/api/teacher/summary',
      authenticated: true,
    );
    return response['summary'] as Map<String, dynamic>;
  }

  Future<void> _setSession(Map<String, dynamic> response) async {
    token = response['token'] as String;
    currentUser = AppUser.fromJson(response['user'] as Map<String, dynamic>);
  }

  AppCourse _courseFromJson(Map<String, dynamic> json) {
    final category = json['category'] as String;
    final (icon, color) = switch (category) {
      'Design' => (Icons.palette_outlined, const Color(0xFFDDD6FE)),
      'Programmation' => (Icons.phone_android_rounded, const Color(0xFFBAE6FD)),
      'Business' => (Icons.business_center_outlined, const Color(0xFFBBF7D0)),
      _ => (Icons.language_rounded, const Color(0xFFFFEDD5)),
    };
    final resources = (json['resources'] as List<dynamic>? ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(_resourceFromJson)
        .toList();
    return AppCourse(
      id: (json['id'] as num).toInt(),
      title: json['title'] as String,
      description: json['description'] as String,
      category: category,
      lessons: (json['lessons'] as num).toInt(),
      icon: icon,
      color: color,
      modules: (json['modules'] as List<dynamic>? ?? const []).cast<String>(),
      resources: resources,
      completedLessons:
          (json['completedLessons'] as List<dynamic>? ?? const [])
              .whereType<num>()
              .map((index) => index.toInt())
              .toList(),
      progress: (json['progress'] as num?)?.toDouble() ?? 0,
      enrolled: json['enrolled'] as bool? ?? false,
      teacherName: json['teacherName'] as String? ?? '',
      enrollmentCount: (json['enrollmentCount'] as num?)?.toInt() ?? 0,
      averageProgress: (json['averageProgress'] as num?)?.toDouble() ?? 0,
    );
  }

  AppResource _resourceFromJson(Map<String, dynamic> json) => AppResource(
    id: (json['id'] as num).toInt(),
    courseId: (json['courseId'] as num).toInt(),
    fileName: json['fileName'] as String,
    type: json['resourceType'] as String,
    contentType: json['contentType'] as String,
    sizeBytes: (json['sizeBytes'] as num).toInt(),
    url: json['url'] as String,
  );

  Future<Map<String, dynamic>> _send(
    String method,
    String path, {
    bool authenticated = false,
    Map<String, Object?>? body,
  }) async {
    final request = http.Request(method, _baseUri.resolve(path))
      ..headers['Accept'] = 'application/json';
    if (body != null) {
      request.headers['Content-Type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    if (authenticated) {
      final sessionToken = token;
      if (sessionToken == null) {
        throw const ApiClientException('Connectez-vous pour continuer.');
      }
      request.headers['Authorization'] = 'Bearer $sessionToken';
    }

    try {
      final streamed = await _client
          .send(request)
          .timeout(const Duration(seconds: 15));
      return await _decodeResponse(streamed);
    } on TimeoutException {
      throw const ApiClientException('Le serveur ne répond pas. Réessayez.');
    } on http.ClientException {
      throw const ApiClientException(
        'Connexion au serveur impossible. Vérifiez son adresse et réessayez.',
      );
    } on FormatException {
      throw const ApiClientException('Réponse invalide du serveur.');
    }
  }

  Future<Map<String, dynamic>> _decodeResponse(
    http.StreamedResponse response,
  ) async {
    final fullResponse = await http.Response.fromStream(response);
    final decoded = fullResponse.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(fullResponse.body);
    if (decoded is! Map<String, dynamic>) {
      throw const ApiClientException('Réponse invalide du serveur.');
    }
    if (fullResponse.statusCode < 200 || fullResponse.statusCode >= 300) {
      final error = decoded['error'];
      final message = error is Map<String, dynamic>
          ? error['message'] as String? ?? 'La requête a échoué.'
          : 'La requête a échoué.';
      throw ApiClientException(message);
    }
    return decoded;
  }
}
