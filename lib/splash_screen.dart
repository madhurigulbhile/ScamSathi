import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'auth_service.dart';
import 'login_screen.dart';
import 'main.dart' show HomeScreen, appDark;
import 'onboarding_screen.dart';
/// First screen of the app.
/// - Logged-in user            -> Home
/// - New user (first launch)   -> Onboarding -> Register -> Login
/// - Returning logged-out user -> Login
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const Color _lightPurple = Color(0xFFB79CFF);

  late final AnimationController _progress = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );

  @override
  void initState() {
    super.initState();
    _progress.forward();
    _route();
  }

  Future<Widget> _decide() async {
    try {
      final token = await AuthService.getToken();
      if (token != null && token.isNotEmpty) {
        // Ask the backend if this login is still valid and the user exists.
        // false = expired / deleted account -> back to Login.
        // null  = server not reachable -> keep the user logged in.
        final valid = await AuthService.validateSession();
        if (valid == false) {
          await AuthService.logout();
          return const LoginScreen();
        }
        return const HomeScreen();
      }

      final prefs = await SharedPreferences.getInstance();
      final seen = prefs.getBool(onboardingSeenKey) ?? false;
      return seen ? const LoginScreen() : const OnboardingScreen();
    } catch (_) {
      return const LoginScreen();
    }
  }

  Future<void> _route() async {
    final destination = _decide();
    await Future.delayed(const Duration(milliseconds: 2800));
    final page = await destination;
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (_, _, _) => page,
        transitionsBuilder: (_, anim, _, child) =>
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  void dispose() {
    _progress.dispose();
    super.dispose();
  }

  // Shown when assets/images/splash_hero.png is not added.
  Widget _fallbackHero() {
    return SizedBox(
      width: 190,
      height: 200,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 190,
            height: 190,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.06),
            ),
          ),
          const Icon(Icons.shield_rounded, size: 170, color: Color(0xFF8B66F5)),
          const Icon(Icons.shield_rounded, size: 140, color: Color(0xFF5B2FD6)),
          const Padding(
            padding: EdgeInsets.only(bottom: 6),
            child: Icon(Icons.laptop_mac_rounded, size: 60, color: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF12063A), appDark, Color(0xFF3A1A9E)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // soft decorative circles
              Positioned(
                top: -60,
                right: -50,
                child: Container(
                  width: 200,
                  height: 200,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.05),
                  ),
                ),
              ),
              Positioned(
                bottom: 120,
                left: -70,
                child: Container(
                  width: 220,
                  height: 220,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withValues(alpha: 0.04),
                  ),
                ),
              ),
              Column(
                children: [
                  const Spacer(flex: 3),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.6, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.easeOutBack,
                    builder: (context, t, child) => Opacity(
                      opacity: t.clamp(0.0, 1.0),
                      child: Transform.scale(scale: t, child: child),
                    ),
                    child: Image.asset(
                      'assets/images/splash_hero.png',
                      height: 190,
                      errorBuilder: (_, _, _) => _fallbackHero(),
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(
                          text: 'Scam',
                          style: TextStyle(color: Colors.white),
                        ),
                        TextSpan(
                          text: 'Sathi',
                          style: TextStyle(color: _lightPurple),
                        ),
                      ],
                    ),
                    style: TextStyle(
                      fontSize: 42,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Detect  •  Verify  •  Stay Safe',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 26),
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 48),
                    child: Text(
                      'Your Smart Companion\nAgainst Online Scams',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 15,
                        height: 1.4,
                      ),
                    ),
                  ),
                  const Spacer(flex: 3),
                  Container(
                    width: 64,
                    height: 64,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white.withValues(alpha: 0.1),
                    ),
                    child: const Icon(
                      Icons.verified_user_rounded,
                      size: 38,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 48),
                    child: AnimatedBuilder(
                      animation: _progress,
                      builder: (_, _) => ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: _progress.value,
                          minHeight: 6,
                          color: Colors.white,
                          backgroundColor: Colors.white24,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Loading...',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 34),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}