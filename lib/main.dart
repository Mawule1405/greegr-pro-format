import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:taurus_pro_format/themes/app_colors.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:taurus_pro_format/screens/home_screen.dart';
import 'package:taurus_pro_format/services/company_service.dart';
import 'package:taurus_pro_format/models/company.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (!kIsWeb && (Platform.isWindows || Platform.isLinux)) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  runApp(MaterialApp(
    debugShowCheckedModeBanner: false,
    theme: ThemeData(
      primaryColor: AppColors.primaryGreen,
      scaffoldBackgroundColor: AppColors.background,
    ),
    home: const GeegrSplashScreen(),
  ));
}

class GeegrSplashScreen extends StatefulWidget {
  const GeegrSplashScreen({super.key});

  @override
  State<GeegrSplashScreen> createState() => _GeegrSplashScreenState();
}

class _GeegrSplashScreenState extends State<GeegrSplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _logoScale;
  late Animation<double> _logoOpacity;
  late Animation<double> _bgRotation;
  final CompanyService _companyService = CompanyService();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000), // Animation plus douce
    );

    _bgRotation = Tween<double>(begin: 0.0, end: 1.5).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOutQuart),
    );

    _logoScale = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.3, 0.8, curve: Curves.easeOutBack)),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.2, 0.6, curve: Curves.easeIn)),
    );

    _controller.forward();

    _controller.addStatusListener((status) async {
      if (status == AnimationStatus.completed) {
        final Company? company = await _companyService.getCompanyProfile();
        if (company == null || company.name.isEmpty) {
          _showSetupAlert();
        } else {
          _navigateToHome();
        }
      }
    });
  }

  void _navigateToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, animation, secondaryAnimation) =>
            const HomeScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
        transitionDuration: const Duration(milliseconds: 800),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            alignment:
                Alignment.center, // Aligne les enfants au centre du Stack
            children: [
              // 1. Cercle décoratif rotatif en arrière-plan
              Positioned(
                top: -size.height * 0.1,
                right: -size.width * 0.3,
                child: Transform.rotate(
                  angle: _bgRotation.value,
                  child: Container(
                    width: size.width * 1.2,
                    height: size.height * 0.6,
                    decoration: BoxDecoration(
                      color: AppColors.primaryGreen
                          .withOpacity(0.08), // Plus subtil
                      borderRadius: BorderRadius.circular(size.width),
                    ),
                  ),
                ),
              ),

              // 2. Logo et Texte (CENTRE)
              SizedBox.expand(
                // Force l'enfant à prendre tout l'écran pour le centrage
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Opacity(
                      opacity: _logoOpacity.value,
                      child: Transform.scale(
                        scale: _logoScale.value,
                        child: Container(
                          padding: const EdgeInsets.all(15),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.primaryGreen.withOpacity(0.2),
                                blurRadius: 40,
                                spreadRadius: 2,
                              )
                            ],
                          ),
                          child: ClipOval(
                            child: Image.asset(
                              'assets/images/logo.png',
                              width: 140,
                              height: 140,
                              fit: BoxFit.cover,
                              errorBuilder: (context, e, s) => const Icon(
                                  Icons.bolt,
                                  size: 80,
                                  color: AppColors.primaryGreen),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 35),
                    Opacity(
                      opacity: _logoOpacity.value,
                      child: Column(
                        children: [
                          const Text(
                            "TAURUS",
                            style: TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 6,
                              color: AppColors.textDark,
                            ),
                          ),
                          const SizedBox(height: 8),
                          // Barre d'accentuation animée
                          Container(
                            height: 3,
                            width: 60 * _logoOpacity.value,
                            decoration: BoxDecoration(
                              color: AppColors.primaryGreen,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 15),
                          const Text(
                            "PRO FORMAT",
                            style: TextStyle(
                              fontSize: 14,
                              letterSpacing: 4,
                              fontWeight: FontWeight.w300,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showSetupAlert() {
    showModalBottomSheet(
      context: context,
      isDismissible: false,
      enableDrag: false,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.info_outline, color: Colors.orange, size: 50),
            const SizedBox(height: 20),
            const Text("Bienvenue sur Taurus !",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            const Text(
              "Avant de commencer, complétez votre profil entreprise pour que vos factures soient valides.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _navigateToHome(),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryGreen,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text("DÉMARRER",
                    style: TextStyle(
                        color: Colors.white, fontWeight: FontWeight.bold)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
