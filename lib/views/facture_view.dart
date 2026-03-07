import 'package:flutter/material.dart';
import '../models/facture.dart';
import '../services/facture_service.dart';
import '../themes/app_colors.dart';
import 'facture_detail_view.dart';

class FactureView extends StatefulWidget {
  final List<Facture> factures;
  const FactureView({super.key, required this.factures, required Color activeColor});

  @override
  State<FactureView> createState() => _FactureViewState();
}

class _FactureViewState extends State<FactureView> with SingleTickerProviderStateMixin {
  final FactureService _factureService = FactureService();
  late List<Facture> _facturesLocales;
  late TabController _tabController;
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _facturesLocales = List.from(widget.factures);
    _tabController = TabController(length: 5, vsync: this);
  }

  Future<void> _refresh() async {
    final data = await _factureService.fetchAll();
    if (mounted) setState(() => _facturesLocales = data);
  }

  // --- ACTIONS LOGIQUES ---

  void _convertToInvoice(Facture fac) async {
    bool confirm = await _showConfirmDialog("Conversion", "Transformer ce devis en facture officielle ?", AppColors.primaryGreen);
    if (confirm) {
      await _factureService.convertToInvoice(fac);
      _refresh();
    }
  }

  void _quickUpdateStatus(Facture fac) async {
    String next = fac.status == "Brouillon" ? "Envoyée" : "Payée";
    bool confirm = await _showConfirmDialog("Statut", "Passer à l'état : $next ?", next == "Envoyée" ? Colors.blue : Colors.green);
    if (confirm) {
      fac.status = next;
      await _factureService.save(fac);
      _refresh();
    }
  }

  void _duplicate(Facture base) async {
    bool confirm = await _showConfirmDialog("Dupliquer", "Créer une copie ?", Colors.blueGrey);
    if (confirm) {
      final clone = Facture(
        id: "ID-${DateTime.now().microsecondsSinceEpoch}",
        number: _factureService.generateUniqueNumber(isProforma: base.isProforma),
        title: "${base.title} (Copie)",
        date: DateTime.now(),
        totalAchat: base.totalAchat,
        mainDoeuvre: base.mainDoeuvre,
        clientId: base.clientId,
        status: "Brouillon",
        isProforma: base.isProforma,
      );
      await _factureService.duplicate(base.id, clone);
      _refresh();
    }
  }

  void _delete(Facture fac) async {
    bool confirm = await _showConfirmDialog("Supprimer", "Effacer ${fac.number} ?", Colors.red);
    if (confirm) {
      await _factureService.delete(fac.id);
      _refresh();
    }
  }

  Future<bool> _showConfirmDialog(String title, String msg, Color color) async {
    return await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(title, style: TextStyle(color: color, fontWeight: FontWeight.bold)),
        content: Text(msg),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text("NON")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: color),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text("OUI", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    ) ?? false;
  }

  // --- INTERFACE ---

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildSearchBar(),
        _buildTabBar(),
        Expanded(
          child: TabBarView(
            controller: _tabController,
            children: [
              _buildList(null, null),
              _buildList(null, true),
              _buildList("Brouillon", false),
              _buildList("Envoyée", false),
              _buildList("Payée", false),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSearchBar() {
    return Container(
      color: AppColors.primaryGreen,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      child: TextField(
        onChanged: (v) => setState(() => _searchQuery = v),
        decoration: InputDecoration(
          hintText: "Rechercher...",
          prefixIcon: const Icon(Icons.search),
          fillColor: Colors.white,
          filled: true,
          isDense: true,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        ),
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      color: AppColors.primaryGreen,
      child: TabBar(
        controller: _tabController,
        isScrollable: true,
        indicatorColor: Colors.white,
        indicatorWeight: 3,
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white.withOpacity(0.7),
        labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
        unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.normal, fontSize: 13),
        tabs: const [
          Tab(text: "Toutes"),
          Tab(text: "Pro forma"),
          Tab(text: "Brouillon"),
          Tab(text: "Envoi"),
          Tab(text: "Payé"),
        ],
      ),
    );
  }

  Widget _buildList(String? statusFilter, bool? proformaFilter) {
    final filtered = _facturesLocales.where((f) {
      final mSearch = f.title.toLowerCase().contains(_searchQuery.toLowerCase()) || f.number.contains(_searchQuery);
      final mStatus = (statusFilter == null || f.status == statusFilter);
      final mProforma = (proformaFilter == null || f.isProforma == proformaFilter);
      return mSearch && mStatus && mProforma;
    }).toList();

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.separated(
        itemCount: filtered.length,
        separatorBuilder: (_, __) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final f = filtered[i];
          return ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8), // Réduit de 20 à 8 pour éviter l'overflow
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => FactureDetailView(facture: f))).then((_) => _refresh()),
            leading: _buildLeadingIcon(f),
            title: Text(f.number, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 2),
                Text(f.title, style: const TextStyle(fontSize: 13, color: Colors.black87), maxLines: 1, overflow: TextOverflow.ellipsis),
                const SizedBox(height: 6),
                _buildStatusBadge(f),
              ],
            ),
            trailing: SizedBox(
              width: 130, // Largeur optimisée
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text("${f.montantTotalFinal.toInt()} F", 
                    style: const TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (f.isProforma)
                        _buildSmallIconButton(icon: Icons.published_with_changes, color: Colors.orange, onPressed: () => _convertToInvoice(f))
                      else if (f.status != "Payée")
                        _buildSmallIconButton(
                          icon: f.status == "Brouillon" ? Icons.send_rounded : Icons.check_circle, 
                          color: f.status == "Brouillon" ? Colors.blue : Colors.green, 
                          onPressed: () => _quickUpdateStatus(f)
                        ),
                      _buildSmallIconButton(icon: Icons.copy_rounded, color: Colors.blueGrey, onPressed: () => _duplicate(f)),
                      _buildSmallIconButton(icon: Icons.delete_outline_rounded, color: Colors.redAccent, onPressed: () => _delete(f)),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // --- WIDGETS UTILES ---

  Widget _buildSmallIconButton({required IconData icon, required Color color, required VoidCallback onPressed}) {
    return GestureDetector(
      onTap: onPressed,
      behavior: HitTestBehavior.opaque, // Améliore la zone de clic
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
        child: Icon(icon, color: color, size: 18), // Taille réduite pour éviter l'overflow
      ),
    );
  }

  Widget _buildStatusBadge(Facture f) {
    Color color = f.isProforma ? Colors.orange : (f.status == "Payée" ? Colors.green : (f.status == "Envoyée" ? Colors.blue : Colors.grey));
    String label = f.isProforma ? "PRO FORMA" : f.status.toUpperCase();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(4),
        border: Border.all(color: color.withOpacity(0.4), width: 0.5),
      ),
      child: Text(label, style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
    );
  }

  Widget _buildLeadingIcon(Facture f) {
    Color color = f.isProforma ? Colors.orange : (f.status == "Payée" ? Colors.green : (f.status == "Envoyée" ? Colors.blue : Colors.grey));
    IconData icon = f.isProforma ? Icons.assignment_outlined : Icons.receipt_long_rounded;
    return CircleAvatar(
      radius: 18,
      backgroundColor: color.withOpacity(0.1),
      child: Icon(icon, color: color, size: 18),
    );
  }
}