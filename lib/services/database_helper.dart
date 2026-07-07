import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart';
import '../models/user_profile.dart';
import '../models/medicine_reminder.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dir = await getApplicationDocumentsDirectory();
    final path = join(dir.path, 'health_saathi.db');
    return await openDatabase(
      path,
      version: 2,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE user_profiles (
        userId TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        age INTEGER NOT NULL,
        gender TEXT NOT NULL,
        weight REAL,
        allergies TEXT,
        profileImagePath TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE medicine_reminders (
        id TEXT PRIMARY KEY,
        userId TEXT NOT NULL,
        medicineId TEXT NOT NULL,
        medicineName TEXT NOT NULL,
        dosage TEXT NOT NULL,
        hour INTEGER NOT NULL,
        minute INTEGER NOT NULL,
        daysOfWeek TEXT NOT NULL,
        active INTEGER NOT NULL,
        note TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE medicine_reminders (
          id TEXT PRIMARY KEY,
          userId TEXT NOT NULL,
          medicineId TEXT NOT NULL,
          medicineName TEXT NOT NULL,
          dosage TEXT NOT NULL,
          hour INTEGER NOT NULL,
          minute INTEGER NOT NULL,
          daysOfWeek TEXT NOT NULL,
          active INTEGER NOT NULL,
          note TEXT
        )
      ''');
    }
  }

  // ===== User Profile CRUD =====
  Future<UserProfile?> getProfile(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'user_profiles',
      where: 'userId = ?',
      whereArgs: [userId],
    );
    if (maps.isEmpty) return null;
    return _profileFromMap(maps.first);
  }

  Future<void> insertProfile(UserProfile profile) async {
    final db = await database;
    await db.insert('user_profiles', _profileToMap(profile),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateProfile(UserProfile profile) async {
    final db = await database;
    await db.update('user_profiles', _profileToMap(profile),
        where: 'userId = ?', whereArgs: [profile.userId]);
  }

  Future<void> deleteProfile(String userId) async {
    final db = await database;
    await db.delete('user_profiles', where: 'userId = ?', whereArgs: [userId]);
  }

  // ===== Medicine Reminder CRUD =====
  Future<List<MedicineReminder>> getRemindersForUser(String userId) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'medicine_reminders',
      where: 'userId = ?',
      whereArgs: [userId],
      orderBy: 'hour ASC, minute ASC',
    );
    return maps.map(_reminderFromMap).toList();
  }

  Future<void> insertReminder(MedicineReminder reminder) async {
    final db = await database;
    await db.insert('medicine_reminders', _reminderToMap(reminder),
        conflictAlgorithm: ConflictAlgorithm.replace);
  }

  Future<void> updateReminder(MedicineReminder reminder) async {
    final db = await database;
    await db.update('medicine_reminders', _reminderToMap(reminder),
        where: 'id = ?', whereArgs: [reminder.id]);
  }

  Future<void> deleteReminder(String id) async {
    final db = await database;
    await db.delete('medicine_reminders', where: 'id = ?', whereArgs: [id]);
  }

  // ===== Helpers =====
  Map<String, dynamic> _profileToMap(UserProfile profile) {
    return {
      'userId': profile.userId,
      'name': profile.name,
      'age': profile.age,
      'gender': profile.gender.name,
      'weight': profile.weight,
      'allergies': profile.allergies.join(','),
      'profileImagePath': profile.profileImagePath,
    };
  }

  UserProfile _profileFromMap(Map<String, dynamic> map) {
    return UserProfile(
      userId: map['userId'] as String,
      name: map['name'] as String,
      age: map['age'] as int,
      gender: Gender.values.firstWhere((e) => e.name == map['gender']),
      weight: map['weight'] as double?,
      allergies: (map['allergies'] as String?)?.split(',').where((s) => s.isNotEmpty).toList() ?? [],
      profileImagePath: map['profileImagePath'] as String?,
    );
  }

  Map<String, dynamic> _reminderToMap(MedicineReminder reminder) {
    return {
      'id': reminder.id,
      'userId': reminder.userId,
      'medicineId': reminder.medicineId,
      'medicineName': reminder.medicineName,
      'dosage': reminder.dosage,
      'hour': reminder.hour,
      'minute': reminder.minute,
      'daysOfWeek': reminder.daysOfWeek.join(','),
      'active': reminder.active ? 1 : 0,
      'note': reminder.note,
    };
  }

  MedicineReminder _reminderFromMap(Map<String, dynamic> map) {
    return MedicineReminder(
      id: map['id'] as String,
      userId: map['userId'] as String,
      medicineId: map['medicineId'] as String,
      medicineName: map['medicineName'] as String,
      dosage: map['dosage'] as String,
      hour: map['hour'] as int,
      minute: map['minute'] as int,
      daysOfWeek: (map['daysOfWeek'] as String).split(',').map(int.parse).toList(),
      active: map['active'] == 1,
      note: map['note'] as String?,
    );
  }
}