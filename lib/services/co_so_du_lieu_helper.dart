import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import '../models/mo_hinh_tap_luyen.dart';

class CoSoDuLieuHelper {
  static final CoSoDuLieuHelper instance = CoSoDuLieuHelper._init();
  static Database? _database;
  bool _useLocalFallback = false;

  final List<MonAnCaloItem> _localFoods = [];
  int _localNextFoodId = 990001;

  CoSoDuLieuHelper._init() {
    _initLocalPresetFoods();
  }

  void _initLocalPresetFoods() {
    _localFoods.addAll([
      MonAnCaloItem(
        id: _localNextFoodId++,
        name: 'Phở Bò Gia Truyền',
        caloriesPerServing: 450,
        prepTimeMinutes: 15,
        servings: 1,
        cuisine: 'Việt Nam',
        image:
            'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=500',
      ),
      MonAnCaloItem(
        id: _localNextFoodId++,
        name: 'Cơm Tấm Sườn Bì Chả',
        caloriesPerServing: 620,
        prepTimeMinutes: 10,
        servings: 1,
        cuisine: 'Việt Nam',
        image:
            'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=500',
      ),
    ]);
  }

  Future<Database?> get database async {
    if (_useLocalFallback) return null;
    if (_database != null) return _database;
    try {
      _database = await _initDB('health_food_v2.db');
      return _database;
    } catch (e) {
      debugPrint('Lỗi khởi tạo SQLite: $e');
      _useLocalFallback = true;
      return null;
    }
  }

  Future<Database> _initDB(String fileName) async {
    final Directory docsDir = await getApplicationDocumentsDirectory();
    final String dbPath = join(docsDir.path, fileName);
    return await openDatabase(
      dbPath,
      version: 1,
      onCreate: _createDB,
    );
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE custom_foods (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        caloriesPerServing INTEGER NOT NULL,
        prepTimeMinutes INTEGER NOT NULL,
        servings INTEGER NOT NULL,
        cuisine TEXT NOT NULL,
        image TEXT NOT NULL
      )
    ''');

    // Thêm các món mẫu khởi đầu vào SQLite
    await db.insert('custom_foods', {
      'name': 'Phở Bò Gia Truyền',
      'caloriesPerServing': 450,
      'prepTimeMinutes': 15,
      'servings': 1,
      'cuisine': 'Việt Nam',
      'image':
          'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=500',
    });
    await db.insert('custom_foods', {
      'name': 'Cơm Tấm Sườn Bì Chả',
      'caloriesPerServing': 620,
      'prepTimeMinutes': 10,
      'servings': 1,
      'cuisine': 'Việt Nam',
      'image':
          'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=500',
    });
  }

  // --- QUẢN LÝ MÓN ĂN TỰ NHẬP BẰNG SQLITE ---
  Future<int> createCustomFood(MonAnCaloItem item) async {
    try {
      final db = await database;
      if (db != null) {
        return await db.insert('custom_foods', item.toMap());
      }
    } catch (e) {
      debugPrint('Lỗi SQLite createCustomFood: $e');
      _useLocalFallback = true;
    }

    final newId = _localNextFoodId++;
    final newItem = MonAnCaloItem(
      id: newId,
      name: item.name,
      caloriesPerServing: item.caloriesPerServing,
      prepTimeMinutes: item.prepTimeMinutes,
      servings: item.servings,
      cuisine: item.cuisine,
      image: item.image,
    );
    _localFoods.insert(0, newItem);
    return newId;
  }

  Future<List<MonAnCaloItem>> readAllCustomFoods() async {
    try {
      final db = await database;
      if (db != null) {
        final result = await db.query('custom_foods', orderBy: 'id DESC');
        if (result.isNotEmpty) {
          return result.map((row) => MonAnCaloItem.fromMap(row)).toList();
        }
      }
    } catch (e) {
      debugPrint('Lỗi SQLite readAllCustomFoods: $e');
      _useLocalFallback = true;
    }
    return List<MonAnCaloItem>.from(_localFoods);
  }

  Future<int> deleteCustomFood(int id) async {
    try {
      final db = await database;
      if (db != null) {
        return await db.delete('custom_foods', where: 'id = ?', whereArgs: [id]);
      }
    } catch (e) {
      debugPrint('Lỗi SQLite deleteCustomFood: $e');
      _useLocalFallback = true;
    }

    _localFoods.removeWhere((f) => f.id == id);
    return 1;
  }
}

// Tên tương thích cũ
typedef DatabaseHelper = CoSoDuLieuHelper;
