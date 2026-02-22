import 'package:flutter/material.dart';

class AboutView extends StatelessWidget {
  const AboutView({super.key});

  @override
  Widget build(BuildContext context) {
    const Color gold = Color(0xFFE2B04E);
    const Color grey = Color(0xFF6F767D);
    const Color greenTaurus = Color(0xFF008060); // Couleur du fond de ton logo

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 30),
      child: Column(
        children: [
          // --- LOGO APPLICATION ---
          // Remplacer Icons.bolt par ton fichier logo si disponible
          Image.asset('assets/images/logo.png', height: 100,
              errorBuilder: (context, error, stackTrace) {
            return const Icon(Icons.bolt, size: 80, color: gold);
          }),
          const SizedBox(height: 15),
          const Text(
            "GEEGR Pro Format",
            style: TextStyle(
                fontSize: 26, fontWeight: FontWeight.bold, color: grey),
          ),
          const Text("Version 1.0.0", style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 20),
          const Text(
            "Solution professionnelle de gestion de facturation pour le Groupe d'Expertise en Électricité Générale et Rebobinage.",
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 15, height: 1.4, color: grey),
          ),

          const Divider(height: 60, thickness: 1),

          // --- SECTION DÉVELOPPEUR (TAURUS) ---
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
              border: Border.all(color: gold.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                // TON LOGO TAURUS
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.asset(
                    'assets/images/taurus_logo.png',
                    height: 80,
                    errorBuilder: (context, error, stackTrace) =>
                        const CircleAvatar(
                            backgroundColor: greenTaurus,
                            child: Icon(Icons.person, color: Colors.white)),
                  ),
                ),
                const SizedBox(height: 15),
                const Text("DÉVELOPPEUR",
                    style: TextStyle(
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                        color: gold,
                        fontSize: 12)),
                const SizedBox(height: 8),
                const Text("HELOU Komlan Mawulé",
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: grey)),
                const Text("Ingénieur de Conception en Informatique (IAI)",
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 14,
                        fontStyle: FontStyle.italic,
                        color: grey)),

                const SizedBox(height: 20),

                // --- RÉSUMÉ DU PROFIL (Issu du CV) ---
                const Text(
                  "Spécialiste en solutions IA innovantes et développement full-stack. "
                  "Expert en intégration d'IA (NLP, Vision) et architectures microservices.",
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, height: 1.5),
                ),

                const SizedBox(height: 20),

                // --- BADGES COMPÉTENCES ---
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildTechBadge("Flutter/Dart"),
                    _buildTechBadge("Spring Boot"),
                    _buildTechBadge("FastAPI"),
                    _buildTechBadge("AI & NLP"),
                    _buildTechBadge("Angular"),
                  ],
                ),

                const SizedBox(height: 25),

                // --- CONTACT ---
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.email_outlined, size: 18, color: gold),
                    SizedBox(width: 8),
                    Text("helkmawule@gmail.com",
                        style: TextStyle(
                            color: grey, fontWeight: FontWeight.w500)),
                  ],
                ),
                const SizedBox(height: 10),
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.phone_android, size: 18, color: gold),
                    SizedBox(width: 8),
                    Text("(+241) 074 63 04 73",
                        style: TextStyle(
                            color: grey, fontWeight: FontWeight.w500)),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),
          const Text("© 2026 TAURUS - The human behind the machine",
              style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w300)),
        ],
      ),
    );
  }

  Widget _buildTechBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF6F767D).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Color(0xFF6F767D))),
    );
  }
}
