import 'dart:convert';
import 'dart:io';

import '../controllers/auth_controller.dart';
import '../controllers/course_controller.dart';
import '../models/api_exception.dart';
import '../models/user.dart';
import '../services/auth_service.dart';
import '../services/course_service.dart';

class ApiServer {
  ApiServer({
    required this.host,
    required this.port,
    required AuthService authService,
    required CourseService courseService,
  }) : _authService = authService,
       _authController = AuthController(authService),
       _courseController = CourseController(courseService);

  final String host;
  final int port;
  final AuthService _authService;
  final AuthController _authController;
  final CourseController _courseController;
  HttpServer? _server;

  Future<void> start() async {
    _server = await HttpServer.bind(host, port);
    _server!.listen((request) {
      _handle(request);
    });
  }

  Future<void> close() async {
    await _server?.close(force: true);
  }

  Future<void> _handle(HttpRequest request) async {
    request.response.headers
      ..set(HttpHeaders.accessControlAllowOriginHeader, '*')
      ..set(
        HttpHeaders.accessControlAllowMethodsHeader,
        'GET, POST, PATCH, OPTIONS',
      )
      ..set(
        HttpHeaders.accessControlAllowHeadersHeader,
        'Content-Type, Authorization',
      );
    if (request.method == 'OPTIONS') {
      request.response.statusCode = HttpStatus.noContent;
      await request.response.close();
      return;
    }

    try {
      final segments = request.uri.pathSegments;
      if (request.method == 'GET' && request.uri.path == '/health') {
        await _respond(request, 200, {'status': 'ok'});
      } else if (segments.length == 3 &&
          segments[0] == 'api' &&
          segments[1] == 'auth' &&
          segments[2] == 'register' &&
          request.method == 'POST') {
        await _respond(
          request,
          201,
          await _authController.register(await _body(request)),
        );
      } else if (segments.length == 3 &&
          segments[0] == 'api' &&
          segments[1] == 'auth' &&
          segments[2] == 'login' &&
          request.method == 'POST') {
        await _respond(
          request,
          200,
          await _authController.login(await _body(request)),
        );
      } else if (segments.length == 3 &&
          segments[0] == 'api' &&
          segments[1] == 'auth' &&
          segments[2] == 'logout' &&
          request.method == 'POST') {
        await _authService.logout(_bearer(request));
        await _respond(request, 200, {'message': 'Session fermée.'});
      } else if (request.uri.path == '/api/me' && request.method == 'GET') {
        final user = await _currentUser(request);
        await _respond(request, 200, {'user': user.toJson()});
      } else if (request.uri.path == '/api/me' && request.method == 'PATCH') {
        final user = await _currentUser(request);
        final updated = await _authController.updateProfile(
          user,
          await _body(request),
        );
        await _respond(request, 200, {'user': updated.toJson()});
      } else if (request.uri.path == '/api/courses' &&
          request.method == 'GET') {
        final user = await _optionalUser(request);
        await _respond(request, 200, {
          'courses': await _courseController.list(user),
        });
      } else if (request.uri.path == '/api/courses' &&
          request.method == 'POST') {
        final user = await _optionalUser(request);
        await _respond(request, 201, {
          'course': await _courseController.create(user, await _body(request)),
        });
      } else if (segments.length >= 3 &&
          segments[0] == 'api' &&
          segments[1] == 'courses') {
        await _courseRoute(request);
      } else if (request.uri.path == '/api/me/courses' &&
          request.method == 'GET') {
        final user = await _currentUser(request);
        await _respond(request, 200, {
          'courses': await _courseController.enrolledCourses(user),
        });
      } else if (request.uri.path == '/api/teacher/summary' &&
          request.method == 'GET') {
        final user = await _currentUser(request);
        await _respond(request, 200, {
          'summary': await _courseController.teacherSummary(user),
        });
      } else {
        throw const ApiException(404, 'not_found', 'Route introuvable.');
      }
    } on ApiException catch (error) {
      await _respond(request, error.statusCode, {
        'error': {'code': error.code, 'message': error.message},
      });
    } catch (error, stackTrace) {
      stderr.writeln('Request failed: $error');
      stderr.writeln(stackTrace);
      await _respond(request, 500, {
        'error': {
          'code': 'internal_error',
          'message': 'Une erreur interne est survenue.',
        },
      });
    }
  }

  Future<void> _courseRoute(HttpRequest request) async {
    final pathSegments = request.uri.pathSegments;
    final id = int.tryParse(pathSegments[2]);
    if (id == null || id < 1) {
      throw const ApiException(
        400,
        'invalid_course_id',
        'Identifiant de cours invalide.',
      );
    }
    final user = await _optionalUser(request);
    if (request.method == 'GET' && pathSegments.length == 3) {
      await _respond(request, 200, {
        'course': await _courseController.get(id, user),
      });
      return;
    }
    if (request.method == 'POST' &&
        pathSegments.length == 4 &&
        pathSegments[3] == 'enroll') {
      await _courseController.enroll(user, id);
      await _respond(request, 201, {'message': 'Inscription enregistrée.'});
      return;
    }
    if (request.method == 'POST' &&
        pathSegments.length == 4 &&
        pathSegments[3] == 'resources') {
      final fileName = request.uri.queryParameters['name'] ?? '';
      final resourceType = request.uri.queryParameters['type'] ?? '';
      final contentLength = request.contentLength;
      final resource = await _courseController.uploadResource(
        user: user,
        courseId: id,
        fileName: fileName,
        resourceType: resourceType,
        contentType: request.headers.contentType?.mimeType ?? '',
        contentLength: contentLength,
        data: request,
      );
      await _respond(request, 201, {'resource': resource});
      return;
    }
    if (request.method == 'GET' &&
        pathSegments.length == 6 &&
        pathSegments[3] == 'resources' &&
        pathSegments[5] == 'file') {
      final resourceId = int.tryParse(pathSegments[4]);
      if (resourceId == null || resourceId < 1) {
        throw const ApiException(
          400,
          'invalid_resource_id',
          'Identifiant de ressource invalide.',
        );
      }
      final resource = await _courseController.getResource(
        user: user,
        courseId: id,
        resourceId: resourceId,
      );
      await _streamResource(request, resource);
      return;
    }
    if (request.method == 'PATCH' &&
        pathSegments.length == 6 &&
        pathSegments[3] == 'lessons' &&
        pathSegments[5] == 'progress') {
      final lessonIndex = int.tryParse(pathSegments[4]);
      if (lessonIndex == null || lessonIndex < 0) {
        throw const ApiException(
          400,
          'invalid_lesson',
          'Identifiant de leçon invalide.',
        );
      }
      final body = await _body(request);
      final completed = body['completed'];
      if (completed is! bool) {
        throw const ApiException(
          400,
          'invalid_progress',
          'Le champ completed doit être vrai ou faux.',
        );
      }
      await _respond(
        request,
        200,
        {
          'progress': await _courseController.updateLessonProgress(
            user: user,
            courseId: id,
            lessonIndex: lessonIndex,
            completed: completed,
          ),
        },
      );
      return;
    }
    throw const ApiException(404, 'not_found', 'Route introuvable.');
  }

  Future<void> _streamResource(
    HttpRequest request,
    Map<String, Object> resource,
  ) async {
    final file = File(resource['_file']! as String);
    final size = await file.length();
    final range = request.headers.value(HttpHeaders.rangeHeader);
    var start = 0;
    var end = size - 1;
    var partial = false;
    if (range != null) {
      final match = RegExp(r'^bytes=(\d*)-(\d*)$').firstMatch(range);
      if (match == null || (match[1]!.isEmpty && match[2]!.isEmpty)) {
        request.response
          ..statusCode = HttpStatus.requestedRangeNotSatisfiable
          ..headers.set(HttpHeaders.contentRangeHeader, 'bytes */$size');
        await request.response.close();
        return;
      }
      if (match[1]!.isEmpty) {
        final suffixLength = int.tryParse(match[2]!);
        if (suffixLength == null || suffixLength <= 0) {
          request.response
            ..statusCode = HttpStatus.requestedRangeNotSatisfiable
            ..headers.set(HttpHeaders.contentRangeHeader, 'bytes */$size');
          await request.response.close();
          return;
        }
        start = (size - suffixLength).clamp(0, size).toInt();
      } else {
        final rangeStart = int.tryParse(match[1]!);
        final rangeEnd = match[2]!.isEmpty ? null : int.tryParse(match[2]!);
        if (rangeStart == null ||
            (match[2]!.isNotEmpty && rangeEnd == null)) {
          request.response
            ..statusCode = HttpStatus.requestedRangeNotSatisfiable
            ..headers.set(HttpHeaders.contentRangeHeader, 'bytes */$size');
          await request.response.close();
          return;
        }
        start = rangeStart;
        if (rangeEnd != null) end = rangeEnd;
      }
      if (start >= size || end < start) {
        request.response
          ..statusCode = HttpStatus.requestedRangeNotSatisfiable
          ..headers.set(HttpHeaders.contentRangeHeader, 'bytes */$size');
        await request.response.close();
        return;
      }
      end = end.clamp(0, size - 1).toInt();
      partial = true;
    }

    final length = end - start + 1;
    request.response
      ..statusCode = partial ? HttpStatus.partialContent : HttpStatus.ok
      ..headers.set(HttpHeaders.contentTypeHeader, resource['contentType']!)
      ..headers.set(HttpHeaders.acceptRangesHeader, 'bytes')
      ..headers.set(HttpHeaders.contentLengthHeader, '$length')
      ..headers.set(
        'Content-Disposition',
        "inline; filename*=UTF-8''${Uri.encodeComponent(resource['fileName']! as String)}",
      );
    if (partial) {
      request.response.headers.set(
        HttpHeaders.contentRangeHeader,
        'bytes $start-$end/$size',
      );
    }
    await request.response.addStream(file.openRead(start, end + 1));
    await request.response.close();
  }

  Future<Map<String, dynamic>> _body(HttpRequest request) async {
    final contentType = request.headers.contentType;
    if (contentType?.mimeType != 'application/json') {
      throw const ApiException(
        415,
        'content_type_required',
        'Le contenu doit être au format JSON.',
      );
    }
    dynamic decoded;
    try {
      decoded = jsonDecode(await utf8.decoder.bind(request).join());
    } on FormatException {
      throw const ApiException(
        400,
        'invalid_json',
        'Le corps de la requête doit contenir du JSON valide.',
      );
    }
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException(
        400,
        'invalid_body',
        'Le corps JSON doit être un objet.',
      );
    }
    return decoded;
  }

  Future<User?> _optionalUser(HttpRequest request) async {
    final authorization = request.headers.value(
      HttpHeaders.authorizationHeader,
    );
    if (authorization == null) return null;
    return _authService.userForToken(_bearer(request));
  }

  Future<User> _currentUser(HttpRequest request) async {
    final authorization = request.headers.value(
      HttpHeaders.authorizationHeader,
    );
    if (authorization == null) {
      throw const ApiException(
        401,
        'unauthorized',
        'Une session valide est requise.',
      );
    }
    return _authService.userForToken(_bearer(request));
  }

  String _bearer(HttpRequest request) {
    final value = request.headers.value(HttpHeaders.authorizationHeader) ?? '';
    if (!value.startsWith('Bearer ')) {
      throw const ApiException(
        401,
        'unauthorized',
        'Une session valide est requise.',
      );
    }
    return value.substring(7);
  }

  Future<void> _respond(
    HttpRequest request,
    int statusCode,
    Object payload,
  ) async {
    request.response
      ..statusCode = statusCode
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(payload));
    await request.response.close();
  }
}
