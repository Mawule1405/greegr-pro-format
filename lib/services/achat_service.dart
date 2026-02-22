import 'package:taurus_pro_format/database/db_helper.dart';

import '../models/achat.dart';
// Importe ton DBHelper ici
import 'package:sqflite/sqflite.dart';

class AchatService {
  final DBHelper _dbHelper = DBHelper();

  // --- SAUVEGARDE ---
  Future<void> sauvegarderPlusieurs(List<Achat> nouveauxAchats) async {
    if (nouveauxAchats.isEmpty) return;

    final db = await _dbHelper.database;
    String facId = nouveauxAchats.first.factureId;

    // Utilisation d'une transaction pour être sûr que tout ou rien n'est enregistré
    await db.transaction((txn) async {
      // 1. On nettoie les anciens achats pour cette facture (évite les doublons)
      await txn.delete(
        'achats',
        where: 'factureId = ?',
        whereArgs: [facId],
      );

      // 2. On insère les nouvelles lignes
      for (var achat in nouveauxAchats) {
        await txn.insert(
          'achats',
          achat.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });

    print("${nouveauxAchats.length} lignes d'achats enregistrées en BDD.");
  }

  // --- RÉCUPÉRATION ---
  Future<List<Achat>> getAchatsByFacture(String factureId) async {
    final db = await _dbHelper.database;

    final List<Map<String, dynamic>> maps = await db.query(
      'achats',
      where: 'factureId = ?',
      whereArgs: [factureId],
    );

    return List.generate(maps.length, (i) => Achat.fromMap(maps[i]));
  }

  // --- CALCUL ---
  double calculerTotalAchats(List<Achat> liste) {
    return liste.fold(0, (sum, item) => sum + item.totalLigne);
  }

  // --- SUPPRESSION ---
  Future<void> supprimerAchatsParFacture(String factureId) async {
    final db = await _dbHelper.database;
    await db.delete(
      'achats',
      where: 'factureId = ?',
      whereArgs: [factureId],
    );
    print("Nettoyage des achats effectué pour la facture: $factureId");
  }
}
