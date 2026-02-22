import 'package:taurus_pro_format/database/db_helper.dart';

import '../models/article.dart';

import 'package:sqflite/sqflite.dart';

class ArticleService {
  final DBHelper _dbHelper = DBHelper();

  // --- RÉCUPÉRATION ---

  Future<List<Article>> fetchAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps =
        await db.query('articles', orderBy: 'designation');
    return maps.map((item) => Article.fromMap(item)).toList();
  }

  // --- ACTIONS ---

  // Sauvegarde avec vérification de doublon de nom
  Future<void> save(Article article) async {
    final db = await _dbHelper.database;

    // 1. Vérifier si un article avec le même nom existe déjà (insensible à la casse)
    final List<Map<String, dynamic>> existing = await db.query(
      'articles',
      where: 'LOWER(designation) = ? AND id != ?',
      whereArgs: [article.designation.toLowerCase(), article.id],
    );

    if (existing.isNotEmpty) {
      throw Exception(
          "Un article portant le nom '${article.designation}' existe déjà.");
    }

    // 2. Insertion ou mise à jour
    await db.insert(
      'articles',
      article.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Suppression avec vérification d'utilisation
  Future<bool> delete(String id) async {
    final db = await _dbHelper.database;

    // 1. Vérifier si l'article est utilisé dans la table 'achats'
    final List<Map<String, dynamic>> usage = await db.query(
      'achats',
      where: 'articleId = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (usage.isNotEmpty) {
      // L'article est utilisé, on refuse la suppression
      print("Échec suppression : l'article est utilisé dans des factures.");
      return false;
    }

    // 2. Si non utilisé, on supprime
    int count = await db.delete(
      'articles',
      where: 'id = ?',
      whereArgs: [id],
    );

    return count > 0;
  }

  // Recherche dynamique
  Future<List<Article>> search(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('articles',
        where: 'designation LIKE ?',
        whereArgs: ['%$query%'],
        orderBy: 'designation');
    return maps.map((item) => Article.fromMap(item)).toList();
  }
}
