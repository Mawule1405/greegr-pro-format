import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/facture.dart';

class FactureRepository {
  final DBHelper _dbHelper = DBHelper();

  Future<List<Facture>> getAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('factures', orderBy: 'date DESC');
    return maps.map((item) => Facture.fromMap(item)).toList();
  }

  Future<void> insertOrUpdate(Facture facture) async {
    final db = await _dbHelper.database;
    await db.insert(
      'factures',
      facture.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Transaction SQL : Supprime la facture ET ses achats en une seule opération atomique
  Future<void> deleteWithAchats(String id) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      // 1. Supprimer les lignes d'achats liées
      await txn.delete(
        'achats',
        where: 'factureId = ?',
        whereArgs: [id],
      );
      
      // 2. Supprimer la facture elle-même
      await txn.delete(
        'factures',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }
}