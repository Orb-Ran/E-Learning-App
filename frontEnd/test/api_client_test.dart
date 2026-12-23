import 'dart:async';
import 'dart:convert';

import 'package:e_learning/api_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

void main() {
  test('starts the upload request before reading the file stream', () async {
    final client = _StreamingUploadClient();
    final apiClient = ApiClient(client: client)
      ..token = 'test-token';
    final data = StreamController<List<int>>();
    addTearDown(() async {
      await data.close();
      client.close();
    });

    final upload = apiClient.uploadResource(
      courseId: 5,
      fileName: 'lesson.pdf',
      sizeBytes: 3,
      resourceType: 'pdf',
      data: data.stream,
    );

    await client.requestStarted.future.timeout(const Duration(seconds: 1));
    data.add([1, 2, 3]);
    await data.close();

    final resource = await upload;
    expect(client.bodyBytes, [1, 2, 3]);
    expect(resource.fileName, 'lesson.pdf');
  });
}

class _StreamingUploadClient extends http.BaseClient {
  final requestStarted = Completer<void>();
  List<int> bodyBytes = [];

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    requestStarted.complete();
    bodyBytes = (await request.finalize().toBytes()).toList();
    return http.StreamedResponse(
      Stream.value(
        utf8.encode(
          jsonEncode({
            'resource': {
              'id': 1,
              'courseId': 5,
              'fileName': 'lesson.pdf',
              'resourceType': 'pdf',
              'contentType': 'application/pdf',
              'sizeBytes': bodyBytes.length,
              'url': '/api/courses/5/resources/1/file',
            },
          }),
        ),
      ),
      201,
      request: request,
    );
  }
}
