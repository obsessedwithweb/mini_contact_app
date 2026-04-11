import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:path_provider/path_provider.dart';

import '../models/user.dart';

/// Singleton helper for SQLite operations on the `users` table.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    String path;

    if (!kIsWeb && (Platform.isWindows || Platform.isLinux || Platform.isMacOS)) {
      // Initialize FFI for desktop
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;

      final docsDir = await getApplicationDocumentsDirectory();
      final dbFolder = Directory(join(docsDir.path, 'mini_contact_app', 'databases'));

      // Create folder if it doesn't exist
      if (!await dbFolder.exists()) {
        await dbFolder.create(recursive: true);
      }

      path = join(dbFolder.path, 'contacts.db');
    } else {
      // Standard sqflite for mobile
      final dbPath = await getDatabasesPath();
      path = join(dbPath, 'contacts.db');
    }

    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id    INTEGER PRIMARY KEY AUTOINCREMENT,
        name  TEXT NOT NULL,
        title TEXT NOT NULL,
        dob   TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL,
        image TEXT NOT NULL
      )
    ''');
  }

  // ─── CRUD Operations ────────────────────────────────────

  /// Insert a new user. Returns the auto-generated row id.
  Future<int> insertUser(User user) async {
    final db = await database;
    return db.insert('users', user.toMap());
  }

  /// Retrieve all users, ordered by id descending (newest first).
  Future<List<User>> getUsers() async {
    final db = await database;
    final rows = await db.query('users', orderBy: 'id DESC');
    return rows.map(User.fromMap).toList();
  }

  /// Search users by name or email (case-insensitive).
  Future<List<User>> searchUsers(String query) async {
    final db = await database;
    final rows = await db.query(
      'users',
      where: 'name LIKE ? OR email LIKE ?',
      whereArgs: ['%$query%', '%$query%'],
      orderBy: 'id DESC',
    );
    return rows.map(User.fromMap).toList();
  }

  /// Delete a user by [id]. Returns the number of rows deleted.
  Future<int> deleteUser(int id) async {
    final db = await database;
    return db.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  /// Bulk delete multiple users by [ids].
  Future<int> deleteUsers(List<int> ids) async {
    if (ids.isEmpty) return 0;
    final db = await database;
    final placeholders = List.filled(ids.length, '?').join(',');
    return db.delete('users', where: 'id IN ($placeholders)', whereArgs: ids);
  }

  /// Update an existing user. Returns the number of rows affected.
  Future<int> updateUser(User user) async {
    final db = await database;
    return db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }
}
