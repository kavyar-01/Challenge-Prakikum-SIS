import 'package:flutter/material.dart';
import 'package:challenge_w8/model/todo_item.dart';
import 'package:challenge_w8/page/item_card.dart';
import 'package:challenge_w8/services/todo_service.dart';

class DataMhs extends StatefulWidget {
  const DataMhs({super.key});

  @override
  State<DataMhs> createState() => _DataMhsState();
}

class _DataMhsState extends State<DataMhs> {
  late Future<List<TodoItem>> _todosFuture;

  @override
  void initState() {
    super.initState();
    _reloadTodos();
  }

  void _reloadTodos() {
    _todosFuture = TodoService.instance.fetchTodos();
  }

  void _refreshTodos() {
    if (!mounted) return;
    setState(_reloadTodos);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            tooltip: 'Muat ulang',
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshTodos,
          ),
        ],
        title: const Text('To-Do-List', style: TextStyle(color: Colors.white)),
        backgroundColor: const Color(0xFF6F35A5),
      ),
      body: FutureBuilder<List<TodoItem>>(
        future: _todosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  'Gagal memuat daftar todo:\n${snapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          final todos = snapshot.data ?? const <TodoItem>[];
          if (todos.isEmpty) {
            return const Center(child: Text('Belum ada todo untuk akun ini.'));
          }

          return ListView.builder(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            itemCount: todos.length,
            itemBuilder: (context, index) =>
                ItemCard(todo: todos[index], onDeleted: _refreshTodos),
          );
        },
      ),
    );
  }
}
