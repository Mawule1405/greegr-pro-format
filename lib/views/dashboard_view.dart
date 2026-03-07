import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../themes/app_colors.dart';
import '../services/dashboard_service.dart';
import '../models/dashboard_data_model.dart';

class DashboardView extends StatefulWidget {
  const DashboardView({super.key});

  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  final DashboardService _dashboardService = DashboardService();
  final currencyFormat = NumberFormat.currency(locale: 'fr_FR', symbol: 'FCFA', decimalDigits: 0);

  bool _isLoading = true;
  DashboardDataModel? _data;

  // Palette de couleurs
  final Color colorPaye = AppColors.primaryGreen;
  final Color colorImpays = Colors.orangeAccent;
  final Color colorBrouillon = Colors.blueGrey;

  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    setState(() => _isLoading = true);
    try {
      final stats = await _dashboardService.getDashboardData();
      setState(() {
        _data = stats;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      // Gérer l'erreur ici si nécessaire
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Tableau de bord",
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: AppColors.textDark,
        actions: [
          IconButton(
              onPressed: _refreshData,
              icon: const Icon(Icons.refresh, size: 20, color: AppColors.primaryGreen)),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryGreen))
          : RefreshIndicator(
              onRefresh: _refreshData,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeaderCard(),
                    const SizedBox(height: 25),
                    _buildSectionTitle("INDICATEURS DE PERFORMANCE"),
                    const SizedBox(height: 15),
                    _buildKPISection(),
                    const SizedBox(height: 25),
                    _buildSectionTitle("ÉVOLUTION DES 6 DERNIERS MOIS"),
                    const SizedBox(height: 10),
                    _buildLegend(),
                    const SizedBox(height: 15),
                    _buildLineChartCard(),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildHeaderCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: [AppColors.primaryGreen, AppColors.primaryGreen.withOpacity(0.8)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
              color: AppColors.primaryGreen.withOpacity(0.3),
              blurRadius: 15,
              offset: const Offset(0, 8)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Chiffre d'Affaires Global (Encaissé)",
              style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 10),
          Text(
            currencyFormat.format(_data?.totalRevenue ?? 0),
            style: const TextStyle(color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 15),
          const Divider(color: Colors.white24),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _headerSubStat("Clients", _data?.clientCount.toString() ?? "0"),
              _headerSubStat("Articles", _data?.articleCount.toString() ?? "0"),
            ],
          )
        ],
      ),
    );
  }

  Widget _headerSubStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white60, fontSize: 11)),
        Text(value,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }

  Widget _buildKPISection() {
    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 1.4,
      children: [
        _buildKPICard("Total Factures", _data!.invoiceCount.toString(), Icons.receipt_long, AppColors.primaryGreen),
        _buildKPICard("En attente", currencyFormat.format(_data!.pendingAmount), Icons.warning_amber_rounded, Colors.orange),
        _buildKPICard("Recouvrement", "${_calculateRecoveryRate()}%", Icons.pie_chart, Colors.blue),
        _buildKPICard("Panier Moyen", currencyFormat.format(_calculateAverage()), Icons.analytics, Colors.purple),
      ],
    );
  }

  double _calculateRecoveryRate() {
    if (_data == null || (_data!.totalRevenue + _data!.pendingAmount) == 0) return 0;
    return ((_data!.totalRevenue / (_data!.totalRevenue + _data!.pendingAmount)) * 100).roundToDouble();
  }

  double _calculateAverage() {
    if (_data == null || _data!.invoiceCount == 0) return 0;
    return _data!.totalRevenue / _data!.invoiceCount;
  }

  Widget _buildKPICard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: 8),
          Text(value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, overflow: TextOverflow.ellipsis)),
          const SizedBox(height: 4),
          Text(label, style: TextStyle(color: Colors.grey[500], fontSize: 10)),
        ],
      ),
    );
  }

  Widget _buildLegend() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _legendItem("Payé", colorPaye),
        const SizedBox(width: 15),
        _legendItem("Impayé", colorImpays),
        const SizedBox(width: 15),
        _legendItem("Brouillon", colorBrouillon),
      ],
    );
  }

  Widget _legendItem(String text, Color color) {
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 5),
        Text(text, style: const TextStyle(fontSize: 10, color: Colors.grey)),
      ],
    );
  }

  Widget _buildLineChartCard() {
    if (_data == null || _data!.monthlyHistory.isEmpty) return const SizedBox();

    double maxVal = 1;
    for (var stat in _data!.monthlyHistory) {
      double localMax = [stat.paid, stat.unpaid, stat.draft].reduce((a, b) => a > b ? a : b);
      if (localMax > maxVal) maxVal = localMax;
    }

    double scale = maxVal > 1000000 ? 1000000 : 1000;
    String unit = maxVal > 1000000 ? "M" : "K";

    return Container(
      height: 330,
      padding: const EdgeInsets.fromLTRB(10, 25, 25, 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: LineChart(
        LineChartData(
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              tooltipBgColor:  const Color(0xFF2D2D2D), // Fond sombre
              tooltipRoundedRadius: 8,
              getTooltipItems: (List<LineBarSpot> touchedBarSpots) {
                return touchedBarSpots.map((barSpot) {
                  return LineTooltipItem(
                    "${barSpot.y.toStringAsFixed(1)} $unit",
                    const TextStyle(
                      color: Colors.white, // Texte en blanc
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  );
                }).toList();
              },
            ),
          ),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            getDrawingHorizontalLine: (value) => FlLine(color: Colors.grey.shade100, strokeWidth: 1),
          ),
          titlesData: FlTitlesData(
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 40,
                getTitlesWidget: (v, m) => Text("${v.toStringAsFixed(1)}$unit",
                    style: const TextStyle(fontSize: 9, color: Colors.grey)),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1, // Évite la répétition des libellés
                getTitlesWidget: (value, meta) {
                  int i = value.toInt();
                  if (i >= 0 && i < _data!.monthlyHistory.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(_data!.monthlyHistory[i].month,
                          style: const TextStyle(fontSize: 10, color: Colors.grey)),
                    );
                  }
                  return const Text('');
                },
              ),
            ),
          ),
          borderData: FlBorderData(show: false),
          lineBarsData: [
            _lineData(_data!.monthlyHistory.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.paid / scale)).toList(), colorPaye),
            _lineData(_data!.monthlyHistory.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.unpaid / scale)).toList(), colorImpays),
            _lineData(_data!.monthlyHistory.asMap().entries.map((e) => FlSpot(e.key.toDouble(), e.value.draft / scale)).toList(), colorBrouillon),
          ],
        ),
      ),
    );
  }

  LineChartBarData _lineData(List<FlSpot> spots, Color color) {
    return LineChartBarData(
      spots: spots,
      isCurved: true,
      curveSmoothness: 0.35,
      color: color,
      barWidth: 3,
      isStrokeCapRound: true,
      dotData: FlDotData(
        show: true,
        getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
          radius: 3.5,
          color: Colors.white,
          strokeWidth: 2,
          strokeColor: color,
        ),
      ),
      belowBarData: BarAreaData(show: true, color: color.withOpacity(0.05)),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(title,
        style: const TextStyle(
            fontSize: 11, fontWeight: FontWeight.bold, color: AppColors.primaryGreen, letterSpacing: 1.1));
  }
}