import 'package:taurus_pro_format/database/db_helper.dart';

import '../models/client.dart';

import 'package:sqflite/sqflite.dart';
import 'package:flutter/foundation.dart';

class ClientService {
  final DBHelper _dbHelper = DBHelper();

  // --- RÉCUPÉRATION ---

  Future<List<Client>> fetchAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('clients', orderBy: 'name');
    return maps.map((item) => Client.fromMap(item)).toList();
  }

  // --- ACTIONS AVEC SÉCURITÉ ---

  // Enregistrer avec vérification de doublon de nom
  Future<void> save(Client client) async {
    final db = await _dbHelper.database;

    // 1. Vérifier si un client avec le même nom existe déjà (insensible à la casse)
    final List<Map<String, dynamic>> existing = await db.query(
      'clients',
      where: 'LOWER(name) = ? AND id != ?',
      whereArgs: [client.name.toLowerCase(), client.id],
    );

    if (existing.isNotEmpty) {
      throw Exception("Un client nommé '${client.name}' existe déjà.");
    }

    // 2. Insertion ou mise à jour
    await db.insert(
      'clients',
      client.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    debugPrint("Client enregistré en BDD: ${client.name}");
  }

  // Suppression avec vérification de liaison facture
  Future<bool> delete(String clientId) async {
    final db = await _dbHelper.database;

    // 1. Vérifier si le client est lié à au moins une facture
    final List<Map<String, dynamic>> usage = await db.query(
      'factures',
      where: 'clientId = ?',
      whereArgs: [clientId],
      limit: 1,
    );

    if (usage.isNotEmpty) {
      // Le client est lié à une facture, on refuse la suppression
      debugPrint("Échec suppression : le client est lié à des factures.");
      return false; 
    }

    // 2. Si aucune facture trouvée, on procède à la suppression
    int count = await db.delete(
      'clients',
      where: 'id = ?',
      whereArgs: [clientId],
    );
    
    return count > 0;
  }

  // Recherche dynamique
  Future<List<Client>> search(String query) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'clients',
      where: 'name LIKE ?',
      whereArgs: ['%$query%'],
      orderBy: 'name'
    );
    return maps.map((item) => Client.fromMap(item)).toList();
  }
}