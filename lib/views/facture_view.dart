import 'package:flutter/material.dart';
import 'package:taurus_pro_format/views/facture_detail_view.dart';
import 'package:taurus_pro_format/services/facture_service.dart';
import 'package:taurus_pro_format/themes/app_colors.dart';
import '../models/facture.dart';

class FactureView extends StatefulWidget {
  final List<Facture> factures;
  final Color activeColor;

  const FactureView({super.key, required this.factures, required this.activeColor});

  @override
  State<FactureView> createState() => _FactureViewState();
}

class _FactureViewState extends State<FactureView> {
  final FactureService _factureService = FactureService();
  late List<Facture> _facturesLocales;
  String _searchQuery = "";
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _facturesLocales = List.from(widget.factures);
  }

  // --- LOGIQUE ---

  Future<void> _chargerFactures() async {
    try {
      final nouvellesFactures = await _factureService.fetchAll();
      if (mounted) setState(() => _facturesLocales = nouvellesFactures);
    } catch (e) {
      debugPrint("Erreur rafraîchissement : $e");
    }
  }

  List<Facture> get _filteredFactures {
    return _facturesLocales.where((fac) {
      final matchesName = fac.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
                          fac.number.toLowerCase().contains(_searchQuery.toLowerCase());
      bool matchesDate = _selectedDate == null ||
          (fac.date.year == _selectedDate!.year &&
           fac.date.month == _selectedDate!.month &&
           fac.date.day == _selectedDate!.day);
      return matchesName && matchesDate;
    }).toList();
  }

  // --- COMPOSANT BOUTON D'ACTION COMPACT ---

  Widget _buildIconButton({required IconData icon, required Color color, required VoidCallback onTap}) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, color: color, size: 20),
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      constraints: const BoxConstraints(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- BARRE DE RECHERCHE & FILTRE (STYLE ÉPURÉ) ---
        Container(
          color: AppColors.primaryGreen,
          padding: const EdgeInsets.fromLTRB(15, 12, 15, 12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: "Rechercher une facture...",
                    prefixIcon: const Icon(Icons.search, size: 20),
                    fillColor: Colors.white,
                    filled: true,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              _buildFilterButton(),
            ],
          ),
        ),

        // --- LISTE DES FACTURES (STYLE LISTTILE COMPACT) ---
        Expanded(
          child: RefreshIndicator(
            onRefresh: _chargerFactures,
            color: AppColors.primaryGreen,
            child: _filteredFactures.isEmpty
                ? _buildEmptyState()
                : ListView.separated(
                    itemCount: _filteredFactures.length,
                    separatorBuilder: (context, index) => const Divider(height: 1, indent: 65, color: Color(0xFFF0F0F0)),
                    itemBuilder: (context, index) {
                      final fac = _filteredFactures[index];
                      return ListTile(
                        dense: true,
                        onTap: () => _openDetails(fac),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                        leading: CircleAvatar(
                          radius: 18,
                          backgroundColor: AppColors.primaryGreen.withOpacity(0.1),
                          child: const Icon(Icons.receipt_outlined, color: AppColors.primaryGreen, size: 18),
                        ),
                        title: Text(
                          fac.number,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        subtitle: Text(
                          "${fac.title} • ${fac.date.day}/${fac.date.month}",
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              "${fac.montantTotalFinal.toStringAsFixed(0)} F",
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: AppColors.primaryGreen),
                            ),
                            const SizedBox(width: 8),
                            _buildIconButton(
                              icon: Icons.delete_outline,
                              color: Colors.red,
                              onTap: () => _handleDelete(context, fac),
                            ),
                            const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ),
      ],
    );
  }

  // --- HELPERS UI ---

  Widget _buildFilterButton() {
    return GestureDetector(
      onTap: _pickDate,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: _selectedDate == null ? Colors.white.withOpacity(0.2) : Colors.white,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          _selectedDate == null ? Icons.calendar_today_outlined : Icons.event_available,
          color: _selectedDate == null ? Colors.white : AppColors.primaryGreen,
          size: 20,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text("Aucune facture", style: TextStyle(color: Colors.grey, fontSize: 14)),
    );
  }

  void _openDetails(Facture fac) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => FactureDetailView(facture: fac)),
    );
    _chargerFactures();
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2022),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _handleDelete(BuildContext context, Facture fac) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer"),
        content: Text("Supprimer la facture ${fac.number} ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Non")),
          TextButton(
            onPressed: () async {
              await _factureService.delete(fac.id);
              if (mounted) {
                Navigator.pop(ctx);
                _chargerFactures();
              }
            },
            child: const Text("Oui", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}