enum TaskPriority { low, medium, high }

enum TaskFilter { all, open, completed, upcoming }

class TaskFolder {
  const TaskFolder({
    required this.id,
    required this.name,
    required this.createdAt,
  });

  final int id;
  final String name;
  final DateTime createdAt;

  factory TaskFolder.fromMap(Map<String, Object?> row) => TaskFolder(
    id: row['id']! as int,
    name: row['name']! as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
  );
}

class TaskList {
  const TaskList({
    required this.id,
    required this.title,
    required this.createdAt,
    this.folderId,
  });

  final int id;
  final String title;
  final DateTime createdAt;
  final int? folderId;

  factory TaskList.fromMap(Map<String, Object?> row) => TaskList(
    id: row['id']! as int,
    title: row['title']! as String,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
    folderId: row['folder_id'] as int?,
  );
}

class TaskItem {
  const TaskItem({
    required this.id,
    required this.title,
    required this.listId,
    this.priority,
    required this.isCompleted,
    required this.createdAt,
    this.dueDate,
  });

  final int id;
  final String title;
  final int? listId;
  final DateTime? dueDate;
  final TaskPriority? priority;
  final bool isCompleted;
  final DateTime createdAt;

  factory TaskItem.fromMap(Map<String, Object?> row) => TaskItem(
    id: row['id']! as int,
    title: row['title']! as String,
    listId: row['list_id'] as int?,
    dueDate: row['due_at'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(row['due_at']! as int),
    priority: row['priority'] == null
        ? null
        : TaskPriority.values[row['priority']! as int],
    isCompleted: (row['is_completed']! as int) == 1,
    createdAt: DateTime.fromMillisecondsSinceEpoch(row['created_at']! as int),
  );
}

/// Lightweight fields returned by the joined task-list query on task screens.
class TaskSummary {
  const TaskSummary({
    required this.id,
    required this.title,
    required this.listId,
    required this.listTitle,
    this.priority,
    required this.isCompleted,
    this.dueDate,
  });

  final int id;
  final String title;
  final int? listId;
  final String? listTitle;
  final DateTime? dueDate;
  final TaskPriority? priority;
  final bool isCompleted;

  factory TaskSummary.fromMap(Map<String, Object?> row) => TaskSummary(
    id: row['id']! as int,
    title: row['title']! as String,
    listId: row['list_id'] as int?,
    listTitle: row['list_title'] as String?,
    dueDate: row['due_at'] == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(row['due_at']! as int),
    priority: row['priority'] == null
        ? null
        : TaskPriority.values[row['priority']! as int],
    isCompleted: (row['is_completed']! as int) == 1,
  );
}
