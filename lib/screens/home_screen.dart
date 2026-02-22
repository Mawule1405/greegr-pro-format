import 'package:flutter/material.dart';
import 'package:geegr_pro_format/services/facture_service.dart';
import 'package:geegr_pro_format/views/about_view.dart';
import 'package:geegr_pro_format/views/article_view.dart';
import 'package:geegr_pro_format/views/client_view.dart';
import 'package:geegr_pro_format/views/facture_view.dart';
import 'package:geegr_pro_format/views/facture_detail_view.dart';
import 'package:geegr_pro_format/models/facture.dart';

// Couleurs GEEGR
const Color geegrGold = Color(0xFFE2B04E);
const Color geegrGrey = Color(0xFF6F767D);

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final FactureService _factureService = FactureService();

  // Clés globales pour piloter les formulaires enfants
  final GlobalKey<ClientViewState> _clientKey = GlobalKey<ClientViewState>();
  final GlobalKey<ArticleViewState> _articleKey = GlobalKey<ArticleViewState>();

  // Liste des titres
  final List<String> _titles = ['Factures', 'Clients', 'Articles', 'À Propos'];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: geegrGold,
        centerTitle: false,
        elevation: 2,
      ),

      // Utilisation d'un FutureBuilder pour charger les factures dynamiquement
      body: Container(
        color: Colors.white,
        child: _buildCurrentPage(),
      ),

      floatingActionButton: _buildDynamicFAB(),

      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: geegrGrey,
        currentIndex: _selectedIndex,
        selectedItemColor: geegrGold,
        unselectedItemColor: Colors.white70,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.description), label: 'Factures'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Clients'),
          BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2), label: 'Articles'),
          BottomNavigationBarItem(icon: Icon(Icons.info), label: 'À propos'),
        ],
      ),
    );
  }

  // Gère l'affichage des pages en fonction de l'index
  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 0:
        return FutureBuilder<List<Facture>>(
          future: _factureService.fetchAll(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: CircularProgressIndicator(color: geegrGold));
            }
            return FactureView(
                factures: snapshot.data ?? [], activeColor: geegrGold);
          },
        );
      case 1:
        return ClientView(key: _clientKey);
      case 2:
        return ArticleView(key: _articleKey);
      case 3:
        return const AboutView();
      default:
        return const SizedBox();
    }
  }

  // --- LOGIQUE DU BOUTON FLOTTANT ---
  Widget? _buildDynamicFAB() {
    if (_selectedIndex == 3) return null;

    String label = "";
    IconData icon = Icons.add;

    switch (_selectedIndex) {
      case 0:
        label = "Nouvelle Facture";
        icon = Icons.post_add;
        break;
      case 1:
        label = "Nouveau Client";
        icon = Icons.person_add;
        break;
      case 2:
        label = "Ajouter Article";
        icon = Icons.add_business;
        break;
    }

    return FloatingActionButton.extended(
      onPressed: () {
        if (_selectedIndex == 0) {
          // Utilise le générateur de numéro du service
          final nouvelleFacture = Facture(
            id: DateTime.now().millisecondsSinceEpoch.toString(),
            number: _factureService.generateInvoiceNumber(),
            title: "Nouvelle Facture",
            date: DateTime.now(),
            totalAchat: 0,
            mainDoeuvre: 0,
            clientId: "",
          );

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => FactureDetailView(facture: nouvelleFacture),
            ),
          ).then((_) => setState(() {})); // Rafraîchit la liste au retour
        } else if (_selectedIndex == 1) {
          _clientKey.currentState?.showClientForm();
        } else if (_selectedIndex == 2) {
          _articleKey.currentState?.showArticleForm();
        }
      },
      label: Text(label,
          style: const TextStyle(
              color: Colors.white, fontWeight: FontWeight.bold)),
      icon: Icon(icon, color: Colors.white),
      backgroundColor: geegrGold,
    );
  }
}
