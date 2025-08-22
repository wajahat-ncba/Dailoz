import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'dart:io';
// Import for desktop/web support
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;

    // Initialize databaseFactory for desktop/web platforms
    if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }

    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path = join(await getDatabasesPath(), 'user_database.db');
    return await openDatabase(
      path,
      version: 2, // Updated version to handle schema changes
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fullName TEXT NOT NULL,
        username TEXT UNIQUE,
        email TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        hasUsername INTEGER DEFAULT 0
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      // Add hasUsername column for existing databases
      await db.execute('ALTER TABLE users ADD COLUMN hasUsername INTEGER DEFAULT 0');
    }
  }

  // Insert user data during signup (without username initially)
  Future<int> insertUser(Map<String, dynamic> user) async {
    final db = await database;
    try {
      return await db.insert('users', user);
    } catch (e) {
      // Handle duplicate email
      return -1;
    }
  }

  // Check if email already exists
  Future<bool> emailExists(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [email],
    );
    return result.isNotEmpty;
  }

  // Check if username already exists
  Future<bool> usernameExists(String username) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'username = ?',
      whereArgs: [username],
    );
    return result.isNotEmpty;
  }

  // Update user with username (called from separate username creation screen)
  Future<bool> updateUsername(String email, String username) async {
    final db = await database;
    try {
      // Check if username already exists
      if (await usernameExists(username)) {
        return false;
      }

      int result = await db.update(
        'users',
        {
          'username': username,
          'hasUsername': 1,
        },
        where: 'email = ?',
        whereArgs: [email],
      );
      return result > 0;
    } catch (e) {
      return false;
    }
  }

  // Update username for existing user (called from change password/username screen)
  Future<bool> updateUsernameByIdentifier(String currentUsernameOrEmail, String newUsername) async {
    final db = await database;
    try {
      // Check if new username already exists
      if (await usernameExists(newUsername)) {
        return false;
      }

      int result = await db.update(
        'users',
        {
          'username': newUsername,
          'hasUsername': 1,
        },
        where: 'username = ? OR email = ?',
        whereArgs: [currentUsernameOrEmail, currentUsernameOrEmail],
      );
      return result > 0;
    } catch (e) {
      return false;
    }
  }

  // Check if user has created username
  Future<bool> hasUsername(String email) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ? AND hasUsername = 1',
      whereArgs: [email],
    );
    return result.isNotEmpty;
  }

  // Validate login credentials (can login with either username or email)
  Future<Map<String, dynamic>?> validateLogin(String usernameOrEmail, String password) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: '(username = ? OR email = ?) AND password = ?',
      whereArgs: [usernameOrEmail, usernameOrEmail, password],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  // Update password
  Future<bool> updatePassword(String usernameOrEmail, String newPassword) async {
    try {
      final db = await database;

      int result = await db.update(
        'users',
        {'password': newPassword},
        where: 'username = ? OR email = ?',
        whereArgs: [usernameOrEmail, usernameOrEmail],
      );

      return result > 0;
    } catch (e) {
      print('Error updating password: $e');
      return false;
    }
  }

  // Get user by email or username
  Future<Map<String, dynamic>?> getUser(String emailOrUsername) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'email = ? OR username = ?',
      whereArgs: [emailOrUsername, emailOrUsername],
    );

    if (result.isNotEmpty) {
      return result.first;
    }
    return null;
  }

  // Get all users (for debugging)
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final db = await database;
    return await db.query('users');
  }
}