import 'package:flutter/material.dart';
import 'package:geegr_pro_format/views/facture_detail_view.dart';
import 'package:geegr_pro_format/services/facture_service.dart';
import '../models/facture.dart';

class FactureView extends StatefulWidget {
  final List<Facture> factures;
  final Color activeColor;

  const FactureView(
      {super.key, required this.factures, required this.activeColor});

  @override
  State<FactureView> createState() => _FactureViewState();
}

class _FactureViewState extends State<FactureView> {
  final FactureService _factureService = FactureService();

  // --- ÉTAT LOCAL ---
  late List<Facture> _facturesLocales; // Liste synchronisée avec la BDD
  String _searchQuery = "";
  DateTime? _selectedDate;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    // On initialise avec les données reçues, mais on va gérer notre propre liste
    _facturesLocales = List.from(widget.factures);
  }

  // --- LOGIQUE DE RAFRAÎCHISSEMENT ---
  Future<void> _chargerFactures() async {
    setState(() => _isSyncing = true);
    try {
      final nouvellesFactures = await _factureService.fetchAll();
      setState(() {
        _facturesLocales = nouvellesFactures;
        _isSyncing = false;
      });
    } catch (e) {
      setState(() => _isSyncing = false);
      debugPrint("Erreur lors du rafraîchissement : $e");
    }
  }

  // Filtrage combiné (Nom + Date) basé sur la liste locale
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
          color: const Color(0xFF6F767D), // geegrGrey
          padding: const EdgeInsets.fromLTRB(10, 15, 10, 15),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  onChanged: (value) => setState(() => _searchQuery = value),
                  decoration: InputDecoration(
                    hintText: "Rechercher par nom ou N°...",
                    prefixIcon: Icon(Icons.search, color: widget.activeColor),
                    fillColor: Colors.white,
                    filled: true,
                    isDense: true,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              IconButton(
                onPressed: _pickDate,
                icon: Icon(
                  _selectedDate == null
                      ? Icons.calendar_today
                      : Icons.event_available,
                  color:
                      _selectedDate == null ? Colors.white : widget.activeColor,
                ),
                tooltip: "Filtrer par date",
              ),
              if (_selectedDate != null)
                IconButton(
                  onPressed: () => setState(() => _selectedDate = null),
                  icon: const Icon(Icons.close, color: Colors.redAccent),
                  tooltip: "Effacer la date",
                ),
            ],
          ),
        ),

        // --- LISTE DES FACTURES AVEC PULL-TO-REFRESH ---
        Expanded(
          child: RefreshIndicator(
            onRefresh: _chargerFactures,
            color: widget.activeColor,
            child: _filteredFactures.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 12),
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

  Widget _buildEmptyState() {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        height: MediaQuery.of(context).size.height * 0.6,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 60, color: Colors.grey.shade400),
            const SizedBox(height: 10),
            const Text(
              "Aucune facture trouvée.",
              style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFactureCard(BuildContext context, Facture fac) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(10),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: Column(
        children: [
          ListTile(
            contentPadding: const EdgeInsets.all(12),
            leading: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: widget.activeColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child:
                  Icon(Icons.receipt_long, color: widget.activeColor, size: 30),
            ),
            title: Text(fac.number,
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)),
            subtitle: Padding(
              padding: const EdgeInsets.only(top: 8.0),
              child: Text(
                "${fac.title}\n📅 ${fac.date.day}/${fac.date.month}/${fac.date.year}",
                style: TextStyle(color: Colors.grey.shade700, height: 1.4),
              ),
            ),
            trailing: Text(
              "${fac.montantTotalFinal.toStringAsFixed(0)} F",
              style: TextStyle(
                  color: widget.activeColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 18),
            ),
          ),
          const Divider(height: 1, indent: 15, endIndent: 15),
          _buildActionButtons(context, fac),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context, Facture fac) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          // BOUTON MODIFIER
          TextButton.icon(
            onPressed: () async {
              // On attend le retour de la page de détail
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => FactureDetailView(facture: fac),
                ),
              );
              // Au retour, on rafraîchit la liste
              _chargerFactures();
            },
            icon: const Icon(Icons.edit_note, size: 22),
            label: const Text("Détails"),
            style: TextButton.styleFrom(foregroundColor: Colors.blueGrey),
          ),
          const SizedBox(width: 10),
          // BOUTON SUPPRIMER
          TextButton.icon(
            onPressed: () => _handleDelete(context, fac),
            icon: const Icon(Icons.delete_sweep_outlined, size: 22),
            label: const Text(""),
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
          ),
        ],
      ),
    );
  }

  Future<void> _pickDate() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(primary: widget.activeColor),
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
        title: const Text("Supprimer la facture ?"),
        content: Text(
            "Voulez-vous supprimer définitivement la facture ${fac.number} ?"),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text("Annuler")),
          TextButton(
            onPressed: () async {
              await _factureService.delete(fac.id);
              if (mounted) {
                Navigator.pop(ctx);
                _chargerFactures(); // Rafraîchir après suppression
              }
            },
            child: const Text("Supprimer", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
