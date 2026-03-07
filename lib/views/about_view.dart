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
              "NEBI",
              style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: grey,
                  letterSpacing: 2),
            ),
            const Text("Facturez sans effort",
                style: TextStyle(
                    color: AppColors.primaryGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 14)),
            const Text("Version 1.2.0", style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 25),

            // --- SECTION 1 : HISTOIRE & CONCEPT ---
            _buildSectionTitle("CONCEPT & ÉVOLUTION"),
            const SizedBox(height: 15),
            Text(
              "NEBI, acronyme de Next Billing (La facturation de demain), est l'évolution naturelle d'une solution initialement conçue pour le Groupe GEEGR. Notre mission est de simplifier le cycle de facturation des entrepreneurs.",
              textAlign: TextAlign.justify,
              style: TextStyle(
                  fontSize: 14, color: grey.withOpacity(0.9), height: 1.5),
            ),
            const SizedBox(height: 10),
            Text(
              "Passant d'un outil propriétaire à une plateforme universelle, NEBI permet aujourd'hui à tout professionnel de transformer ses prestations en documents officiels, élégants et sécurisés en quelques secondes.",
              textAlign: TextAlign.justify,
              style: TextStyle(
                  fontSize: 14, color: grey.withOpacity(0.9), height: 1.5),
            ),

            const Divider(height: 50, thickness: 1),

            // --- SECTION 2 : FONCTIONNEMENT DÉTAILLÉ ---
            _buildSectionTitle("FONCTIONNALITÉS CLÉS"),
            const SizedBox(height: 15),
            _buildStepInfo(Icons.description_outlined, "PRO FORMA & DÉFINITIVE",
                "Gérez vos devis avec les factures Pro Forma et convertissez-les d'un clic en factures Définitives."),
            _buildStepInfo(Icons.copy_all_outlined, "Duplication Rapide",
                "Gagnez un temps précieux en dupliquant vos factures existantes pour vos clients récurrents. Ne repartez plus jamais de zéro."),
            _buildStepInfo(Icons.calculate_outlined, "Calculs Automatisés",
                "Totaux, écriture en lettre, numérotation : NEBI traite les données en temps réel pour garantir une précision comptable irréprochable."),
            _buildStepInfo(Icons.security_outlined, "QR Code de Sécurité",
                "Chaque PDF généré inclut une signature numérique unique. Scannez le QR Code pour certifier l'authenticité de vos montants."),
            _buildStepInfo(Icons.share_outlined, "Partage Instantané",
                "Exportez vos documents au format PDF professionnel et partagez-les directement via WhatsApp, Email, etc..."),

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
                      "Vos données restent sur votre téléphone. Aucune synchronisation forcée."),
                  const SizedBox(height: 12),
                  _buildDataInfoItem(
                      Icons.cloud_off_rounded,
                      "Autonomie Totale",
                      "L'application fonctionne à 100% sans connexion internet."),
                  const SizedBox(height: 12),
                  _buildDataInfoItem(
                      Icons.no_encryption_gmailerrorred_rounded,
                      "Zéro Transfert",
                      "Nous ne collectons pas vos données clients ni vos chiffres d'affaires."),
                ],
              ),
            ),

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
            const Text("© 2026 NEBI - NEXT BILLING",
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
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
                color: AppColors.primaryGreen.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10)),
            child: Icon(icon, color: AppColors.primaryGreen, size: 22),
          ),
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
}
