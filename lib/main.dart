import 'qr_scanner_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:scam_sathi/l10n/app_localizations.dart';
import 'community_reports_screen.dart';
import 'app_icons.dart';
import 'auth_service.dart';
import 'config.dart';
import 'emergency_help_screen.dart';
import 'locale_controller.dart';
import 'login_screen.dart';
import 'scam_message_checker_screen.dart';
import 'screenshot_scanner_screen.dart';
import 'link_checker_screen.dart';
import 'scan_history_screen.dart';
import 'quiz_screen.dart';
import 'splash_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadSavedLocale();
  runApp(const ScamSathiApp());
}

const Color appPurple = Color(0xFF5B2FD6);
const Color appDark = Color(0xFF1E0A4D);
const String backendUrl = '$apiBase/check';
const String authTokenKey = 'scam_sathi_auth_token';

// ---------------- APP ----------------

class ScamSathiApp extends StatelessWidget {
  const ScamSathiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Locale>(
      valueListenable: appLocale,
      builder: (context, locale, _) {
        return MaterialApp(
          title: 'ScamSathi',
          debugShowCheckedModeBanner: false,
          locale: locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(seedColor: appPurple),
            scaffoldBackgroundColor: const Color(0xFFF1ECFF),
            appBarTheme: const AppBarTheme(
              backgroundColor: appDark,
              foregroundColor: Colors.white,
              elevation: 0,
            ),
            cardTheme: CardThemeData(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
            ),
            filledButtonTheme: FilledButtonThemeData(
              style: FilledButton.styleFrom(
                backgroundColor: appPurple,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
            inputDecorationTheme: InputDecorationTheme(
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          home: const SplashScreen(),
        );
      },
    );
  }
}

// ---------------- AUTH GATE ----------------

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late Future<String?> tokenFuture;

  @override
  void initState() {
    super.initState();
    tokenFuture = AuthService.getToken();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String?>(
      future: tokenFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const LoginScreen();
        }

        if (snapshot.data != null && snapshot.data!.isNotEmpty) {
          return const HomeScreen();
        }

        return const LoginScreen();
      },
    );
  }
}

// ---------------- HOME SCREEN ----------------

class _Feature {
  final IconData icon;
  final String title;
  final Color color;
  final Widget page;
  final String? imageAsset;

  const _Feature(
    this.icon,
    this.title,
    this.color,
    this.page, {
    this.imageAsset,
  });
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  static const Color _lavenderTop = Color(0xFFF1ECFF);
  static const Color _lavenderBottom = Color(0xFFE2D7FF);
  static const Color _chipLavender = Color(0xFFE4DAFF);

  Future<void> _logout(BuildContext context) async {
    final l10n = AppLocalizations.of(context);

    final shouldLogout = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(l10n.logoutTitle),
          content: Text(l10n.logoutConfirm),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(l10n.logoutTitle),
            ),
          ],
        );
      },
    );

    if (shouldLogout != true || !context.mounted) return;

    try {
      // Removes the saved token AND the saved profile details.
      await AuthService.logout();

      if (!context.mounted) return;

      // Clear previous screens and open Login.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Logout failed: $e')));
    }
  }

  void _push(BuildContext context, Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  // Opens from the Settings tab and the profile sheet:
  // language, scan history and logout.
  void _showSettings(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext);

        Widget languageTile(String label, Locale locale, Locale current) {
          final selected = current.languageCode == locale.languageCode;
          return ListTile(
            leading: const Icon(Icons.language, color: appPurple),
            title: Text(label),
            trailing: selected
                ? const Icon(Icons.check_circle, color: appPurple)
                : null,
            onTap: () => setAppLocale(locale),
          );
        }

        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      l10n.chooseLanguage,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: appDark,
                      ),
                    ),
                  ),
                ),
                ValueListenableBuilder<Locale>(
                  valueListenable: appLocale,
                  builder: (context, current, _) {
                    return Column(
                      children: [
                        languageTile('English', const Locale('en'), current),
                        languageTile('हिन्दी', const Locale('hi'), current),
                        languageTile('मराठी', const Locale('mr'), current),
                      ],
                    );
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.history, color: appPurple),
                  title: Text(l10n.tooltipHistory),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _push(context, const ScanHistoryScreen());
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: Text(l10n.tooltipLogout),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _logout(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------- PROFILE ----------

  /// Round avatar: shows the user's photo if there is one,
  /// otherwise the first letter of their name (or email).
  Widget _avatar(Map<String, String> user, double radius) {
    final name = (user['name'] ?? '').trim();
    final email = (user['email'] ?? '').trim();
    final photo = (user['photo'] ?? '').trim();

    final source = name.isNotEmpty ? name : email;
    final initial = source.isNotEmpty ? source[0].toUpperCase() : '?';

    return CircleAvatar(
      radius: radius,
      backgroundColor: const Color(0xFFB79CFF),
      foregroundImage: photo.isNotEmpty ? NetworkImage(photo) : null,
      onForegroundImageError: photo.isNotEmpty ? (_, _) {} : null,
      child: Text(
        initial,
        style: TextStyle(
          color: appDark,
          fontWeight: FontWeight.bold,
          fontSize: radius * 0.95,
        ),
      ),
    );
  }

  void _showProfile(BuildContext context, Map<String, String> user) {
    final l10n = AppLocalizations.of(context);
    final name = (user['name'] ?? '').trim();
    final email = (user['email'] ?? '').trim();

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.black12,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
                const SizedBox(height: 20),
                _avatar(user, 42),
                const SizedBox(height: 12),
                Text(
                  name.isEmpty ? 'ScamSathi User' : name,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: appDark,
                  ),
                ),
                if (email.isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    email,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54),
                  ),
                ],
                const SizedBox(height: 10),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.language, color: appPurple),
                  title: Text(l10n.chooseLanguage),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _showSettings(context);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.history, color: appPurple),
                  title: Text(l10n.tooltipHistory),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _push(context, const ScanHistoryScreen());
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.logout, color: Colors.red),
                  title: Text(l10n.tooltipLogout),
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _logout(context);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _logo(double size) {
    return Image.asset(
      'assets/images/scamsathi_logo.png',
      height: size,
      errorBuilder: (_, _, _) =>
          Icon(Icons.verified_user, color: Colors.white, size: size),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 68,
        backgroundColor: appDark,
        foregroundColor: Colors.white,
        centerTitle: false,
        automaticallyImplyLeading: false,
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _logo(40),
            const SizedBox(width: 10),
            Text.rich(
              const TextSpan(
                children: [
                  TextSpan(
                    text: 'Scam',
                    style: TextStyle(color: Colors.white),
                  ),
                  TextSpan(
                    text: 'Sathi',
                    style: TextStyle(color: Color(0xFFB79CFF)),
                  ),
                ],
              ),
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          FutureBuilder<Map<String, String>>(
            future: AuthService.getUser(),
            builder: (context, snapshot) {
              final user = snapshot.data ?? const <String, String>{};
              return Padding(
                padding: const EdgeInsets.only(right: 14),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: () => _showProfile(context, user),
                  child: _avatar(user, 19),
                ),
              );
            },
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [_lavenderTop, _lavenderBottom],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
              children: [
                _heroCard(l10n),
                const SizedBox(height: 24),
                Row(
                  children: [
                    const Icon(Icons.auto_awesome, color: appPurple),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        l10n.exploreTitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                          color: appDark,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: const Color(0xFFDCD0FF),
                      borderRadius: BorderRadius.circular(20),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(20),
                        onTap: () => _push(context, const SafetyTipsScreen()),
                        child: const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Stay Informed',
                                style: TextStyle(
                                  color: appPurple,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                              SizedBox(width: 6),
                              Icon(
                                Icons.arrow_forward,
                                size: 16,
                                color: appPurple,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ..._featureRows(context, l10n),
                const SizedBox(height: 6),
                _awarenessBanner(context),
                const SizedBox(height: 14),
                Text(
                  l10n.homeFooter,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.black54),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        color: _lavenderBottom,
        child: SafeArea(
          top: false,
          child: Center(
            heightFactor: 1,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                    boxShadow: [
                      BoxShadow(
                        color: appPurple.withValues(alpha: 0.18),
                        blurRadius: 18,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      _NavItem(
                        icon: Icons.home_rounded,
                        label: 'Home',
                        selected: true,
                        onTap: () {},
                      ),
                      _NavItem(
                        icon: Icons.menu_book_rounded,
                        label: 'Learn',
                        onTap: () => _push(context, const SafetyTipsScreen()),
                      ),
                      _NavItem(
                        icon: Icons.health_and_safety_rounded,
                        label: 'Help',
                        onTap: () =>
                            _push(context, const EmergencyHelpScreen()),
                      ),
                      _NavItem(
                        icon: Icons.history,
                        label: 'History',
                        onTap: () =>
                            _push(context, const ScanHistoryScreen()),
                      ),
                      _NavItem(
                        icon: Icons.settings,
                        label: 'Settings',
                        onTap: () => _showSettings(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _heroCard(AppLocalizations l10n) {
    // "Stay Safe. Stay Alert." -> two lines, second one in purple.
    final parts = l10n.homeBannerTitle.split('. ');
    final hasTwoLines = parts.length >= 2;
    final line1 = hasTwoLines ? '${parts.first}.' : l10n.homeBannerTitle;
    final line2 = hasTwoLines ? parts.sublist(1).join('. ') : '';

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF9F6FF), Color(0xFFE4D9FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: appPurple.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    line1,
                    style: const TextStyle(
                      fontSize: 30,
                      height: 1.1,
                      fontWeight: FontWeight.w800,
                      color: appDark,
                    ),
                  ),
                ),
                if (line2.isNotEmpty)
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      line2,
                      style: const TextStyle(
                        fontSize: 30,
                        height: 1.1,
                        fontWeight: FontWeight.w800,
                        color: appPurple,
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                Text(
                  l10n.homeBannerSubtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    color: Color(0xFF3B2A6B),
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: 100,
                  height: 3,
                  decoration: BoxDecoration(
                    color: appPurple,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Image.asset(
            'assets/images/hero_shield.png',
            width: 120,
            height: 130,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const _ShieldMascot(),
          ),
        ],
      ),
    );
  }

  List<Widget> _featureRows(BuildContext context, AppLocalizations l10n) {
    final items = <_Feature>[
      _Feature(
        Icons.sos,
        l10n.featureEmergencyTitle,
        Colors.red,
        const EmergencyHelpScreen(),
        imageAsset: 'assets/images/emergency_help.png',
      ),
      _Feature(
        Icons.link,
        l10n.featureLinksTitle,
        appPurple,
        const LinkCheckerScreen(),
      ),
      _Feature(
        Icons.message_outlined,
        l10n.featureMessageTitle,
        appPurple,
        const ScamMessageCheckerScreen(),
      ),
      _Feature(
        Icons.groups,
        l10n.featureReportsTitle,
        appPurple,
        const CommunityReportsScreen(),
      ),
      _Feature(
        Icons.qr_code_scanner,
        l10n.featureQrTitle,
        appPurple,
        const QrScanScreen(),
      ),
      _Feature(
        Icons.image_search,
        l10n.featureScreenshotTitle,
        appPurple,
        const ScreenshotScannerScreen(),
      ),
      _Feature(
        Icons.history,
        l10n.featureHistoryTitle,
        appPurple,
        const ScanHistoryScreen(),
      ),
      _Feature(
        Icons.menu_book,
        l10n.featureLearnTitle,
        appPurple,
        const SafetyTipsScreen(),
      ),
      _Feature(
        Icons.quiz,
        l10n.featureQuizTitle,
        appPurple,
        const QuizScreen(),
      ),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < items.length; i += 2) {
      final left = items[i];
      final right = i + 1 < items.length ? items[i + 1] : null;

      rows.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: right == null
              ? _featureCard(context, left)
              : IntrinsicHeight(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _featureCard(context, left)),
                      const SizedBox(width: 12),
                      Expanded(child: _featureCard(context, right)),
                    ],
                  ),
                ),
        ),
      );
    }
    return rows;
  }

  Widget _iconBox(_Feature feature) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
        color: feature.color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Icon(feature.icon, color: feature.color, size: 26),
    );
  }

  Widget _featureCard(BuildContext context, _Feature feature) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Colors.white, Color(0xFFF3EEFF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: Colors.white, width: 1.5),
          boxShadow: [
            BoxShadow(
              color: appPurple.withValues(alpha: 0.12),
              blurRadius: 14,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: () => _push(context, feature.page),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                feature.imageAsset != null
                    ? Image.asset(
                        feature.imageAsset!,
                        width: 48,
                        height: 48,
                        fit: BoxFit.contain,
                        errorBuilder: (_, _, _) => _iconBox(feature),
                      )
                    : _iconBox(feature),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    feature.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: appDark,
                    ),
                  ),
                ),
                Container(
                  width: 26,
                  height: 26,
                  decoration: const BoxDecoration(
                    color: _chipLavender,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.chevron_right,
                    size: 18,
                    color: appPurple,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _awarenessBanner(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Ink(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF4A24C4), appDark],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: appPurple.withValues(alpha: 0.3),
              blurRadius: 16,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: () => _push(context, const SafetyTipsScreen()),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                const GlowingBulb(size: 42),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Be Aware. Stay Secure.',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Learn. Detect. Stay Safe.',
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.chevron_right,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Friendly shield mascot for the hero card, built from Flutter widgets
/// (used only as a fallback if assets/images/hero_shield.png is missing).
class _ShieldMascot extends StatelessWidget {
  const _ShieldMascot();

  Widget _eye() {
    return Container(
      width: 16,
      height: 18,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: Container(
        width: 8,
        height: 8,
        decoration: const BoxDecoration(
          color: appDark,
          shape: BoxShape.circle,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      height: 132,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          const Icon(Icons.shield_rounded, size: 106, color: Color(0xFF7B52F0)),
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [_eye(), const SizedBox(width: 14), _eye()],
                ),
                const SizedBox(height: 7),
                Container(
                  width: 20,
                  height: 9,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(14),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Positioned(
            top: 0,
            right: 0,
            child: Icon(
              Icons.warning_rounded,
              color: Color(0xFFFF4D4D),
              size: 34,
            ),
          ),
          const Positioned(
            bottom: 0,
            right: -6,
            child: Icon(Icons.back_hand, color: Color(0xFFCFC0FF), size: 46),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = selected ? appPurple : Colors.black87;

    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFFE4DAFF) : null,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 24, color: color),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  color: color,
                  fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------- SAFETY TIPS ----------------

class _SafetyTip {
  final IconData icon;
  final Color color;
  final String title;
  final String description;

  const _SafetyTip(this.icon, this.color, this.title, this.description);
}

class SafetyTipsScreen extends StatelessWidget {
  const SafetyTipsScreen({super.key});

  static const Color _bodyText = Color(0xFF3B2A6B);

   // ignore: library_private_types_in_public_api
  static const List<_SafetyTip> tips = [
    _SafetyTip(
      Icons.password_rounded,
      Color(0xFFE53935),
      'Never Share Your OTP',
      'Never disclose an OTP, PIN or password to a caller or message sender.',
    ),
    _SafetyTip(
      Icons.link_rounded,
      Color(0xFF1E88E5),
      'Check Links Carefully',
      'Look for misspelled domains, strange URLs and shortened links.',
    ),
    _SafetyTip(
      Icons.qr_code_scanner_rounded,
      Color(0xFFF57C00),
      'Avoid Unknown Payments',
      'Do not scan unknown QR codes or approve payment requests to receive money.',
    ),
    _SafetyTip(
      Icons.support_agent_rounded,
      Color(0xFF00897B),
      'Verify Customer Support',
      'Find customer-care numbers through the official website or app.',
    ),
    _SafetyTip(
      Icons.work_outline_rounded,
      Color(0xFF8E24AA),
      'Beware of Fake Jobs',
      'Be cautious if a recruiter asks for a fee or deposit to offer a job.',
    ),
    _SafetyTip(
      Icons.local_police_rounded,
      Color(0xFF3949AB),
      'Report Cybercrime',
      'In India, call 1930 for financial cyber fraud and report at cybercrime.gov.in.',
    ),
  ];

  Widget _hero() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFF9F6FF), Color(0xFFE4D9FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: Colors.white, width: 2),
        boxShadow: [
          BoxShadow(
            color: appPurple.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Stay One Step\nAhead of Scammers',
                  style: TextStyle(
                    fontSize: 25,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    color: appDark,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Learn the simple rules that protect you and your family.',
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.35,
                    color: _bodyText,
                  ),
                ),
                const SizedBox(height: 12),
                Container(
                  width: 100,
                  height: 3,
                  decoration: BoxDecoration(
                    color: appPurple,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          const SizedBox(
            width: 96,
            height: 104,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.shield_rounded, size: 96, color: Color(0xFF7B52F0)),
                Icon(Icons.school_rounded, size: 42, color: Colors.white),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tipCard(_SafetyTip tip, int index) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 350 + index * 90),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - t)),
          child: child,
        ),
      ),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: appPurple.withValues(alpha: 0.12),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(width: 6, color: tip.color),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 54,
                        height: 54,
                        decoration: BoxDecoration(
                          color: tip.color.withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(tip.icon, color: tip.color, size: 28),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${index + 1}. ${tip.title}',
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.bold,
                                color: appDark,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              tip.description,
                              style: const TextStyle(
                                fontSize: 14,
                                height: 1.4,
                                color: _bodyText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _alertBanner() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF4A24C4), appDark],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: appPurple.withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: const Row(
        children: [
          GlowingBulb(size: 36),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'When in doubt, stop and verify.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  'Real banks and companies never pressure you to act instantly.',
                  style: TextStyle(color: Colors.white70, fontSize: 12),
                ),
              ],
            ),
          ),
          SizedBox(width: 8),
          SecureShield(size: 40),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Learn About Scams',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: appDark,
        foregroundColor: Colors.white,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [appDark, appPurple],
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
            ),
          ),
        ),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFF1ECFF), Color(0xFFE2D7FF)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _hero(),
                const SizedBox(height: 16),
                for (int i = 0; i < tips.length; i++) ...[
                  _tipCard(tips[i], i),
                  const SizedBox(height: 14),
                ],
                const SizedBox(height: 2),
                _alertBanner(),
                const SizedBox(height: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}