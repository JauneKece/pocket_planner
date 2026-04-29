import '../../domain/entities/category.dart';
import '../../../../core/database/database_helper.dart';

class CategoryDao {
  final DatabaseHelper databaseHelper;

  CategoryDao(this.databaseHelper);

  Future<List<Category>> getAllCategories() async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      orderBy: 'name ASC',
    );
    return List.generate(maps.length, (i) => _mapToCategory(maps[i]));
  }

  Future<Category?> getCategoryById(String id) async {
    final db = await databaseHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'categories',
      where: 'id = ?',
      whereArgs: [id],
    );
    if (maps.isEmpty) return null;
    return _mapToCategory(maps.first);
  }

  Future<void> insertCategory(Category category) async {
    final db = await databaseHelper.database;
    await db.insert('categories', _categoryToMap(category));
  }

  Future<void> updateCategory(Category category) async {
    final db = await databaseHelper.database;
    await db.update(
      'categories',
      _categoryToMap(category),
      where: 'id = ?',
      whereArgs: [category.id],
    );
  }

  Future<void> deleteCategory(String id) async {
    final db = await databaseHelper.database;
    await db.delete('categories', where: 'id = ?', whereArgs: [id]);
  }

  Future<int> getCategoryCount() async {
    final db = await databaseHelper.database;
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM categories',
    );
    return result.first['count'] as int? ?? 0;
  }

  Category _mapToCategory(Map<String, dynamic> map) {
    return Category(
      id: map['id'],
      name: map['name'],
      color: map['color'],
      icon: map['icon'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
    );
  }

  Map<String, dynamic> _categoryToMap(Category category) {
    return {
      'id': category.id,
      'name': category.name,
      'color': category.color,
      'icon': category.icon,
      'created_at': category.createdAt.millisecondsSinceEpoch,
    };
  }
}
