import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_screen.dart';
import 'main.dart' show appPurple, appDark;
import 'register_screen.dart';

/// Saved once the user finishes or skips onboarding,
/// so it is shown only on the first launch.
const String onboardingSeenKey = 'scam_sathi_onboarding_seen';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const Color _bodyText = Color(0xFF3B2A6B);
  static const int _pageCount = 2;

  // Image file names. Change these two if your files are named differently.
  static const String _image1 = 'assets/images/onboarding_1.png';
  static const String _image2 = 'assets/images/onboarding_2.png';

  final PageController _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Next on the last page, or Skip on any page:
  /// Login becomes the base screen and Register opens on top of it.
  /// After registering the user returns to Login.
  Future<void> _finish() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(onboardingSeenKey, true);
    } catch (_) {}

    if (!mounted) return;
    final nav = Navigator.of(context);
    nav.pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
    nav.push(MaterialPageRoute(builder: (_) => const RegisterScreen()));
  }

  void _next() {
    if (_index < _pageCount - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  // ---------- illustrations ----------

  Widget _floatChip(IconData icon, {double size = 56, Color? color}) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
      ),
      child: Icon(icon, color: color ?? Colors.white, size: size * 0.5),
    );
  }

  Widget _spark(double size) {
    return Icon(
      Icons.auto_awesome,
      color: Colors.white.withValues(alpha: 0.7),
      size: size,
    );
  }

  // Page 1: phone with shield + floating mail / link / QR icons.
  Widget _illustrationProtected() {
    return Image.asset(
      _image1,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => SizedBox(
        width: 300,
        height: 300,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 150,
              height: 270,
              decoration: BoxDecoration(
                color: const Color(0xFF2A1175),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: const Color(0xFF12063A), width: 6),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 24,
                    offset: const Offset(0, 12),
                  ),
                ],
              ),
              child: Container(
                margin: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: const LinearGradient(
                    colors: [Color(0xFFF1ECFF), Color(0xFFC9B6FF)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: const Stack(
                  alignment: Alignment.center,
                  children: [
                    Icon(Icons.shield_rounded,
                        size: 100, color: Color(0xFF6C47E8)),
                    Padding(
                      padding: EdgeInsets.only(bottom: 4),
                      child: Icon(Icons.check_rounded,
                          size: 50, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(left: 4, top: 70, child: _floatChip(Icons.mail_outline)),
            Positioned(left: 14, bottom: 50, child: _floatChip(Icons.link)),
            Positioned(right: 6, top: 28, child: _floatChip(Icons.qr_code_2)),
            Positioned(
              right: 0,
              top: 140,
              child: _floatChip(Icons.qr_code_scanner, size: 50),
            ),
            Positioned(left: 40, top: 20, child: _spark(20)),
            Positioned(right: 30, bottom: 30, child: _spark(16)),
          ],
        ),
      ),
    );
  }

  // Page 2: big shield with alert / tip icons.
  Widget _illustrationAware() {
    return Image.asset(
      _image2,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => SizedBox(
        width: 300,
        height: 280,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 230,
              height: 230,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
            const Icon(Icons.shield_rounded,
                size: 200, color: Color(0xFFB79CFF)),
            const Icon(Icons.shield_rounded,
                size: 170, color: Color(0xFF6C47E8)),
            const Padding(
              padding: EdgeInsets.only(bottom: 6),
              child: Icon(Icons.check_rounded, size: 90, color: Colors.white),
            ),
            Positioned(
              left: 10,
              top: 30,
              child: _floatChip(Icons.notifications_active_rounded,
                  color: Colors.amber),
            ),
            Positioned(
              right: 10,
              top: 60,
              child: _floatChip(Icons.lightbulb_rounded, color: Colors.amber),
            ),
            Positioned(
              right: 30,
              bottom: 20,
              child: _floatChip(Icons.menu_book_rounded, size: 50),
            ),
            Positioned(left: 30, bottom: 40, child: _spark(18)),
          ],
        ),
      ),
    );
  }

  // The image inside a rounded glowing card that gently floats.
  Widget _imageCard(Widget image) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.0, end: 1.0),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.88 + 0.12 * t, child: child),
      ),
      child: _Floating(
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: Colors.white.withValues(alpha: 0.18),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF7B4DFF).withValues(alpha: 0.55),
                blurRadius: 36,
                spreadRadius: 1,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(26),
            child: image,
          ),
        ),
      ),
    );
  }

  // ---------- one page ----------

  Widget _featureChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: const Color(0xFFCDBEF7)),
        boxShadow: [
          BoxShadow(
            color: appPurple.withValues(alpha: 0.12),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: appPurple),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: appDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _page({
    required Widget illustration,
    required String line1,
    required String line2,
    required String subtitle,
    required List<(IconData, String)> chips,
  }) {
    return Column(
      children: [
        Expanded(
          flex: 6,
          child: ClipPath(
            clipper: _WaveClipper(),
            child: Container(
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment(0, -0.2),
                  radius: 1.0,
                  colors: [Color(0xFF2A1175), Colors.black],
                ),
              ),
              padding: const EdgeInsets.fromLTRB(28, 24, 28, 44),
              child: SafeArea(
                bottom: false,
                child: Center(child: _imageCard(illustration)),
              ),
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Center(
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '$line1\n',
                            style: const TextStyle(color: appDark),
                          ),
                          TextSpan(
                            text: line2,
                            style: const TextStyle(color: appPurple),
                          ),
                        ],
                      ),
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 29,
                        height: 1.15,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.2,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      subtitle,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 15.5,
                        height: 1.45,
                        color: _bodyText,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final c in chips) _featureChip(c.$1, c.$2),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // ---------- dots + buttons ----------

  Widget _dots() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(_pageCount, (i) {
        final active = i == _index;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          margin: const EdgeInsets.symmetric(horizontal: 4),
          width: active ? 28 : 9,
          height: 9,
          decoration: BoxDecoration(
            color: active ? appPurple : const Color(0xFFCDBEF7),
            borderRadius: BorderRadius.circular(10),
          ),
        );
      }),
    );
  }

  Widget _nextButton({bool expand = false}) {
    final isLast = _index == _pageCount - 1;
    return Container(
      width: expand ? double.infinity : null,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: [Color(0xFF8A5CFF), Color(0xFF5B2FD6)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: appPurple.withValues(alpha: 0.45),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: FilledButton(
        onPressed: _next,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          minimumSize: Size(expand ? double.infinity : 140, 54),
          padding: const EdgeInsets.symmetric(horizontal: 28),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              isLast ? 'Get Started' : 'Next',
              style:
                  const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(width: 8),
            Icon(
              isLast ? Icons.rocket_launch_rounded : Icons.arrow_forward_rounded,
              size: 22,
            ),
          ],
        ),
      ),
    );
  }

  Widget _controls() {
    final isFirst = _index == 0;

    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 6, 24, 22),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          _dots(),
          const SizedBox(height: 20),
          if (isFirst)
            // Page 1: Skip on the left, Next on the right.
            Row(
              children: [
                TextButton(
                  onPressed: _finish,
                  child: const Text(
                    'Skip',
                    style: TextStyle(
                      color: appDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const Spacer(),
                _nextButton(),
              ],
            )
          else
            // Page 2: full-width Get Started, Skip below it.
            Column(
              children: [
                _nextButton(expand: true),
                const SizedBox(height: 6),
                TextButton(
                  onPressed: _finish,
                  child: const Text(
                    'Skip',
                    style: TextStyle(
                      color: appDark,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1ECFF),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF1ECFF), Color(0xFFE2D7FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              children: [
                Expanded(
                  child: PageView(
                    controller: _controller,
                    onPageChanged: (i) => setState(() => _index = i),
                    children: [
                      _page(
                        illustration: _illustrationProtected(),
                        line1: 'Spot Scams Before',
                        line2: 'They Spot You',
                        subtitle:
                            'Scan suspicious messages, links and QR codes in seconds, powered by smart AI.',
                        chips: const [
                          (Icons.sms_rounded, 'Messages'),
                          (Icons.link_rounded, 'Links'),
                          (Icons.qr_code_scanner_rounded, 'QR Codes'),
                        ],
                      ),
                      _page(
                        illustration: _illustrationAware(),
                        line1: 'Stay Alert,',
                        line2: 'Stay Safe',
                        subtitle:
                            'Get instant scam alerts and learn simple tricks to protect your money and your data.',
                        chips: const [
                          (Icons.notifications_active_rounded, 'Live Alerts'),
                          (Icons.lightbulb_rounded, 'Safety Tips'),
                          (Icons.verified_user_rounded, 'Stay Protected'),
                        ],
                      ),
                    ],
                  ),
                ),
                SafeArea(top: false, child: _controls()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Makes its child float gently up and down.
class _Floating extends StatefulWidget {
  const _Floating({required this.child});

  final Widget child;

  @override
  State<_Floating> createState() => _FloatingState();
}

class _FloatingState extends State<_Floating>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (_, child) {
        final t = Curves.easeInOut.transform(_c.value);
        return Transform.translate(offset: Offset(0, 6 - 12 * t), child: child);
      },
      child: widget.child,
    );
  }
}

/// Curved bottom edge of the illustration area.
class _WaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path()..lineTo(0, size.height - 36);
    path.quadraticBezierTo(
      size.width * 0.25,
      size.height + 6,
      size.width * 0.55,
      size.height - 26,
    );
    path.quadraticBezierTo(
      size.width * 0.85,
      size.height - 56,
      size.width,
      size.height - 18,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}