import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/achat.dart';

class AchatRepository {
  final DBHelper _dbHelper = DBHelper();

  // Récupérer les données brutes
  Future<List<Achat>> getByFactureId(String factureId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'achats',
      where: 'factureId = ?',
      whereArgs: [factureId],
    );
    return maps.map((item) => Achat.fromMap(item)).toList();
  }

  // Action groupée en transaction
  Future<void> replaceAchats(String factureId, List<Achat> nouveauxAchats) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      // Nettoyage
      await txn.delete(
        'achats',
        where: 'factureId = ?',
        whereArgs: [factureId],
      );
      // Insertion
      for (var achat in nouveauxAchats) {
        await txn.insert(
          'achats',
          achat.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> deleteByFactureId(String factureId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'achats',
      where: 'factureId = ?',
      whereArgs: [factureId],
    );
  }
}