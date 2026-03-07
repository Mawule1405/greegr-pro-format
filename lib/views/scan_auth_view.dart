import 'dart:io';
import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:permission_handler/permission_handler.dart';
import 'dart:convert';
import 'package:crypto/crypto.dart';
import '../services/security_service.dart';

class ScanAuthView extends StatefulWidget {
  const ScanAuthView({super.key});

  @override
  State<ScanAuthView> createState() => _ScanAuthViewState();
}

class _ScanAuthViewState extends State<ScanAuthView> with WidgetsBindingObserver {
  bool isScanning = false;
  bool _hasCameraPermission = false;
  // Ajout d'un flag pour éviter les boucles de setState
  bool _isCheckingStatus = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissionStatus();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // TRÈS IMPORTANT : Détecte le retour de l'utilisateur après qu'il soit allé dans les réglages
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermissionStatus();
    }
  }

  Future<void> _checkPermissionStatus() async {
    if (_isCheckingStatus) return;
    _isCheckingStatus = true;

    final status = await Permission.camera.status;
    
    if (mounted) {
      setState(() {
        _hasCameraPermission = status.isGranted;
        isScanning = status.isGranted;
        _isCheckingStatus = false;
      });
    }
  }

  Future<void> _requestPermission() async {
    // 1. On vérifie d'abord l'état actuel
    var status = await Permission.camera.status;

    // 2. Si c'est déjà bloqué définitivement, on n'essaie même pas de demander, 
    // on envoie direct aux réglages.
    if (status.isPermanentlyDenied) {
      await openAppSettings();
      return;
    }

    // 3. Sinon, on demande normalement
    status = await Permission.camera.request();

    if (status.isGranted) {
      setState(() {
        _hasCameraPermission = true;
        isScanning = true;
      });
    } else if (status.isPermanentlyDenied) {
      // Cas où il vient de cliquer sur "Ne plus demander"
      await openAppSettings();
    }
  }

  // --- LOGIQUE DE VÉRIFICATION DU CODE (Inchangée) ---
  Future<void> _verifierCode(String code) async {
    setState(() => isScanning = false);
    try {
      final parts = code.split('|');
      if (parts.length != 4) throw Exception("Format invalide");

      final String numero = parts[0];
      final String montant = parts[1];
      final String keyRecue = parts[2];
      final String signatureRecue = parts[3];

      final String maCleLocale = await SecurityService.getOrCreateUserKey();
      const String salt = "TAURUS_PRO_SECURE_2026";
      final bytes = utf8.encode("$numero|$montant" + keyRecue + salt);
      final String signatureCalculee = sha256.convert(bytes).toString().substring(0, 16);

      if (signatureRecue == signatureCalculee) {
        bool estMaFacture = (keyRecue == maCleLocale);
        _afficherResultat(
          success: true,
          titre: estMaFacture ? "Authenticité Confirmée" : "Facture Externe Valide",
          message: "Facture N° $numero\nMontant: $montant FCFA\n\n" +
              (estMaFacture ? "Générée sur cet appareil." : "Document Taurus valide."),
          color: estMaFacture ? Colors.green : Colors.blue,
        );
      } else {
        throw Exception("Signature invalide");
      }
    } catch (e) {
      _afficherResultat(
        success: false,
        titre: "Erreur",
        message: "QR Code non reconnu ou modifié.",
        color: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Si pas de permission, on affiche une vue explicative
    if (!_hasCameraPermission) {
      return Scaffold(
        backgroundColor: Colors.black,
        body: _buildPermissionDeniedView(),
      );
    }

    return Scaffold(
      body: Stack(
        children: [
          if (isScanning)
            MobileScanner(
              controller: MobileScannerController(
                facing: CameraFacing.back,
                torchEnabled: false,
              ),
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
          _buildOverlay(),
          // Bouton retour au cas où
          Positioned(
            top: 40,
            left: 20,
            child: CircleAvatar(
              backgroundColor: Colors.black54,
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionDeniedView() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.camera_alt, size: 80, color: Colors.redAccent),
          const SizedBox(height: 24),
          const Text(
            "Caméra bloquée",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
          ),
          const SizedBox(height: 16),
          const Text(
            "Le scan ne peut pas fonctionner sans accès à l'appareil photo.\n\nCliquez sur le bouton ci-dessous puis activez la caméra dans 'Autorisations'.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 32),
          ElevatedButton.icon(
            onPressed: _requestPermission,
            icon: const Icon(Icons.settings),
            label: const Text("OUVRIR LES RÉGLAGES"),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.blue,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOverlay() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 260, height: 260,
            decoration: BoxDecoration(
              border: Border.all(color: Colors.blueAccent, width: 3),
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(30)),
            child: const Text("Scannez le QR Code Taurus", style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500)),
          ),
        ],
      ),
    );
  }

  void _afficherResultat({required bool success, required String titre, required String message, required Color color}) {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(25))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(success ? Icons.verified : Icons.error, color: color, size: 70),
            const SizedBox(height: 15),
            Text(titre, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 12),
            Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                  setState(() => isScanning = true);
                },
                style: ElevatedButton.styleFrom(backgroundColor: color, padding: const EdgeInsets.symmetric(vertical: 15)),
                child: const Text("CONTINUER", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}