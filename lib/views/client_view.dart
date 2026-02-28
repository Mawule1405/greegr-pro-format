import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../models/client.dart';
import '../services/client_service.dart';
import '../themes/app_colors.dart';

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

  // --- LOGIQUE DE COMMUNICATION ---

  Future<void> _makePhoneCall(String phoneNumber) async {
    if (phoneNumber.isEmpty) return;
    final Uri launchUri = Uri(scheme: 'tel', path: phoneNumber);
    if (await canLaunchUrl(launchUri)) await launchUrl(launchUri);
  }

  Future<void> _openWhatsApp(String phoneNumber) async {
    if (phoneNumber.isEmpty) return;
    String cleanNumber = phoneNumber.replaceAll(RegExp(r'[^0-9]'), '');
    final Uri whatsappUrl = Uri.parse("https://wa.me/$cleanNumber");
    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    }
  }

  // --- LOGIQUE DE DONNÉES ---

  void _refreshClients() async {
    try {
      final data = _searchQuery.isEmpty
          ? await _clientService.fetchAll()
          : await _clientService.search(_searchQuery);
      if (mounted) setState(() => _clients = data);
    } catch (e) {
      debugPrint("Erreur : $e");
    }
  }

  // --- COMPOSANT BOUTON D'ACTION ---

  Widget _buildIconButton({required IconData icon, required Color color, required VoidCallback onTap}) {
    return IconButton(
      visualDensity: VisualDensity.compact,
      icon: Icon(icon, color: color, size: 20),
      onPressed: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      constraints: const BoxConstraints(),
    );
  }

  // --- DIALOGUES ---

  void _confirmDelete(Client client) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("Supprimer"),
        content: Text("Supprimer ${client.name} ?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Non")),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              if (await _clientService.delete(client.id)) _refreshClients();
            },
            child: const Text("Oui", style: TextStyle(color: Colors.red)),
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
      builder: (ctx) => AlertDialog(
        title: Text(client == null ? "Nouveau" : "Modifier"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: "Nom")),
            TextField(controller: phoneCtrl, decoration: const InputDecoration(labelText: "Téléphone"), keyboardType: TextInputType.phone),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Annuler")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryGreen),
            onPressed: () async {
              if (nameCtrl.text.isEmpty) return;
              await _clientService.save(Client(
                id: client?.id ?? DateTime.now().millisecondsSinceEpoch.toString(),
                name: nameCtrl.text,
                phoneNumber: phoneCtrl.text,
              ));
              if (mounted) { Navigator.pop(ctx); _refreshClients(); }
            },
            child: const Text("OK", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: AppColors.primaryGreen,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(25),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
            child: TextField(
              onChanged: (val) { _searchQuery = val; _refreshClients(); },
              decoration: InputDecoration(
                hintText: "Rechercher...",
                prefixIcon: const Icon(Icons.search, size: 20),
                fillColor: Colors.white,
                filled: true,
                contentPadding: EdgeInsets.zero,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryGreen,
        onPressed: () => showClientForm(),
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: _clients.isEmpty
          ? const Center(child: Text("Liste vide"))
          : ListView.separated(
              itemCount: _clients.length,
              separatorBuilder: (context, index) => const Divider(height: 1, indent: 65, color: Color(0xFFF0F0F0)),
              itemBuilder: (context, index) {
                final client = _clients[index];
                return ListTile(
                  dense: true,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                  leading: CircleAvatar(
                    radius: 18,
                    backgroundColor: AppColors.primaryGreen.withOpacity(0.1),
                    child: Text(
                      client.name.isNotEmpty ? client.name[0].toUpperCase() : "?",
                      style: const TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    client.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  subtitle: Text(
                    client.phoneNumber,
                    style: const TextStyle(fontSize: 11, color: Colors.grey),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      _buildIconButton(
                        icon: Icons.phone_outlined,
                        color: Colors.green,
                        onTap: () => _makePhoneCall(client.phoneNumber),
                      ),
                      _buildIconButton(
                        icon: Icons.chat_bubble_outline, // Alternative propre à WhatsApp
                        color: const Color(0xFF25D366),
                        onTap: () => _openWhatsApp(client.phoneNumber),
                      ),
                      _buildIconButton(
                        icon: Icons.edit_outlined,
                        color: Colors.blue,
                        onTap: () => showClientForm(client: client),
                      ),
                      _buildIconButton(
                        icon: Icons.delete_outline,
                        color: Colors.red,
                        onTap: () => _confirmDelete(client),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}