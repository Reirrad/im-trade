import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:im_trade/screens/login_page.dart';
import 'package:im_trade/screens/main_wrapper.dart';
import 'package:im_trade/services/auth_service.dart';
import 'package:im_trade/theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animationController;
  late final Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 650),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOut,
    );
    _animationController.forward();
    Timer(const Duration(milliseconds: 1500), _openInitialPage);
  }

  Future<void> _openInitialPage() async {
    final canEnterApp = await AuthService.hasAuthorizedSession();
    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => canEnterApp ? const MainWrapper() : const LoginPage(),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppTheme.kpmMaroonDark,
      body: _SplashBody(),
    );
  }
}

class _SplashBody extends StatelessWidget {
  const _SplashBody();

  @override
  Widget build(BuildContext context) {
    // The fade is owned by the stateful parent; this body keeps the full-screen
    // KPMIM-inspired maroon presentation independent from the next route.
    final state = context.findAncestorStateOfType<_SplashScreenState>();
    return FadeTransition(
      opacity: state?._fadeAnimation ?? const AlwaysStoppedAnimation(1),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28),
          child: Column(
            children: [
              const Spacer(),
              Container(
                width: 110,
                height: 102,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33000000),
                      blurRadius: 18,
                      offset: Offset(0, 8),
                    ),
                  ],
                ),
                child: Image.asset(
                  'assets/images/kpm_logo.png',
                  fit: BoxFit.contain,
                  semanticLabel: 'Kolej Profesional MARA logo',
                ),
              ),
              const SizedBox(height: 24),
              const Text(
                'IM Trade',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.8,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Student Marketplace · KPM Indera Mahkota',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Color(0xFFEAD9DD),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _AccentLine(color: AppTheme.kpmRed),
                  const SizedBox(width: 7),
                  _AccentLine(color: AppTheme.kpmGold),
                  const SizedBox(width: 7),
                  _AccentLine(color: AppTheme.kpmBlue),
                ],
              ),
              const Spacer(),
              const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2.2,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Loading your workspace',
                style: TextStyle(color: Color(0xFFEAD9DD), fontSize: 12),
              ),
              const SizedBox(height: 34),
            ],
          ),
        ),
      ),
    );
  }
}

class _AccentLine extends StatelessWidget {
  const _AccentLine({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 32,
      height: 4,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(99),
      ),
    );
  }
}
