import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../services/security_service.dart';

class ScanAuthView extends StatefulWidget {
  const ScanAuthView({super.key});

  @override
  State<ScanAuthView> createState() => _ScanAuthViewState();
}

class _ScanAuthViewState extends State<ScanAuthView> {
  bool isScanning = true;

  // --- LOGIQUE DE VÉRIFICATION ---
  Future<void> _verifierCode(String code) async {
    setState(() => isScanning = false);

    try {
      // Le format attendu : Numéro|Montant|UserKey|Signature
      final parts = code.split('|');
      if (parts.length != 4) throw Exception("Format de QR Code invalide");

      final String numero = parts[0];
      final String montant = parts[1];
      final String keyRecue = parts[2];
      final String signatureRecue = parts[3];

      // 1. Récupérer ma propre clé locale
      final String maCleLocale = await SecurityService.getOrCreateUserKey();

      // 2. Recalculer la signature avec les données reçues
      // Note: On utilise le même "salt" que dans le PdfService
      const String salt = "TAURUS_PRO_SECURE_2026";
      final bytes = utf8.encode("$numero|$montant" + keyRecue + salt);
      final String signatureCalculee =
          sha256.convert(bytes).toString().substring(0, 16);

      // 3. Comparaison
      if (signatureRecue == signatureCalculee) {
        bool estMaFacture = (keyRecue == maCleLocale);
        _afficherResultat(
          success: true,
          titre: estMaFacture
              ? "Authenticité Confirmée"
              : "Facture Externe Valide",
          message: "Facture N° $numero\nMontant: $montant FCFA\n\n" +
              (estMaFacture
                  ? "Ce document a été généré sur cet appareil."
                  : "Document valide provenant d'un autre terminal Taurus."),
          color: estMaFacture ? Colors.green : Colors.blue,
        );
      } else {
        _afficherResultat(
          success: false,
          titre: "ALERTE : Document Non Valide",
          message:
              "La signature numérique ne correspond pas aux données. Ce document a peut-être été modifié manuellement.",
          color: Colors.red,
        );
      }
    } catch (e) {
      _afficherResultat(
        success: false,
        titre: "Erreur de Lecture",
        message:
            "Ce QR Code n'est pas un format reconnu par Taurus Pro Format.",
        color: Colors.orange,
      );
    }
  }

  void _afficherResultat(
      {required bool success,
      required String titre,
      required String message,
      required Color color}) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(success ? Icons.check_circle : Icons.warning,
                color: color, size: 60),
            const SizedBox(height: 16),
            Text(titre,
                style: TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 10),
            Text(message,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14)),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                setState(() => isScanning = true);
              },
              style: ElevatedButton.styleFrom(backgroundColor: color),
              child: const Text("Scanner à nouveau",
                  style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        if (isScanning)
          MobileScanner(
            onDetect: (capture) {
              final List<Barcode> barcodes = capture.barcodes;
              for (final barcode in barcodes) {
                if (barcode.rawValue != null) {
                  _verifierCode(barcode.rawValue!);
                  break;
                }
              }
            },
          ),

        // Overlay de scan amélioré
        Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.white, width: 2),
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              const SizedBox(height: 20),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: Colors.black54,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "Alignez le QR Code dans le cadre",
                  style: TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
