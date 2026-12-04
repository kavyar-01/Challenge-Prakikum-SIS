import 'package:flutter/material.dart';
import 'package:challenge_w8/model/todo_item.dart';
import 'package:challenge_w8/services/todo_service.dart';

class ItemCard extends StatelessWidget {
  const ItemCard({required this.todo, required this.onDeleted, super.key});

  final TodoItem todo;
  final VoidCallback onDeleted;

  Future<void> _confirmDelete(BuildContext context) async {
    final shouldDelete = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Warning'),
        content: const Text('Remove this data?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('REMOVE'),
          ),
        ],
      ),
    );

    if (shouldDelete != true) return;

    try {
      await TodoService.instance.deleteTodo(todo.documentId);
      onDeleted();
    } on TodoFailure catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(error.message)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0xFF6F35A5)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: screenWidth * 0.5,
                  child: Text(
                    todo.descTask,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    overflow: TextOverflow.ellipsis,
                    maxLines: 2,
                  ),
                ),
                Text(
                  'Date Create: ${todo.dateCreate}',
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  'Due Date: ${todo.dueDate}',
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  'Priority: ${todo.priority}',
                  style: const TextStyle(fontSize: 14),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              SizedBox(
                height: 40,
                width: screenWidth * 0.2,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6F35A5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () {
                    Navigator.pushNamed(
                      context,
                      'update_mhs',
                      arguments: {
                        'desc_task': todo.descTask,
                        'date_create': todo.dateCreate,
                        'due_date': todo.dueDate,
                        'priority': todo.priority,
                        'documentId': todo.documentId,
                      },
                    );
                  },
                  child: const Icon(Icons.edit, color: Colors.white),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 40,
                width: screenWidth * 0.2,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF6F35A5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  onPressed: () => _confirmDelete(context),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
