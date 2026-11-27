class Task {
  final String todo;
  final DateTime timestamp;
  bool done;

  Task({
    required this.todo,
    required this.timestamp,
    required this.done,
  });

  Map<String, dynamic> toMap() {
    return {
      'todo': todo,
      'timestamp': timestamp.toIso8601String(),
      'done': done,
    };
  }

  factory Task.fromMap(Map<dynamic, dynamic> map) {
    return Task(
      todo: map['todo'] as String? ?? '',
      timestamp: DateTime.tryParse(map['timestamp']?.toString() ?? '') ??
          DateTime.now(),
      done: map['done'] as bool? ?? false,
    );
  }
}