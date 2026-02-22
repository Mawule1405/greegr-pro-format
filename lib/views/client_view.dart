import 'package:flutter/material.dart';
import '../models/client.dart';
import '../services/client_service.dart';
import '../themes/app_colors.dart'; // Import de la centralisation des couleurs

class ClientView extends StatefulWidget {
  const ClientView({super.key});

  @override
  State<ClientView> createState() => ClientViewState();
}

class ClientViewState extends State<ClientView> {
  final ClientService _clientService = ClientService();
  List<Client> _clients = [];
  String _searchQuery = "";

  @override
  void initState() {
    super.initState();
    _refreshClients();
  }

  void _refreshClients() async {
    try {
      final data = _searchQuery.isEmpty
          ? await _clientService.fetchAll()
          : await _clientService.search(_searchQuery);
      if (mounted) setState(() => _clients = data);
    } catch (e) {
      debugPrint("Erreur rafraîchissement: $e");
    }
  }

  // Helper pour les boutons d'action (Edit/Delete)
  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: IconButton(
        constraints: const BoxConstraints(),
        padding: const EdgeInsets.all(8),
        icon: Icon(icon, color: color, size: 20),
        onPressed: onPressed,
      ),
    );
  }

  void _confirmDelete(Client client) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Confirmer la suppression"),
        content: Text(
            "Voulez-vous vraiment supprimer ${client.name} ? Cette action est irréversible."),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Annuler"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(ctx);
              bool success = await _clientService.delete(client.id);
              if (success) {
                _refreshClients();
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text("Client supprimé"),
                        backgroundColor: Colors.green),
                  );
                }
              } else {
                _showErrorDialog("Impossible de supprimer ce client.");
              }
            },
            child:
                const Text("Supprimer", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void showClientForm({Client? client}) {
    final nameCtrl = TextEditingController(text: client?.name);
    final phoneCtrl = TextEditingController(text: client?.phoneNumber);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Text(client == null ? "Nouveau Client" : "Modifier Client"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: "Nom complet",
                  labelStyle: TextStyle(color: AppColors.textDark),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.primaryGreen),
                  ),
                )),
            const SizedBox(height: 10),
            TextField(
                controller: phoneCtrl,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: "Téléphone",
                  labelStyle: TextStyle(color: AppColors.textDark),
                  focusedBorder: UnderlineInputBorder(
                    borderSide: BorderSide(color: AppColors.primaryGreen),
                  ),
                )),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child:
                  const Text("Annuler", style: TextStyle(color: Colors.grey))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGreen),
            onPressed: () async {
              if (nameCtrl.text.isEmpty) return;
              await _clientService.save(Client(
                id: client?.id ??
                    DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameCtrl.text,
                phoneNumber: phoneCtrl.text,
              ));
              if (mounted) {
                Navigator.pop(ctx);
                _refreshClients();
              }
            },
            child: const Text("Enregistrer",
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Attention"),
        content: Text(message),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text("OK"))
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.textDark, // Utilisation du gris anthracite
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(20),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 0, 15, 15),
            child: TextField(
              onChanged: (val) {
                _searchQuery = val;
                _refreshClients();
              },
              decoration: InputDecoration(
                hintText: "Rechercher un client...",
                fillColor: AppColors.surface, // Utilisation du blanc cassé
                filled: true,
                prefixIcon:
                    const Icon(Icons.search, color: AppColors.primaryGreen),
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryGreen, // Utilisation du vert Taurus
        onPressed: () => showClientForm(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _clients.isEmpty
          ? const Center(
              child: Text("Aucun client trouvé",
                  style: TextStyle(color: AppColors.textDark)))
          : ListView.builder(
              padding: const EdgeInsets.only(top: 10, bottom: 80),
              itemCount: _clients.length,
              itemBuilder: (context, index) {
                final client = _clients[index];
                return Card(
                  elevation: 2,
                  margin:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: ListTile(
                      leading: Container(
                        width: 45,
                        height: 45,
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen.withOpacity(0.1),
                          shape: BoxShape.circle,
                          border: Border.all(
                              color: AppColors.primaryGreen, width: 1),
                        ),
                        child: Center(
                          child: Text(
                            client.name.isNotEmpty
                                ? client.name[0].toUpperCase()
                                : "?",
                            style: const TextStyle(
                                color: AppColors.primaryGreen,
                                fontWeight: FontWeight.bold,
                                fontSize: 18),
                          ),
                        ),
                      ),
                      title: Text(
                        client.name,
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: AppColors.textDark),
                      ),
                      subtitle: Row(
                        children: [
                          const Icon(Icons.phone, size: 12, color: Colors.grey),
                          const SizedBox(width: 5),
                          Text(client.phoneNumber,
                              style: const TextStyle(color: Colors.grey)),
                        ],
                      ),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _buildActionButton(
                            icon: Icons.edit_outlined,
                            color: Colors.blue.shade700,
                            onPressed: () => showClientForm(client: client),
                          ),
                          const SizedBox(width: 8),
                          _buildActionButton(
                            icon: Icons.delete_outline,
                            color: Colors.red.shade700,
                            onPressed: () => _confirmDelete(client),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
