import 'package:flutter/material.dart';
import 'package:taurus_pro_format/services/facture_service.dart';
import 'package:taurus_pro_format/themes/app_colors.dart';
import 'package:taurus_pro_format/views/about_view.dart';
import 'package:taurus_pro_format/views/article_view.dart';
import 'package:taurus_pro_format/views/client_view.dart';
import 'package:taurus_pro_format/views/dashboard_view.dart';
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

  final List<String> _titles = [
    'Mes Factures',
    'Répertoire Clients',
    'Articles & Services',
    'Mon Profil',
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (_selectedIndex != 0) {
          setState(() => _selectedIndex = 0);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            _titles[_selectedIndex],
            style: const TextStyle(
              color: AppColors.textDark,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.1,
            ),
          ),
          automaticallyImplyLeading: false,
          backgroundColor: AppColors.background,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.bar_chart_rounded,
                  color: AppColors.primaryGreen, size: 28),
              tooltip: "Tableau de Bord",
              onPressed: () {
                Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const DashboardView()));
              },
            ),
            PopupMenuButton<int>(
              icon: const Icon(Icons.more_vert, color: AppColors.primaryGreen),
              onSelected: (value) {
                switch (value) {
                  case 0:
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const ScanAuthView()));
                    break;
                  case 1:
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const DeveloperView()));
                    break;
                  case 2:
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) => const AboutView()));
                    break;
                }
              },
              itemBuilder: (context) => [
                _buildPopupItem(
                    0, Icons.qr_code_scanner, "Scanner une facture"),
                _buildPopupItem(1, Icons.code, "Concepteur"),
                _buildPopupItem(2, Icons.info_outline, "À propos"),
              ],
            ),
          ],
        ),
        body: Container(
          color: AppColors.background,
          child: _buildCurrentPage(),
        ),

        // BOUTON CENTRAL PERSISTANT
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: FloatingActionButton(
          onPressed: _createNewFacture,
          backgroundColor: AppColors.primaryGreen,
          elevation: 4,
          child: const Icon(Icons.add, size: 32, color: Colors.white),
        ),

        bottomNavigationBar: BottomAppBar(
          shape: const CircularNotchedRectangle(),
          notchMargin: 6.0,
          color: AppColors.surface,
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height:
                70, // Légèrement augmenté pour ton système d'options actives
            child: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              backgroundColor: AppColors.background,
              currentIndex: _selectedIndex,
              selectedItemColor: AppColors.primaryGreen,
              unselectedItemColor: AppColors.textDark.withOpacity(0.5),
              elevation: 0,
              onTap: (index) => setState(() => _selectedIndex = index),
              selectedFontSize: 10,
              unselectedFontSize: 10,
              items: [
                _buildNavItem(Icons.description_outlined, 'Factures'),
                _buildNavItem(Icons.people_outline, 'Clients'),
                _buildNavItem(Icons.inventory_2_outlined, 'Articles'),
                _buildNavItem(Icons.person_outline, 'Profil'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // --- Helpers ---

  PopupMenuItem<int> _buildPopupItem(int value, IconData icon, String text) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryGreen, size: 22),
          const SizedBox(width: 12),
          Text(text,
              style:
                  const TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  // TON SYSTÈME D'OPTION ACTIVE (RESTAURÉ ET OPTIMISÉ)
  BottomNavigationBarItem _buildNavItem(IconData icon, String label) {
    return BottomNavigationBarItem(
      label: label,
      icon: Padding(
        padding: const EdgeInsets.only(bottom: 4.0),
        child: Icon(icon),
      ),
      activeIcon: Container(
        padding: const EdgeInsets.all(6),
        decoration: const BoxDecoration(
          color: AppColors.primaryGreen,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: Colors.white, size: 18),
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
                  child:
                      CircularProgressIndicator(color: AppColors.primaryGreen));
            }
            return FactureView(
                factures: snapshot.data ?? [],
                activeColor: AppColors.primaryGreen);
          },
        );
      case 1:
        return ClientView(key: _clientKey);
      case 2:
        return ArticleView(key: _articleKey);
      case 3:
        return const ProfileView();
      default:
        return const SizedBox();
    }
  }

  void _createNewFacture() {
    final nouvelleFacture = Facture(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      number: _factureService.generateUniqueNumber(),
      title: "Nouvelle Facture",
      date: DateTime.now(),
      totalAchat: 0,
      mainDoeuvre: 0,
      clientId: "",
    );

    Navigator.push(
      context,
      MaterialPageRoute(
          builder: (context) => FactureDetailView(facture: nouvelleFacture)),
    ).then((_) => setState(() {}));
  }
}
