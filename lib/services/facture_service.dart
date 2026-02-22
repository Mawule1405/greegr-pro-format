import 'package:taurus_pro_format/database/db_helper.dart';

import '../models/facture.dart';

import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart';

class FactureService {
  final DBHelper _dbHelper = DBHelper();

  // --- RÉCUPÉRATION ---

  Future<List<Facture>> fetchAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('factures', orderBy: 'date DESC');
    return maps.map((item) => Facture.fromMap(item)).toList();
  }

  Future<List<Facture>> filterByPeriod(int year, {int? month}) async {
    final all = await fetchAll();
    return all.where((fac) {
      final matchesYear = fac.date.year == year;
      final matchesMonth = month == null || fac.date.month == month;
      return matchesYear && matchesMonth;
    }).toList();
  }

  // --- ACTIONS ---

  Future<void> save(Facture facture) async {
    final db = await _dbHelper.database;
    await db.insert(
      'factures',
      facture.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    debugPrint("Facture ${facture.number} enregistrée en BDD.");
  }

  /// Supprime une facture ET ses lignes d'achats associées
  Future<bool> delete(String id) async {
    final db = await _dbHelper.database;
    try {
      await db.transaction((txn) async {
        // 1. Supprimer les lignes d'achats liées (Nettoyage automatique)
        await txn.delete(
          'achats',
          where: 'factureId = ?',
          whereArgs: [id],
        );
        
        // 2. Supprimer la facture
        await txn.delete(
          'factures',
          where: 'id = ?',
          whereArgs: [id],
        );
      });
      debugPrint("Facture et achats associés supprimés.");
      return true;
    } catch (e) {
      debugPrint("Erreur suppression facture : $e");
      return false;
    }
  }

  // --- LOGIQUE MÉTIER ---

  String generateInvoiceNumber() {
    final now = DateTime.now();
    final timestamp = "${now.year.toString().substring(2)}${_pad(now.month)}${_pad(now.day)}${_pad(now.hour)}${_pad(now.minute)}";
    return "FAC-$timestamp";
  }

  String _pad(int value) => value.toString().padLeft(2, '0');
}