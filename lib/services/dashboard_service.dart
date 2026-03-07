import '../models/dashboard_data_model.dart';
import '../repositories/dashboard_repository.dart';

class DashboardService {
  final DashboardRepository _repository = DashboardRepository();

  Future<DashboardDataModel> getDashboardData() async {
    final rawData = await _repository.getRawDashboardData();
    
    // Transformation des données brutes en liste d'objets MonthlyStat
    Map<String, MonthlyStat> statsMap = {};
    final List<Map<String, dynamic>> monthlyRaw = rawData['monthly_raw'];

    for (var row in monthlyRaw) {
      String m = _getMonthAbbreviation(row['mois']);
      statsMap.putIfAbsent(m, () => MonthlyStat(month: m));
      
      double val = (row['montant'] as num).toDouble();
      
      // Assignation selon le statut
      if (row['status'] == 'Payée') {
        statsMap[m] = MonthlyStat(month: m, paid: val, unpaid: statsMap[m]!.unpaid, draft: statsMap[m]!.draft);
      } else if (row['status'] == 'Envoyée') {
        statsMap[m] = MonthlyStat(month: m, paid: statsMap[m]!.paid, unpaid: val, draft: statsMap[m]!.draft);
      } else if (row['status'] == 'Brouillon') {
        statsMap[m] = MonthlyStat(month: m, paid: statsMap[m]!.paid, unpaid: statsMap[m]!.unpaid, draft: val);
      }
    }

    return DashboardDataModel(
      totalRevenue: rawData['total_revenue'],
      pendingAmount: rawData['pending_amount'],
      invoiceCount: rawData['invoice_count'],
      clientCount: rawData['client_count'],
      articleCount: rawData['article_count'],
      monthlyHistory: statsMap.values.toList(),
    );
  }

  String _getMonthAbbreviation(String monthNum) {
    const months = {
      '01': 'Jan', '02': 'Fév', '03': 'Mar', '04': 'Avr',
      '05': 'Mai', '06': 'Juin', '07': 'Juil', '08': 'Août',
      '09': 'Sept', '10': 'Oct', '11': 'Nov', '12': 'Déc'
    };
    return months[monthNum] ?? monthNum;
  }
}