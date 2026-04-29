import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  static Database? _database;

  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  Future<Database> get database async {
    _database ??= await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final documentsDirectory = await getApplicationDocumentsDirectory();
    final path = join(documentsDirectory.path, 'pocket_planner.db');

    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE categories (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        color INTEGER NOT NULL,
        icon TEXT,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE tasks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        description TEXT,
        priority INTEGER NOT NULL DEFAULT 1,
        urgency INTEGER NOT NULL DEFAULT 0,
        importance INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL DEFAULT 'todo',
        due_date INTEGER,
        category_id TEXT,
        parent_id TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories(id),
        FOREIGN KEY (parent_id) REFERENCES tasks(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE time_blocks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        start_time INTEGER NOT NULL,
        end_time INTEGER NOT NULL,
        color INTEGER,
        task_id TEXT,
        note TEXT,
        FOREIGN KEY (task_id) REFERENCES tasks(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE pomodoro_sessions (
        id TEXT PRIMARY KEY,
        task_id TEXT,
        start_time INTEGER NOT NULL,
        end_time INTEGER,
        duration INTEGER NOT NULL DEFAULT 1500,
        completed INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (task_id) REFERENCES tasks(id)
      )
    ''');

    await db.execute('''
      CREATE TABLE habits (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        description TEXT,
        frequency TEXT NOT NULL DEFAULT 'daily',
        target INTEGER NOT NULL DEFAULT 1,
        color INTEGER NOT NULL,
        icon TEXT,
        active INTEGER NOT NULL DEFAULT 1,
        created_at INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE habit_logs (
        id TEXT PRIMARY KEY,
        habit_id TEXT NOT NULL,
        log_date TEXT NOT NULL,
        completed INTEGER NOT NULL DEFAULT 0,
        note TEXT,
        FOREIGN KEY (habit_id) REFERENCES habits(id),
        UNIQUE (habit_id, log_date)
      )
    ''');

    // Create indices for performance
    await db.execute('CREATE INDEX idx_tasks_status ON tasks(status)');
    await db.execute('CREATE INDEX idx_tasks_due_date ON tasks(due_date)');
    await db.execute('CREATE INDEX idx_tasks_category ON tasks(category_id)');
    await db.execute(
      'CREATE INDEX idx_time_blocks_date ON time_blocks(start_time)',
    );
    await db.execute(
      'CREATE INDEX idx_habit_logs_date ON habit_logs(log_date)',
    );
    await db.execute(
      'CREATE INDEX idx_pomodoro_task ON pomodoro_sessions(task_id)',
    );

    // Recurrence rules table for repeating tasks (Phase 3.1)
    await db.execute('''
      CREATE TABLE recurrence_rules (
        id TEXT PRIMARY KEY,
        task_id TEXT NOT NULL,
        frequency TEXT NOT NULL,
        interval INTEGER NOT NULL DEFAULT 1,
        end_date INTEGER,
        max_occurrences INTEGER,
        days_of_week TEXT,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL,
        FOREIGN KEY (task_id) REFERENCES tasks(id)
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_recurrence_task ON recurrence_rules(task_id)',
    );
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // Handle database migrations here
    if (oldVersion < 2) {
      // Add recurrence_rules table for Phase 3.1
      await db.execute('''
        CREATE TABLE recurrence_rules (
          id TEXT PRIMARY KEY,
          task_id TEXT NOT NULL,
          frequency TEXT NOT NULL,
          interval INTEGER NOT NULL DEFAULT 1,
          end_date INTEGER,
          max_occurrences INTEGER,
          days_of_week TEXT,
          created_at INTEGER NOT NULL,
          updated_at INTEGER NOT NULL,
          FOREIGN KEY (task_id) REFERENCES tasks(id)
        )
      ''');

      await db.execute(
        'CREATE INDEX idx_recurrence_task ON recurrence_rules(task_id)',
      );
    }
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
