class DashboardDataModel {
  final double totalRevenue;
  final double pendingAmount;
  final int invoiceCount;
  final int clientCount;
  final int articleCount;
  final List<MonthlyStat> monthlyHistory;

  DashboardDataModel({
    required this.totalRevenue,
    required this.pendingAmount,
    required this.invoiceCount,
    required this.clientCount,
    required this.articleCount,
    required this.monthlyHistory,
  });
}

class MonthlyStat {
  final String month;
  final double paid;      // Status 'Payé'
  final double unpaid;    // Status 'Envoyé'
  final double draft;     // Status 'Brouillon'

  MonthlyStat({required this.month, this.paid = 0, this.unpaid = 0, this.draft = 0});
}