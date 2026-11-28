class Todo {
  final int id;
  String todo;
  bool completed;
  final int userId;

  Todo({
    required this.id,
    required this.todo,
    required this.completed,
    required this.userId,
  });

  factory Todo.fromJson(Map<String, dynamic> j) => Todo(
        id: j['id'],
        todo: j['todo'],
        completed: j['completed'],
        userId: j['userId'],
      );
}