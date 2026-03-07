import 'package:flutter/material.dart';
import 'package:taurus_pro_format/themes/app_colors.dart';
import 'package:url_launcher/url_launcher.dart'; // Pour ouvrir LinkedIn/GitHub

class DeveloperView extends StatelessWidget {
  const DeveloperView({super.key});

  // Fonction pour ouvrir les liens externes
  Future<void> _launchURL(String url) async {
    final Uri uri = Uri.parse(url);
    if (!await launchUrl(uri)) throw 'Impossible d\'ouvrir $url';
  }

  @override
  Widget build(BuildContext context) {
    
    const Color primary = AppColors.primaryGreen;
    const Color textDark = AppColors.textDark;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Le Concepteur", style: TextStyle(color: Colors.white)),
        backgroundColor: primary,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(25),
        child: Column(
          children: [
            // --- HEADER PRO ---
            Center(
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 55,
                    backgroundColor: primary.withOpacity(0.1),
                    child: const Icon(Icons.psychology_outlined, size: 60, color: AppColors.primaryGreen),
                  ),
                  const SizedBox(height: 20),
                  const Text("HELOU Komlan Mawulé", 
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                  const Text("Ingénieur Informatique & IA", 
                    style: TextStyle(fontSize: 16, color: Colors.grey, fontStyle: FontStyle.italic)),
                ],
              ),
            ),
            const SizedBox(height: 30),

            // --- BIO EXTRAITE DU CV ---
            _buildSectionTitle("PROFIL PROFESSIONNEL"),
            const SizedBox(height: 10),
            const Text(
              "Ingénieur de Conception alliant rigueur analytique et expertise technique. Spécialiste en solutions IA innovantes (RAG, Vision) et développement Full-Stack.",
              textAlign: TextAlign.justify,
              style: TextStyle(height: 1.5),
            ),
            
            const SizedBox(height: 30),

            // --- EXPERTISE TECHNIQUE ---
            _buildSectionTitle("EXPERTISES CLÉS"),
            const SizedBox(height: 15),
            Wrap(
              spacing: 8, runSpacing: 8,
              children: [
                _buildChip("Systèmes RAG & NLP"),
                _buildChip("Computer Vision (YOLO)"),
                _buildChip("Spring Boot / FastAPI"),
                _buildChip("Flutter / Angular"),
                _buildChip("Architecture Microservices"),
              ],
            ),

            const SizedBox(height: 35),

            // --- RÉSEAUX & CONTACT ---
            _buildSectionTitle("CONNECTONS-NOUS"),
            const SizedBox(height: 15),
            _buildLinkCard(
              icon: Icons.link, 
              title: "LinkedIn Profile", 
              subtitle: "Parcours & Réseau",
              onTap: () => _launchURL("https://www.linkedin.com/in/komlan-mawul%C3%A9-helou-276709230/"),
            ),
            const SizedBox(height: 12),
            _buildLinkCard(
              icon: Icons.code_rounded, 
              title: "GitHub Portfolio", 
              subtitle: "Projets Open Source",
              onTap: () => _launchURL("https://github.com/Mawule1405"),
            ),
            const SizedBox(height: 12),
            _buildLinkCard(
              icon: Icons.email_outlined, 
              title: "Email Professionnel", 
              subtitle: "helkmawule@gmail.com",
              onTap: () => _launchURL("mailto:helkmawule@gmail.com"),
            ),

            const SizedBox(height: 40),
            const Text("© 2026 - Conçu avec rigueur au Gabon", 
              style: TextStyle(fontSize: 10, color: Colors.grey)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.grey, letterSpacing: 1.2)),
    );
  }


  Widget _buildChip(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(color: AppColors.primaryGreen.withOpacity(0.1), borderRadius: BorderRadius.circular(10)),
      child: Text(label, style: const TextStyle(color: AppColors.primaryGreen, fontWeight: FontWeight.bold, fontSize: 12)),
    );
  }

  Widget _buildLinkCard({required IconData icon, required String title, required String subtitle, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey[200]!),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.primaryGreen),
            const SizedBox(width: 15),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Text(subtitle, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              ]),
            ),
            const Icon(Icons.open_in_new, size: 16, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}