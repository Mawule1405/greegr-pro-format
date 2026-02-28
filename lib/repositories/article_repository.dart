import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/article.dart';

class ArticleRepository {
  final DBHelper _dbHelper = DBHelper();

  Future<List<Article>> getAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('articles', orderBy: 'designation');
    return maps.map((item) => Article.fromMap(item)).toList();
  }

  Future<Article?> getByName(String name, String excludeId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'articles',
      where: 'LOWER(designation) = ? AND id != ?',
      whereArgs: [name.toLowerCase(), excludeId],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Article.fromMap(maps.first);
  }

  Future<bool> isArticleUsed(String id) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> usage = await db.query(
      'achats',
      where: 'articleId = ?',
      whereArgs: [id],
      limit: 1,
    );
    return usage.isNotEmpty;
  }

  Future<void> insertOrUpdate(Article article) async {
    final db = await _dbHelper.database;
    await db.insert(
      'articles',
      article.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteById(String id) async {
    final db = await _dbHelper.database;
    return await db.delete('articles', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Article>> searchByDesignation(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'articles',
      where: 'designation LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'designation',
    );
    return maps.map((item) => Article.fromMap(item)).toList();
  }
}