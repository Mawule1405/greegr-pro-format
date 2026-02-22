import 'package:flutter/material.dart';
import 'package:taurus_pro_format/themes/app_colors.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    final Color gold = AppColors.primaryGreen;
    final Color grey = AppColors.textDark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("À Propos", style: TextStyle(color: Colors.white)),
        backgroundColor: AppColors.primaryGreen,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      backgroundColor: AppColors.background,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
        child: Column(
          children: [
            // --- LOGO APPLICATION ---
            Image.asset('assets/images/logo.png', height: 100,
                errorBuilder: (context, error, stackTrace) {
              return Icon(Icons.bolt, size: 80, color: gold);
            }),
            const SizedBox(height: 15),
            Text(
              "TProFormat",
              style: TextStyle(
                  fontSize: 28, fontWeight: FontWeight.bold, color: grey),
            ),
            const Text("Version 1.0.0", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 20),
            Text(
              "La solution universelle pour transformer vos interventions techniques en documents professionnels.",
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: 15, height: 1.4, color: grey.withOpacity(0.8)),
            ),

            const Divider(height: 50, thickness: 1),

            // --- NOUVELLE SECTION : GESTION DES DONNÉES ---
            _buildSectionTitle("SÉCURITÉ & CONFIDENTIALITÉ"),
            const SizedBox(height: 15),
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: gold.withOpacity(0.05),
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: gold.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  _buildDataInfoItem(Icons.storage_rounded, "Stockage Local",
                      "Vos données (clients, articles, factures) sont stockées exclusivement sur votre appareil."),
                  const SizedBox(height: 12),
                  _buildDataInfoItem(Icons.cloud_off_rounded, "Mode Hors-ligne",
                      "L'application ne nécessite aucune connexion internet pour fonctionner."),
                  const SizedBox(height: 12),
                  _buildDataInfoItem(Icons.security_rounded, "Confidentialité",
                      "Aucune donnée personnelle n'est collectée ou transférée vers des serveurs tiers."),
                ],
              ),
            ),

            const SizedBox(height: 40),

            // --- SECTION DÉVELOPPEUR ---
            _buildSectionTitle("CONCEPTEUR"),
            const SizedBox(height: 15),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      spreadRadius: 2)
                ],
                border: Border.all(color: gold.withOpacity(0.1)),
              ),
              child: Column(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.asset(
                      'assets/images/taurus_logo.png',
                      height: 80,
                      errorBuilder: (context, error, stackTrace) =>
                          const CircleAvatar(
                              radius: 30,
                              backgroundColor: AppColors.primaryGreen,
                              child: Icon(Icons.person, color: Colors.white)),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text("CONCEPTION & DÉVELOPPEMENT",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                          color: gold,
                          fontSize: 11)),
                  const SizedBox(height: 8),
                  Text("HELOU Komlan Mawulé",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                          color: grey)),
                  const Text("Ingénieur de Conception (IAI)",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          fontSize: 14,
                          fontStyle: FontStyle.italic,
                          color: Colors.grey)),
                  const SizedBox(height: 20),
                  const Text(
                    "Expert en solutions digitales innovantes et intégration d'IA pour les professionnels de l'industrie.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 13, height: 1.5),
                  ),
                  const SizedBox(height: 20),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildTechBadge("Flutter"),
                      _buildTechBadge("SQLite / LocalDB"),
                      _buildTechBadge("Cloud Architecture"),
                      _buildTechBadge("AI Solutions"),
                    ],
                  ),
                  const SizedBox(height: 25),
                  _buildContactItem(
                      Icons.email_outlined, "helkmawule@gmail.com"),
                  const SizedBox(height: 12),
                  _buildContactItem(Icons.phone_android, "(+241) 074 63 04 73"),
                ],
              ),
            ),

            const SizedBox(height: 40),
            const Text("© 2026 TAURUS PRO FORMAT",
                style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.bold)),
            const Text("The human behind the machine",
                style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey,
                    fontStyle: FontStyle.italic)),
          ],
        ),
      ),
    );
  }

  // Helper pour les titres de section
  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.5,
          color: Colors.grey),
    );
  }

  // Helper pour les items de gestion de données
  Widget _buildDataInfoItem(IconData icon, String title, String desc) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppColors.primaryGreen, size: 20),
        const SizedBox(width: 15),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 14)),
              Text(desc,
                  style: const TextStyle(fontSize: 12, color: Colors.black54)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactItem(IconData icon, String text) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 18, color: AppColors.primaryGreen),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            text,
            style: const TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.w500,
                fontSize: 14),
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildTechBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.primaryGreen.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: AppColors.primaryGreen)),
    );
  }
}
