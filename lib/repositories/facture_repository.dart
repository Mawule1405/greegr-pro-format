import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/facture.dart';

class FactureRepository {
  final DBHelper _dbHelper = DBHelper();

  /// Récupère toutes les factures (Réelles et Pro forma) triées par date
  Future<List<Facture>> getAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('factures', orderBy: 'date DESC');
    return maps.map((item) => Facture.fromMap(item)).toList();
  }

  /// Insère ou met à jour (Grâce au ConflictAlgorithm.replace)
  Future<void> insertOrUpdate(Facture facture) async {
    final db = await _dbHelper.database;
    await db.insert(
      'factures',
      facture.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// DUPLICATION ATOMIQUE
  /// Copie l'en-tête et toutes les lignes d'achats associées.
  Future<void> duplicateFull(String originalId, Facture newFacture) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      // 1. Insertion de la nouvelle facture (le Map inclut automatiquement isProforma)
      await txn.insert('factures', newFacture.toMap());

      // 2. Récupération des articles de la facture source
      final List<Map<String, dynamic>> originalAchats = await txn.query(
        'achats',
        where: 'factureId = ?',
        whereArgs: [originalId],
      );

      // 3. Duplication des lignes d'achats avec IDs uniques
      for (var i = 0; i < originalAchats.length; i++) {
        Map<String, dynamic> copyAchat = Map.from(originalAchats[i]);
        
        // Utilisation des microsecondes pour éviter toute collision d'ID si la boucle est trop rapide
        final uniqueSuffix = DateTime.now().microsecondsSinceEpoch;
        copyAchat['id'] = "ACH-${newFacture.id}-$i-$uniqueSuffix";
        
        // Liaison à la nouvelle facture
        copyAchat['factureId'] = newFacture.id;

        await txn.insert('achats', copyAchat);
      }
    });
  }

  /// Suppression complète (Cascade manuelle pour sécurité)
  Future<void> deleteWithAchats(String id) async {
    final db = await _dbHelper.database;
    await db.transaction((txn) async {
      await txn.delete(
        'achats',
        where: 'factureId = ?',
        whereArgs: [id],
      );
      await txn.delete(
        'factures',
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }
}