import 'package:google_fonts/google_fonts.dart';
import 'package:flutter/material.dart';
import 'login.dart';
import 'services/api_service.dart';
import 'storefront.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _continue();
  }

  Future<void> _continue() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    final user = await ApiService.instance.restoreSession();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) =>
            user == null ? const LoginPage() : StorefrontPage(user: user),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Background gambar
          Image.asset('assets/img/splashScreen.jpg', fit: BoxFit.cover),

          // Lapisan transparan
          Container(color: Colors.black.withValues(alpha: 0.15)),

          // Konten splash screen
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Spacer(flex: 5),

              // Nama aplikasi
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(top: 550),
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Text(
                  'BOTANIQUÉ',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.bricolageGrotesque(
                    fontSize: 50,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    shadows: [
                      Shadow(
                        color: Colors.black.withValues(alpha: 0.8),
                        blurRadius: 15,
                        offset: Offset(2, 4),
                      ),
                    ],
                  ),
                ),
              ),

              SizedBox(height: 8),

              // Tagline
              Text(
                'Grow With Nature.',
                style: GoogleFonts.googleSans(
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),

              const Spacer(flex: 4),

              // Loading indicator
              Padding(
                padding: const EdgeInsets.only(bottom: 45),
                child: SizedBox(
                  width: 90,
                  child: LinearProgressIndicator(
                    value: 0.6,
                    minHeight: 4,
                    borderRadius: BorderRadius.circular(10),
                    backgroundColor: Colors.white24,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFFD4F54A),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
