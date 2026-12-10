import 'app_database.dart';
import 'models.dart';

/// Local data API used by Flutter screens. All records live on this device.
class TaskRepository {
  TaskRepository({AppDatabase? database})
    : _database = database ?? AppDatabase.instance;

  final AppDatabase _database;

  Future<int> createFolder(String name) async {
    final db = await _database.database;
    return db.insert('folders', {
      'name': _requiredText(name, 'Folder name'),
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<TaskFolder>> getFolders() async {
    final db = await _database.database;
    final rows = await db.query('folders', orderBy: 'created_at, id');
    return rows.map(TaskFolder.fromMap).toList();
  }

  Future<void> renameFolder(int id, String name) async {
    final db = await _database.database;
    await db.update(
      'folders',
      {'name': _requiredText(name, 'Folder name')},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Deleting a folder leaves its lists intact and uncategorized.
  Future<void> deleteFolder(int id) async {
    final db = await _database.database;
    await db.delete('folders', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> createList({required String title, int? folderId}) async {
    final db = await _database.database;
    return db.insert('task_lists', {
      'title': _requiredText(title, 'List title'),
      'folder_id': folderId,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<TaskList>> getLists({int? folderId}) async {
    final db = await _database.database;
    final rows = await db.query(
      'task_lists',
      where: folderId == null ? null : 'folder_id = ?',
      whereArgs: folderId == null ? null : [folderId],
      orderBy: 'created_at, id',
    );
    return rows.map(TaskList.fromMap).toList();
  }

  Future<void> updateList(TaskList list) async {
    final db = await _database.database;
    await db.update(
      'task_lists',
      {
        'title': _requiredText(list.title, 'List title'),
        'folder_id': list.folderId,
      },
      where: 'id = ?',
      whereArgs: [list.id],
    );
  }

  Future<void> deleteList(int id) async {
    final db = await _database.database;
    await db.delete('task_lists', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> createTask({
    required String title,
    int? listId,
    DateTime? dueDate,
    TaskPriority? priority,
  }) async {
    final db = await _database.database;
    return db.insert('tasks', {
      'title': _requiredText(title, 'Task title'),
      'list_id': listId,
      'due_at': dueDate?.millisecondsSinceEpoch,
      'priority': priority?.index,
      'is_completed': 0,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<List<TaskSummary>> getTaskSummaries({
    TaskFilter filter = TaskFilter.all,
    int? listId,
    DateTime? dueOn,
  }) async {
    final db = await _database.database;
    final clauses = <String>[];
    final args = <Object>[];

    switch (filter) {
      case TaskFilter.all:
        break;
      case TaskFilter.open:
        clauses.add('tasks.is_completed = ?');
        args.add(0);
        break;
      case TaskFilter.completed:
        clauses.add('tasks.is_completed = ?');
        args.add(1);
        break;
      case TaskFilter.upcoming:
        clauses.add('tasks.due_at > ?');
        args.add(DateTime.now().millisecondsSinceEpoch);
        break;
    }

    if (listId != null) {
      clauses.add('tasks.list_id = ?');
      args.add(listId);
    }
    if (dueOn != null) {
      final start = DateTime(dueOn.year, dueOn.month, dueOn.day);
      final end = start.add(const Duration(days: 1));
      clauses.add('tasks.due_at >= ? AND tasks.due_at < ?');
      args
        ..add(start.millisecondsSinceEpoch)
        ..add(end.millisecondsSinceEpoch);
    }

    final where = clauses.isEmpty ? '' : 'WHERE ${clauses.join(' AND ')}';
    final rows = await db.rawQuery('''
      SELECT
        tasks.id,
        tasks.title,
        tasks.list_id,
        task_lists.title AS list_title,
        tasks.due_at,
        tasks.priority,
        tasks.is_completed
      FROM tasks
      LEFT JOIN task_lists ON task_lists.id = tasks.list_id
      $where
      ORDER BY tasks.due_at IS NULL, tasks.due_at, tasks.id
    ''', args);

    return rows.map(TaskSummary.fromMap).toList();
  }

  Future<List<TaskItem>> getTasks({
    int? listId,
    DateTime? dueOn,
    bool? isCompleted,
    TaskPriority? priority,
  }) async {
    final db = await _database.database;
    final clauses = <String>[];
    final args = <Object>[];
    if (listId != null) {
      clauses.add('list_id = ?');
      args.add(listId);
    }
    if (dueOn != null) {
      final start = DateTime(dueOn.year, dueOn.month, dueOn.day);
      final end = start.add(const Duration(days: 1));
      clauses.add('due_at >= ? AND due_at < ?');
      args
        ..add(start.millisecondsSinceEpoch)
        ..add(end.millisecondsSinceEpoch);
    }
    if (isCompleted != null) {
      clauses.add('is_completed = ?');
      args.add(isCompleted ? 1 : 0);
    }
    if (priority != null) {
      clauses.add('priority = ?');
      args.add(priority.index);
    }
    final rows = await db.query(
      'tasks',
      where: clauses.isEmpty ? null : clauses.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'due_at IS NULL, due_at, created_at, id',
    );
    return rows.map(TaskItem.fromMap).toList();
  }

  Future<void> updateTask(TaskItem task) async {
    final db = await _database.database;
    await db.update(
      'tasks',
      {
        'title': _requiredText(task.title, 'Task title'),
        'list_id': task.listId,
        'due_at': task.dueDate?.millisecondsSinceEpoch,
        'priority': task.priority?.index,
        'is_completed': task.isCompleted ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [task.id],
    );
  }

  Future<void> updateTaskTitle(int id, String title) async {
    final db = await _database.database;
    await db.update(
      'tasks',
      {'title': _requiredText(title, 'Task title')},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> setTaskCompleted(int id, bool isCompleted) async {
    final db = await _database.database;
    await db.update(
      'tasks',
      {'is_completed': isCompleted ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> setTaskDueDate(int id, DateTime? dueDate) async {
    final db = await _database.database;
    await db.update(
      'tasks',
      {'due_at': dueDate?.millisecondsSinceEpoch},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> setTaskPriority(int id, TaskPriority? priority) async {
    final db = await _database.database;
    await db.update(
      'tasks',
      {'priority': priority?.index},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> moveTaskToList(int id, int? listId) async {
    final db = await _database.database;
    await db.update(
      'tasks',
      {'list_id': listId},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteTask(int id) async {
    final db = await _database.database;
    await db.delete('tasks', where: 'id = ?', whereArgs: [id]);
  }

  String _requiredText(String value, String label) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(value, label, 'must not be empty');
    }
    return trimmed;
  }
}
