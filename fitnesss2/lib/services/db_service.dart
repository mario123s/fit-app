import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/activity.dart';

/// Servicio de base de datos local usando SQLite
class DBService {
  static final DBService instance = DBService._init();
  static Database? _database;

  DBService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('fitness_tracker.db');
    return _database!;
  }

  /// Inicializa la base de datos
  Future<void> init() async {
    await database;
  }

  // ==================== CRUD de Actividades ====================

  /// Crea una nueva actividad
  Future<Activity> createActivity(Activity activity) async {
    final db = await database;
    final id = await db.insert('activities', activity.toMap());
    return activity.copyWith(id: id);
  }

  /// Obtiene todas las actividades
  Future<List<Activity>> getAllActivities() async {
    final db = await database;
    final result = await db.query(
      'activities',
      orderBy: 'startTime DESC',
    );
    return result.map((map) => Activity.fromMap(map)).toList();
  }

  /// Obtiene actividades por fecha
  Future<List<Activity>> getActivitiesByDate(DateTime date) async {
    final db = await database;
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = startOfDay.add(const Duration(days: 1));

    final result = await db.query(
      'activities',
      where: 'startTime >= ? AND startTime < ?',
      whereArgs: [
        startOfDay.toIso8601String(),
        endOfDay.toIso8601String(),
      ],
      orderBy: 'startTime DESC',
    );
    return result.map((map) => Activity.fromMap(map)).toList();
  }

  /// Obtiene actividades por rango de fechas
  Future<List<Activity>> getActivitiesByDateRange(
      DateTime startDate,
      DateTime endDate,
      ) async {
    final db = await database;
    final result = await db.query(
      'activities',
      where: 'startTime >= ? AND startTime <= ?',
      whereArgs: [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ],
      orderBy: 'startTime DESC',
    );
    return result.map((map) => Activity.fromMap(map)).toList();
  }

  /// Obtiene actividades por tipo
  Future<List<Activity>> getActivitiesByType(String type) async {
    final db = await database;
    final result = await db.query(
      'activities',
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'startTime DESC',
    );
    return result.map((map) => Activity.fromMap(map)).toList();
  }

  /// Actualiza una actividad
  Future<int> updateActivity(Activity activity) async {
    final db = await database;
    return await db.update(
      'activities',
      activity.toMap(),
      where: 'id = ?',
      whereArgs: [activity.id],
    );
  }

  /// Elimina una actividad
  Future<int> deleteActivity(int id) async {
    final db = await database;
    return await db.delete(
      'activities',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // ==================== Estadísticas ====================

  /// Obtiene estadísticas del día actual
  Future<DailyStats> getTodayStats() async {
    final today = DateTime.now();
    return await getStatsByDate(today);
  }

  /// Obtiene estadísticas de una fecha específica
  Future<DailyStats> getStatsByDate(DateTime date) async {
    final activities = await getActivitiesByDate(date);

    int totalSteps = 0;
    int totalMinutes = 0;
    double totalCalories = 0;
    double totalDistance = 0;

    for (final activity in activities) {
      totalSteps += activity.steps ?? 0;
      totalMinutes += activity.durationMinutes;
      totalCalories += activity.caloriesBurned;
      totalDistance += activity.distance ?? 0;
    }

    return DailyStats(
      date: date,
      totalSteps: totalSteps,
      totalActiveMinutes: totalMinutes,
      totalCalories: totalCalories,
      totalDistance: totalDistance,
      activitiesCount: activities.length,
    );
  }

  /// Obtiene estadísticas semanales
  Future<List<DailyStats>> getWeeklyStats() async {
    final today = DateTime.now();
    final startOfWeek = today.subtract(Duration(days: today.weekday - 1));
    final stats = <DailyStats>[];

    for (int i = 0; i < 7; i++) {
      final date = startOfWeek.add(Duration(days: i));
      final dayStats = await getStatsByDate(date);
      stats.add(dayStats);
    }

    return stats;
  }

  /// Obtiene estadísticas mensuales
  Future<List<DailyStats>> getMonthlyStats() async {
    final today = DateTime.now();
    final firstDayOfMonth = DateTime(today.year, today.month, 1);
    final lastDayOfMonth = DateTime(today.year, today.month + 1, 0);
    final stats = <DailyStats>[];

    for (int i = 0; i < lastDayOfMonth.day; i++) {
      final date = firstDayOfMonth.add(Duration(days: i));
      final dayStats = await getStatsByDate(date);
      stats.add(dayStats);
    }

    return stats;
  }

  /// Obtiene el promedio semanal de calorías
  Future<double> getWeeklyAverageCalories() async {
    final weekStats = await getWeeklyStats();
    final totalCalories = weekStats.fold<double>(
      0,
          (sum, stat) => sum + stat.totalCalories,
    );
    return totalCalories / 7;
  }

  /// Obtiene el promedio semanal de pasos
  Future<double> getWeeklyAverageSteps() async {
    final weekStats = await getWeeklyStats();
    final totalSteps = weekStats.fold<int>(
      0,
          (sum, stat) => sum + stat.totalSteps,
    );
    return totalSteps / 7;
  }

  /// Obtiene el promedio semanal de minutos activos
  Future<double> getWeeklyAverageMinutes() async {
    final weekStats = await getWeeklyStats();
    final totalMinutes = weekStats.fold<int>(
      0,
          (sum, stat) => sum + stat.totalActiveMinutes,
    );
    return totalMinutes / 7;
  }

  // ==================== CRUD de Perfil de Usuario ====================

  /// Obtiene el perfil del usuario
  Future<UserProfile> getUserProfile() async {
    final db = await database;
    final result = await db.query(
      'user_profile',
      where: 'id = ?',
      whereArgs: [1],
    );

    if (result.isNotEmpty) {
      return UserProfile.fromMap(result.first);
    }

    // Retornar perfil por defecto si no existe
    return UserProfile(
      id: 1,
      name: 'Usuario',
      age: 25,
      weight: 70.0,
      height: 170.0,
    );
  }

  /// Actualiza el perfil del usuario
  Future<int> updateUserProfile(UserProfile profile) async {
    final db = await database;
    return await db.update(
      'user_profile',
      profile.toMap(),
      where: 'id = ?',
      whereArgs: [1],
    );
  }



  /// Cierra la conexión a la base de datos
  Future<void> close() async {
    final db = await database;
    await db.close();
  }

  /// Elimina toda la base de datos (útil para testing)
  Future<void> deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'fitness_tracker.db');
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
} Inicializa la base de datos
Future<Database> _initDB(String filePath) async {
  final dbPath = await getDatabasesPath();
  final path = join(dbPath, filePath);

  return await openDatabase(
    path,
    version: 1,
    onCreate: _createDB,
  );
}

/// Crea las tablas de la base de datos
Future<void> _createDB(Database db, int version) async {
  // Tabla de actividades
  await db.execute('''
      CREATE TABLE activities (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        startTime TEXT NOT NULL,
        endTime TEXT NOT NULL,
        durationMinutes INTEGER NOT NULL,
        intensity TEXT NOT NULL,
        distance REAL,
        steps INTEGER,
        caloriesBurned REAL NOT NULL,
        notes TEXT
      )
    ''');

  // Tabla de perfil de usuario
  await db.execute('''
      CREATE TABLE user_profile (
        id INTEGER PRIMARY KEY,
        name TEXT NOT NULL,
        age INTEGER NOT NULL,
        weight REAL NOT NULL,
        height REAL NOT NULL,
        dailyStepsGoal INTEGER DEFAULT 10000,
        dailyCaloriesGoal INTEGER DEFAULT 500,
        dailyActiveMinutesGoal INTEGER DEFAULT 60
      )
    ''');

  // Insertar perfil por defecto
  await db.insert('user_profile', {
    'id': 1,
    'name': 'Usuario',
    'age': 25,
    'weight': 70.0,
    'height': 170.0,
    'dailyStepsGoal': 10000,
    'dailyCaloriesGoal': 500,
    'dailyActiveMinutesGoal': 60,
  });
}

///