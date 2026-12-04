import 'package:dio/dio.dart';
import 'package:challenge_w8/firebase_options.dart';
import 'package:challenge_w8/model/auth_models.dart';
import 'package:challenge_w8/model/todo_item.dart';
import 'package:challenge_w8/network/dio_client.dart';
import 'package:challenge_w8/network/firestore_todo_api.dart';
import 'package:challenge_w8/services/auth_services.dart';

class TodoFailure implements Exception {
  const TodoFailure(this.message);

  final String message;

  @override
  String toString() => message;
}

class TodoService {
  TodoService._() : _api = FirestoreTodoApi(DioClient.createDio());

  static final TodoService instance = TodoService._();

  final FirestoreTodoApi _api;
  String get _projectId => DefaultFirebaseOptions.currentPlatform.projectId;

  Future<List<TodoItem>> fetchTodos() async {
    final session = AuthService.instance.currentUser;
    if (session == null) {
      throw const TodoFailure(
        'Sesi login tidak ditemukan. Silakan login kembali.',
      );
    }

    final body = {
      'structuredQuery': {
        'from': [
          {'collectionId': 'todo'},
        ],
        'where': {
          'fieldFilter': {
            'field': {'fieldPath': 'userId'},
            'op': 'EQUAL',
            'value': {'stringValue': session.uid},
          },
        },
      },
    };

    try {
      final response = await _api.queryTodos(
        _projectId,
        _bearerToken(session),
        body,
      );
      if (response is! List<dynamic>) {
        throw const TodoFailure('Format data todo dari Firestore tidak valid.');
      }

      return response
          .whereType<Map<String, dynamic>>()
          .map((result) => result['document'])
          .whereType<Map<String, dynamic>>()
          .map(TodoItem.fromFirestoreDocument)
          .where((todo) => todo.documentId.isNotEmpty)
          .toList();
    } on DioException catch (error) {
      throw TodoFailure(_mapDioError(error));
    }
  }

  Future<void> deleteTodo(String documentId) async {
    final session = AuthService.instance.currentUser;
    if (session == null) {
      throw const TodoFailure(
        'Sesi login tidak ditemukan. Silakan login kembali.',
      );
    }

    try {
      await _api.deleteTodo(_projectId, documentId, _bearerToken(session));
    } on DioException catch (error) {
      throw TodoFailure(_mapDioError(error));
    }
  }

  String _bearerToken(AuthUserSession session) => 'Bearer ${session.idToken}';

  String _mapDioError(DioException error) {
    final statusCode = error.response?.statusCode;
    final response = error.response?.data;
    final errorDetails = response is Map<String, dynamic>
        ? response['error']
        : null;
    final message = errorDetails is Map<String, dynamic>
        ? errorDetails['message']?.toString()
        : null;

    if (statusCode == 401) {
      return 'Sesi login sudah kedaluwarsa. Silakan login kembali.';
    }
    if (statusCode == 403) {
      return 'Akses Firestore ditolak. Periksa Firestore Rules dan UID pada dokumen todo.';
    }
    if (error.type == DioExceptionType.connectionError) {
      return 'Tidak dapat terhubung ke Firestore. Periksa koneksi internet atau konfigurasi CORS.';
    }
    if (message != null) {
      return 'Firestore menolak permintaan ($statusCode): $message';
    }
    return 'Gagal mengakses Firestore: ${error.message ?? error.type.name}';
  }
}
