import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:geegr_pro_format/screens/home_screen.dart';

// Couleurs extraites de ton logo
const Color geegrGold = Color(0xFFE2B04E);
const Color geegrGrey = Color(0xFF6F767D);

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialise SQLite pour Windows (et Linux/macOS)
  if (!kIsWeb) {
    if (Platform.isWindows || Platform.isLinux) {
      sqfliteFfiInit();
      databaseFactory = databaseFactoryFfi;
    }
  }

  runApp(const MaterialApp(
      debugShowCheckedModeBanner: false, home: GeegrSplashScreen()));
}

class GeegrSplashScreen extends StatefulWidget {
  const GeegrSplashScreen({super.key});

  @override
  State<GeegrSplashScreen> createState() => _GeegrSplashScreenState();
}

class _GeegrSplashScreenState extends State<GeegrSplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _slideAnimation;
  late Animation<double> _logoScale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Animation des deux blocs qui se rejoignent
    _slideAnimation = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.0, 0.7, curve: Curves.easeOut)),
    );

    // Animation du logo qui surgit
    _logoScale = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.6, 1.0, curve: Curves.elasticOut)),
    );

    _controller.forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // Navigue vers l'écran principal après l'animation
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Stack(
            children: [
              // Partie Haut-Droit (Grise)
              Transform.translate(
                offset: Offset(
                    0,
                    -MediaQuery.of(context).size.height *
                        _slideAnimation.value),
                child: ClipPath(
                  clipper: TopDiagonalClipper(),
                  child: Container(color: geegrGrey),
                ),
              ),
              // Partie Bas-Gauche (Jaune)
              Transform.translate(
                offset: Offset(0,
                    MediaQuery.of(context).size.height * _slideAnimation.value),
                child: ClipPath(
                  clipper: BottomDiagonalClipper(),
                  child: Container(color: geegrGold),
                ),
              ),
              // Logo qui surgit du milieu

              Center(
                child: Transform.scale(
                  scale: _logoScale.value,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.2),
                              blurRadius: 10,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: ClipOval(
                          child: Container(
                            color: Colors
                                .white, // Fond blanc au cas où le logo est transparent
                            child: Image.asset(
                              'assets/images/logo.png',
                              width: 200,
                              height: 200,
                              fit: BoxFit
                                  .cover, // "cover" assure que l'image remplit bien le cercle
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

// Clippers pour la diagonale
class TopDiagonalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(size.width, 0);
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

class BottomDiagonalClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}
