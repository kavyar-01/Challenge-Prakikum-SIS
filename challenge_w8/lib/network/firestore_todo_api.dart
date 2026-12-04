import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

part 'firestore_todo_api.g.dart';

@RestApi(baseUrl: 'https://firestore.googleapis.com/v1')
abstract class FirestoreTodoApi {
  factory FirestoreTodoApi(Dio dio, {String? baseUrl}) = _FirestoreTodoApi;

  @POST('/projects/{projectId}/databases/(default)/documents:runQuery')
  Future<dynamic> queryTodos(
    @Path('projectId') String projectId,
    @Header('Authorization') String bearerToken,
    @Body() Map<String, dynamic> body,
  );

  @DELETE(
    '/projects/{projectId}/databases/(default)/documents/todo/{documentId}',
  )
  Future<dynamic> deleteTodo(
    @Path('projectId') String projectId,
    @Path('documentId') String documentId,
    @Header('Authorization') String bearerToken,
  );
}
