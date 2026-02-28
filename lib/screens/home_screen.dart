import 'package:flutter/material.dart';
import 'package:taurus_pro_format/services/facture_service.dart';
import 'package:taurus_pro_format/themes/app_colors.dart';
import 'package:taurus_pro_format/views/about_view.dart';
import 'package:taurus_pro_format/views/article_view.dart';
import 'package:taurus_pro_format/views/client_view.dart';
import 'package:taurus_pro_format/views/developer.view.dart';
import 'package:taurus_pro_format/views/facture_view.dart';
import 'package:taurus_pro_format/views/facture_detail_view.dart';
import 'package:taurus_pro_format/views/profile_view.dart';
import 'package:taurus_pro_format/models/facture.dart';
import 'package:taurus_pro_format/views/scan_auth_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final FactureService _factureService = FactureService();

  final GlobalKey<ClientViewState> _clientKey = GlobalKey<ClientViewState>();
  final GlobalKey<ArticleViewState> _articleKey = GlobalKey<ArticleViewState>();

  // On réduit à 4 titres pour la navigation principale
  final List<String> _titles = [
    'Factures',
    'Clients',
    'Articles ou services',
    'Profil Entreprise',
    'Authentification des factures'
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_selectedIndex],
          style: const TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.bold,
            letterSpacing: 1.2,
          ),
        ),
        backgroundColor: AppColors.background,
        centerTitle: false,
        elevation: 0,
        // AJOUT DU MENU "À PROPOS" ICI
        actions: [
          PopupMenuButton<int>(
            icon: const Icon(Icons.more_vert, color: AppColors.primaryGreen),
            onSelected: (value) {
              if (value == 0) {
                // Navigation vers la vue À Propos
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const AboutView()),
                );
              } else if (value == 1) {
                // Navigation directe vers le profil de HELOU Komlan Mawulé [cite: 1]
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (context) => const DeveloperView()),
                );
              }
            },
            itemBuilder: (context) => [
              // Option 1 : À propos de l'application
              const PopupMenuItem(
                value: 0,
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: AppColors.primaryGreen),
                    SizedBox(width: 10),
                    Text("À propos"),
                  ],
                ),
              ),
              // Option 2 : Profil du Développeur
              const PopupMenuItem(
                value: 1,
                child: Row(
                  children: [
                    Icon(Icons.code, color: AppColors.primaryGreen),
                    SizedBox(width: 10),
                    Text("Concepteur"),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Container(
        color: AppColors.background,
        child: _buildCurrentPage(),
      ),
      floatingActionButton: _buildDynamicFAB(),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.surface,
        currentIndex: _selectedIndex,
        selectedItemColor: AppColors.primaryGreen,
        unselectedItemColor: AppColors.textDark.withOpacity(0.6),
        showSelectedLabels: true,
        showUnselectedLabels: true,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        onTap: (index) => setState(() => _selectedIndex = index),
        items: [
          _buildNavItem(Icons.description, 'Factures', 0),
          _buildNavItem(Icons.people, 'Clients', 1),
          _buildNavItem(Icons.inventory_2, 'Articles', 2),
          _buildNavItem(Icons.business_center, 'Profil', 3),
          _buildNavItem(Icons.security_update_outlined, 'Scan', 4)
        ],
      ),
    );
  }

  BottomNavigationBarItem _buildNavItem(
      IconData icon, String label, int index) {
    return BottomNavigationBarItem(
      label: label,
      icon: Icon(icon),
      activeIcon: Container(
        padding: const EdgeInsets.all(8),
        decoration: const BoxDecoration(
          color: AppColors.primaryGreen,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 0:
        return FutureBuilder<List<Facture>>(
          future: _factureService.fetchAll(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(color: AppColors.primaryGreen),
              );
            }
            return FactureView(
              factures: snapshot.data ?? [],
              activeColor: AppColors.primaryGreen,
            );
          },
        );
      case 1:
        return ClientView(key: _clientKey);
      case 2:
        return ArticleView(key: _articleKey);
      case 3:
        return const ProfileView();
      case 4:
        return const ScanAuthView();
      default:
        return const SizedBox();
    }
  }

  Widget? _buildDynamicFAB() {
    // Le FAB n'apparaît plus sur le profil (index 3)
    if (_selectedIndex >= 3) return null;

    String label = "";
    IconData icon = Icons.add;

    switch (_selectedIndex) {
      case 0:
        label = "Facture";
        icon = Icons.post_add;
        break;
      case 1:
        label = "Client";
        icon = Icons.person_add;
        break;
      case 2:
        label = "Article";
        icon = Icons.add_business;
        break;
    }

    return FloatingActionButton.extended(
      onPressed: () {
        if (_selectedIndex == 0) {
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
          ).then((_) => setState(() {}));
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
      backgroundColor: AppColors.primaryGreen,
    );
  }
}
