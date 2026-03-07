import 'package:sqflite/sqflite.dart';
import '../database/db_helper.dart';

class DashboardRepository {
  final DBHelper _dbHelper = DBHelper();

  Future<Map<String, dynamic>> getRawDashboardData() async {
    final db = await _dbHelper.database;

    // 1. Chiffre d'Affaires Total (Payé uniquement)
    final revenueRes = await db.rawQuery(
        "SELECT SUM(totalAchat + mainDoeuvre) as total FROM factures WHERE status = 'Payée' AND isProforma = 0");
    
    // 2. Montant en attente (Status != 'Payé')
    final pendingRes = await db.rawQuery(
        "SELECT SUM(totalAchat + mainDoeuvre) as total FROM factures WHERE status != 'Payée' AND isProforma = 0");

    // 3. Comptes globaux
    final invCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM factures WHERE isProforma = 0')) ?? 0;
    final cliCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM clients')) ?? 0;
    final artCount = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM articles')) ?? 0;

    // 4. Stats détaillées par mois et par statut (6 derniers mois)
    final List<Map<String, dynamic>> monthlyRes = await db.rawQuery('''
      SELECT 
        strftime('%m', date) as mois,
        status,
        SUM(totalAchat + mainDoeuvre) as montant
      FROM factures
      WHERE date >= date('now', '-6 months') AND isProforma = 0
      GROUP BY mois, status
      ORDER BY date ASC
    ''');

    return {
      'total_revenue': (revenueRes.first['total'] as num?)?.toDouble() ?? 0.0,
      'pending_amount': (pendingRes.first['total'] as num?)?.toDouble() ?? 0.0,
      'invoice_count': invCount,
      'client_count': cliCount,
      'article_count': artCount,
      'monthly_raw': monthlyRes,
    };
  }
}