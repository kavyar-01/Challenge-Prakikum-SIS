class TodoItem {
  const TodoItem({
    required this.documentId,
    required this.descTask,
    required this.dateCreate,
    required this.dueDate,
    required this.priority,
  });

  final String documentId;
  final String descTask;
  final String dateCreate;
  final String dueDate;
  final String priority;

  factory TodoItem.fromFirestoreDocument(Map<String, dynamic> document) {
    final name = document['name'] as String?;
    final fields = document['fields'] as Map<String, dynamic>? ?? {};

    String readString(String key) {
      final value = fields[key];
      if (value is! Map<String, dynamic>) return 'N/A';

      final fieldValue =
          value['stringValue'] ??
          value['integerValue'] ??
          value['doubleValue'] ??
          value['booleanValue'];
      return fieldValue?.toString() ?? 'N/A';
    }

    return TodoItem(
      documentId: name?.split('/').last ?? '',
      descTask: readString('desc_task'),
      dateCreate: readString('date_create'),
      dueDate: readString('due_date'),
      priority: readString('priority'),
    );
  }
}
