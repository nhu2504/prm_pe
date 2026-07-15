import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:flutter/foundation.dart';
import '../models/user.dart';

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await initDatabase();
    return _database!;
  }

  Future<Database> initDatabase() async {
    String path = '';
    
    if (kIsWeb) {
      // Trên Web, sqflite sẽ dùng database in-memory nếu không cấu hình worker
      path = 'user_manager.db';
    } else {
      // Trên Windows: Lưu vào thư mục của hệ thống để không bị mất dữ liệu
      String databasesPath = await getDatabasesPath();
      path = join(databasesPath, 'user_manager_permanent.db');
      
      // Đảm bảo thư mục tồn tại
      await Directory(databasesPath).create(recursive: true);
    }

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fullName TEXT NOT NULL,
        email TEXT NOT NULL,
        avatar TEXT NOT NULL
      )
    ''');
    
    // Thêm dữ liệu mẫu vào DB ngay khi tạo để kiểm tra
    await db.insert('users', {
      'fullName': 'User Gốc (Trong DB)',
      'email': 'database@example.com',
      'avatar': 'assets/default_avatar.jpg'
    });
  }

  Future<List<UserModel>> getUsers() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('users', orderBy: 'id');
    return maps.map((item) => UserModel.fromMap(item)).toList();
  }

  Future<int> insertUser(UserModel user) async {
    final db = await database;
    return await db.insert('users', {
      'fullName': user.fullName,
      'email': user.email,
      'avatar': user.avatar,
    });
  }

  Future<int> updateUser(UserModel user) async {
    final db = await database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<int> deleteUser(int id) async {
    final db = await database;
    return await db.delete(
      'users',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
