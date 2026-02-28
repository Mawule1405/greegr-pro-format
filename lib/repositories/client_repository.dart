import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/client.dart';

class ClientRepository {
  final DBHelper _dbHelper = DBHelper();

  Future<List<Client>> getAll() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query('clients', orderBy: 'name');
    return maps.map((item) => Client.fromMap(item)).toList();
  }

  Future<Client?> getByName(String name, String excludeId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'clients',
      where: 'LOWER(name) = ? AND id != ?',
      whereArgs: [name.trim().toLowerCase(), excludeId],
      limit: 1,
    );
    if (maps.isEmpty) return null;
    return Client.fromMap(maps.first);
  }

  Future<bool> isClientLinkedToFactures(String clientId) async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> usage = await db.query(
      'factures',
      where: 'clientId = ?',
      whereArgs: [clientId],
      limit: 1,
    );
    return usage.isNotEmpty;
  }

  Future<void> insertOrUpdate(Client client) async {
    final db = await _dbHelper.database;
    await db.insert(
      'clients',
      client.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deleteById(String id) async {
    final db = await _dbHelper.database;
    return await db.delete('clients', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Client>> searchByName(String query) async {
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