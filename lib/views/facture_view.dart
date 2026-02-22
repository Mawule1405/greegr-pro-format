import 'package:flutter/material.dart';
import 'package:taurus_pro_format/views/facture_detail_view.dart';
import 'package:taurus_pro_format/services/facture_service.dart';
import 'package:taurus_pro_format/themes/app_colors.dart'; // Import de ta centralisation
import '../models/facture.dart';

class FactureView extends StatefulWidget {
  final List<Facture> factures;
  final Color
      activeColor; // On garde le paramètre pour la flexibilité, mais on priorise AppColors

  const FactureView(
      {super.key, required this.factures, required this.activeColor});

  @override
  State<FactureView> createState() => _FactureViewState();
}

class _FactureViewState extends State<FactureView> {
  final FactureService _factureService = FactureService();

  late List<Facture> _facturesLocales;
  String _searchQuery = "";
  DateTime? _selectedDate;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _facturesLocales = List.from(widget.factures);
  }

  Future<void> _chargerFactures() async {
    setState(() => _isSyncing = true);
    try {
      final nouvellesFactures = await _factureService.fetchAll();
      if (mounted) {
        setState(() {
          _facturesLocales = nouvellesFactures;
          _isSyncing = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isSyncing = false);
      debugPrint("Erreur lors du rafraîchissement : $e");
    }
  }

  List<Facture> get _filteredFactures {
    return _facturesLocales.where((fac) {
      final matchesName =
          fac.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              fac.number.toLowerCase().contains(_searchQuery.toLowerCase());

      bool matchesDate = true;
      if (_selectedDate != null) {
        matchesDate = fac.date.year == _selectedDate!.year &&
            fac.date.month == _selectedDate!.month &&
            fac.date.day == _selectedDate!.day;
      }
      return matchesName && matchesDate;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // --- ZONE DE RECHERCHE ET FILTRE ---
        Container(
          color:
              AppColors.textDark, // Utilisation de AppColors (Gris Anthracite)
          padding: const EdgeInsets.fromLTRB(15, 15, 15, 20),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: "Rechercher une facture...",
                    prefixIcon:
                        Icon(Icons.search, color: AppColors.primaryGreen),
                    fillColor: AppColors.surface,
                    filled: true,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Bouton Calendrier
              _buildFilterIcon(
                icon: _selectedDate == null
                    ? Icons.calendar_today
                    : Icons.event_available,
                color: _selectedDate == null
                    ? Colors.white
                    : AppColors.primaryGreen,
                onTap: _pickDate,
                badge: _selectedDate != null,
              ),
              if (_selectedDate != null) ...[
                const SizedBox(width: 8),
                _buildFilterIcon(
                  icon: Icons.close,
                  color: Colors.redAccent,
                  onTap: () => setState(() => _selectedDate = null),
                ),
              ]
            ],
          ),
        ),

        // --- LISTE DES FACTURES ---
        Expanded(
          child: RefreshIndicator(
            onRefresh: _chargerFactures,
            color: AppColors.primaryGreen,
            child: _filteredFactures.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    itemCount: _filteredFactures.length,
                    itemBuilder: (context, index) {
                      final fac = _filteredFactures[index];
                      return _buildFactureCard(context, fac);
                    },
                  ),
          ),
        ),
      ],
    );
  }

  // Petit Helper pour les icônes de filtre
  Widget _buildFilterIcon(
      {required IconData icon,
      required Color color,
      required VoidCallback onTap,
      bool badge = false}) {
    return Stack(
      children: [
        IconButton(
          onPressed: onTap,
          icon: Icon(icon, color: color),
        ),
        if (badge)
          Positioned(
            right: 8,
            top: 8,
            child: Container(
              width: 8,
              height: 8,
              decoration: const BoxDecoration(
                  color: Colors.orange, shape: BoxShape.circle),
            ),
          )
      ],
    );
  }

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: SizedBox(
        height: MediaQuery.of(context).size.height * 0.5,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.receipt_long_outlined,
                  size: 70, color: Colors.grey.withOpacity(0.3)),
              const SizedBox(height: 15),
              const Text(
                "Aucune facture disponible",
                style: TextStyle(color: Colors.grey, fontSize: 16),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFactureCard(BuildContext context, Facture fac) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: InkWell(
        // Rendre toute la carte cliquable pour voir les détails
        borderRadius: BorderRadius.circular(15),
        onTap: () => _openDetails(fac),
        child: Column(
          children: [
            ListTile(
              contentPadding: const EdgeInsets.all(15),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreen.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.description,
                    color: AppColors.primaryGreen, size: 28),
              ),
              title: Text(fac.number,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 16)),
              subtitle: Text(
                "${fac.title}\n${fac.date.day}/${fac.date.month}/${fac.date.year}",
                style: TextStyle(
                    color: Colors.grey.shade600, fontSize: 13, height: 1.5),
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    "${fac.montantTotalFinal.toStringAsFixed(0)} F",
                    style: const TextStyle(
                        color: AppColors.primaryGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 17),
                  ),
                  const Icon(Icons.chevron_right, size: 16, color: Colors.grey),
                ],
              ),
            ),
            const Divider(height: 1, indent: 20, endIndent: 20),
            _buildActionButtons(context, fac),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, Facture fac) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton.icon(
            onPressed: () => _handleDelete(context, fac),
            icon: const Icon(Icons.delete_outline,
                size: 20, color: Colors.redAccent),
            label: const Text("Supprimer",
                style: TextStyle(color: Colors.redAccent, fontSize: 12)),
          ),
          TextButton.icon(
            onPressed: () => _openDetails(fac),
            icon: const Icon(Icons.visibility_outlined,
                size: 20, color: AppColors.textDark),
            label: const Text("Voir détails",
                style: TextStyle(color: AppColors.textDark, fontSize: 12)),
          ),
        ],
      ),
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
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme:
                const ColorScheme.light(primary: AppColors.primaryGreen),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  void _handleDelete(BuildContext context, Facture fac) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Confirmation"),
        content: Text("Supprimer la facture ${fac.number} ?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Annuler")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, elevation: 0),
            onPressed: () async {
              await _factureService.delete(fac.id);
              if (mounted) {
                Navigator.pop(ctx);
                _chargerFactures();
              }
            },
            child:
                const Text("Supprimer", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
