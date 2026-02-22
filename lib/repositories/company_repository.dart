import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';
import '../models/company.dart';

class CompanyRepository {
  final DBHelper _dbHelper = DBHelper();

  // Récupérer le profil depuis SQL
  Future<Company?> getCompany() async {
    final db = await _dbHelper.database;
    final List<Map<String, dynamic>> maps = await db.query(
      'company',
      where: 'id = ?',
      whereArgs: [1],
    );

    if (maps.isNotEmpty) {
      return Company.fromMap(maps.first);
    }
    return null;
  }

  // Insérer ou mettre à jour (Upsert)
  Future<int> upsertCompany(Company company) async {
    final db = await _dbHelper.database;
    Map<String, dynamic> data = company.toMap();
    data['id'] = 1; // Sécurité pour le mode tout public

    return await db.insert(
      'company',
      data,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Supprimer le profil
  Future<int> deleteCompany() async {
    final db = await _dbHelper.database;
    return await db.delete('company', where: 'id = ?', whereArgs: [1]);
  }
}