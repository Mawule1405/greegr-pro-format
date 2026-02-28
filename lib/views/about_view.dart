import 'package:flutter/material.dart';
import 'package:taurus_pro_format/themes/app_colors.dart';
import 'package:taurus_pro_format/views/developer.view.dart';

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
        elevation: 0,
      ),
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
        child: Column(
          children: [
            // --- LOGO & TITRE ---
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
            const SizedBox(height: 25),

            // --- SECTION 1 : HISTOIRE & ÉVOLUTION ---
            _buildSectionTitle("HISTOIRE & ÉVOLUTION"),
            const SizedBox(height: 15),
            Text(
              "À l'origine, cette application a été conçue comme une solution propriétaire exclusive pour le compte de GEEGR (Groupe d'Expertise en Électricité Générale et Rebobinage). Elle visait à digitaliser la gestion technique de leurs interventions.",
              textAlign: TextAlign.justify,
              style: TextStyle(
                  fontSize: 14, color: grey.withOpacity(0.9), height: 1.5),
            ),
            const SizedBox(height: 10),
            Text(
              "Face à son efficacité, l'outil a été entièrement retravaillé et optimisé pour devenir une application tout public. Aujourd'hui, TProFormat offre à tout professionnel une plateforme robuste pour transformer des prestations de services en documents formels et élégants.",
              textAlign: TextAlign.justify,
              style: TextStyle(
                  fontSize: 14, color: grey.withOpacity(0.9), height: 1.5),
            ),

            const Divider(height: 50, thickness: 1),

            // --- SECTION 2 : FONCTIONNEMENT DÉTAILLÉ ---
            _buildSectionTitle("FONCTIONNEMENT DE L'APPLICATION"),
            const SizedBox(height: 15),
            _buildStepInfo(
                Icons.person_add_alt_1_outlined,
                "1. Gestion des Tiers",
                "Enregistrez vos clients une seule fois. L'application mémorise les coordonnées pour automatiser vos futures factures."),
            _buildStepInfo(
                Icons.inventory_2_outlined,
                "2. Catalogue d'Articles",
                "Créez votre base de produits ou services avec leurs prix unitaires. La sélection lors de la facturation devient instantanée."),
            _buildStepInfo(
                Icons.calculate_outlined,
                "3. Génération Intelligente",
                "Composez votre facture en quelques clics. TProFormat calcule automatiquement les totaux, remises et taxes en temps réel."),
            _buildStepInfo(
                Icons.picture_as_pdf_outlined,
                "4. Export Professionnel",
                "Transformez vos saisies en un document PDF formaté, prêt à être partagé via WhatsApp ou Email avec une mise en page soignée."),

            _buildStepInfo(Icons.security_outlined, "5. Contrôle d'Intégrité",
                "Chaque facture possède un QR Code unique incluant une signature numérique. Scannez-le pour vérifier que les montants et numéros n'ont pas été modifiés après la génération du PDF."),

            const Divider(height: 50, thickness: 1),

            // --- SECTION 3 : SÉCURITÉ ---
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
                      "Vos données sont stockées exclusivement sur votre appareil."),
                  const SizedBox(height: 12),
                  _buildDataInfoItem(Icons.cloud_off_rounded, "Mode Hors-ligne",
                      "Fonctionne sans connexion internet pour une totale autonomie."),
                  const SizedBox(height: 12),
                  _buildDataInfoItem(Icons.security_rounded, "Confidentialité",
                      "Aucun transfert de données personnelles vers des serveurs tiers."),
                ],
              ),
            ),

            // Dans AboutView.dart, remplace la section développeur par :

            const Divider(height: 60),

            _buildSectionTitle("L'INGÉNIEUR DERRIÈRE L'OUTIL"),
            const SizedBox(height: 15),
            Container(
              decoration: BoxDecoration(
                color: AppColors.primaryGreen.withOpacity(0.05),
                borderRadius: BorderRadius.circular(20),
              ),
              child: ListTile(
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: const CircleAvatar(
                  backgroundColor: AppColors.primaryGreen,
                  child: Icon(Icons.bolt, color: Colors.white),
                ),
                title: const Text("Mawulé HELOU",
                    style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text("Ingénieur Informatique & IA"),
                trailing: const Icon(Icons.arrow_forward_ios, size: 14),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                        builder: (context) => const DeveloperView()),
                  );
                },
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

  // Helper pour les étapes de fonctionnement
  Widget _buildStepInfo(IconData icon, String title, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primaryGreen, size: 22),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 14)),
                const SizedBox(height: 4),
                Text(text,
                    style: const TextStyle(
                        fontSize: 13, color: Colors.black87, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Helpers existants (titre de section, badges, etc.)
  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
            color: Colors.grey),
      ),
    );
  }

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
      children: [
        Icon(icon, size: 18, color: AppColors.primaryGreen),
        const SizedBox(width: 10),
        Text(text,
            style: const TextStyle(
                color: AppColors.textDark,
                fontWeight: FontWeight.w500,
                fontSize: 14)),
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
