import 'dart:developer';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:nexspace/core/app_design_system.dart';
import 'package:nexspace/main.dart';
import 'package:nexspace/presentation/screens/BottomNavBar/bottombar.dart';
import 'package:nexspace/presentation/screens/other/profileScreen/profile_provider.dart';
import 'package:nexspace/presentation/screens/splash_bording/auth_screen.dart';
import 'package:nexspace/presentation/screens/splash_bording/onBordingProvider/onbording_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nexspace/modules/onboarding/cubit/onboarding_cubit.dart';
import 'package:nexspace/core/analytics/screen_time_mixin.dart';

String android_bannerid = '';
String android_in_id = '';
String ios_bannerid = '';
String ios_in_id = '';
String agoraVcKey = '';

// ─────────────────────────────────────────────────────────────────────────────
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  static const String splashScreenRoute = '/';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  bool _showIntro = false;

  @override
  void initState() {
    super.initState();
    _storeFcmToken();
    BlocProvider.of<OnbordingCubit>(context).smstypeapi(context).then((_) {
      _onSmsTypeDone();
    });
    Provider.of<OnBordingProvider>(context, listen: false).getCurrentLatAndLong(context);
    Provider.of<ProfileProvider>(context, listen: false).pageListApi(context);
  }

  void _storeFcmToken() async {
    await FirebaseMessaging.instance.getToken().then((t) {
      preferences.fcmToken = t ?? '';
    }).catchError((Object e) { log('FCM error: $e'); });
  }

  void _onSmsTypeDone() async {
    try {
      final onb = BlocProvider.of<OnbordingCubit>(context);
      SharedPreferences prefs = await SharedPreferences.getInstance();
      prefs.setString('maintainanceenabled', onb.smaTypeApiModel!.maintainanceEnabled);
      prefs.setString('otpauth', onb.smaTypeApiModel!.otpAuth);
    } catch (_) {}

    if (preferences.uid.isNotEmpty) {
      if (mounted) Navigator.pushReplacementNamed(context, BottomBar.bottomBarRoute);
      return;
    }

    await Future.delayed(const Duration(milliseconds: 800));
    if (mounted) setState(() => _showIntro = true);
  }

  @override
  Widget build(BuildContext context) {
    if (_showIntro) return const _OnboardingFlow();

    return Scaffold(
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [LColors.teal, Color(0xFF264682)],
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Center(
              child: SvgPicture.asset('assets/Image/splash_logo.svg', height: 80, width: 250),
            ),
            const SizedBox(height: 32),
            const CircularProgressIndicator(color: Colors.white54, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// SWIPEABLE ONBOARDING INTRO
// ─────────────────────────────────────────────────────────────────────────────
class _OnboardingFlow extends StatefulWidget {
  const _OnboardingFlow();
  @override
  State<_OnboardingFlow> createState() => _OnboardingFlowState();
}

class _OnboardingFlowState extends State<_OnboardingFlow> with ScreenTimeMixin {
  @override
  String get analyticsScreenName => 'intro_onboarding_screen';

  final PageController _ctrl = PageController();
  int _page = 0;

  // ── App design system colors ───────────────────────────────────────────
  static const _primary = LColors.teal;              // #05678D
  static const _dark    = LColors.tealDark;          // deep navy-teal title
  static const _muted   = LColors.textSecondary;     // subtitle grey
  static const _iconBg  = LColors.tealBg;            // soft teal bg

  // ── Page definitions ─────────────────────────────────────────────────
  static const _pages = [
    _IntroData(type: _PageType.splash),
    _IntroData(
      type: _PageType.content,
      icon: Icons.radar_outlined,
      title: "See who's around you\nright now",
      subtitle: "NexSpace surfaces professionals near you\n— at your co-working space, café, event,\nor exhibition.",
      contentType: _ContentType.miniCards,
    ),
    _IntroData(
      type: _PageType.content,
      icon: Icons.sync_outlined,
      title: "Connect in the moment",
      subtitle: "View profiles, see what people do, and\nsend a connection request — before\nyou've said a word.",
      contentType: _ContentType.connectFeatures,
    ),
    _IntroData(
      type: _PageType.content,
      icon: Icons.place_outlined,
      title: "Works wherever\nprofessionals gather",
      subtitle: "Any venue becomes a networking\nopportunity.",
      contentType: _ContentType.venueList,
    ),
    _IntroData(
      type: _PageType.content,
      icon: Icons.verified_user_outlined,
      title: "You're always in control",
      subtitle: "Your privacy settings work the way\nyou do.",
      contentType: _ContentType.privacyList,
    ),
    _IntroData(type: _PageType.allSet),
  ];

  void _next() {
    if (_page < _pages.length - 1) {
      _ctrl.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    } else {
      // Last page (allSet) - navigate to auth
      Navigator.pushReplacementNamed(context, AuthScreen.authScreenRoute);
    }
  }

  void _back() {
    if (_page > 0) {
      _ctrl.previousPage(duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Page Indicator - Line Style (all 6 pages)
            if (_page >= 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(_pages.length - 1, (index) {
                    return AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: _page == index ? 24 : 8,
                      height: 8,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: _page == index ? _primary : _primary.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    );
                  }),
                ),
              ),
            // Page Content
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                onPageChanged: (i) => setState(() => _page = i),
                itemCount: _pages.length,
                itemBuilder: (ctx, i) => _buildPage(ctx, _pages[i]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ── Page builder ──────────────────────────────────────────────────────
  Widget _buildPage(BuildContext context, _IntroData data) {
    if (data.type == _PageType.splash) {
      return _SplashPage(primary: _primary, dark: _dark, muted: _muted, onNext: _next);
    }
    if (data.type == _PageType.allSet) {
      return _AllSetPage(dark: _dark, muted: _muted, onDone: _next);
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        children: [
          const SizedBox(height: 40),
          // Icon badge
          Container(
            width: 80, height: 80,
            decoration: BoxDecoration(
              color: _iconBg,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(data.icon, size: 40, color: _primary),
          ),
          const SizedBox(height: 32),
          // Title
          Text(data.title, textAlign: TextAlign.center,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: _dark, height: 1.3)),
          const SizedBox(height: 16),
          // Subtitle
          Text(data.subtitle, textAlign: TextAlign.center,
            style: TextStyle(fontSize: 16, color: _muted, height: 1.5)),
          const SizedBox(height: 32),
          // Content
          Expanded(
            child: SingleChildScrollView(
              child: _buildContent(data.contentType),
            ),
          ),
          // Navigation Footer
          _Footer(page: _page, totalPages: _pages.length, primary: _primary, muted: _muted,
            onBack: _back, onNext: _next),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildContent(_ContentType type) {
    switch (type) {
      case _ContentType.miniCards:
        return Row(children: [
          Expanded(child: _MiniCard(initials: 'AR', name: 'Ananya R.', role: 'UX Designer', dist: '12m away', primary: _primary, dark: _dark, muted: _muted)),
          const SizedBox(width: 12),
          Expanded(child: _MiniCard(initials: 'SK', name: 'Sahil K.', role: 'Founder', dist: '34m away', primary: _primary, dark: _dark, muted: _muted)),
        ]);

      case _ContentType.connectFeatures:
        return Column(children: [
          _FeatureRow(icon: Icons.person_outline_rounded, title: 'Browse profiles nearby', sub: 'Industry, role, company — all visible', iconBg: _iconBg),
          const SizedBox(height: 8),
          _FeatureRow(icon: Icons.send_rounded, title: 'Send a connection request', sub: 'One tap — no awkward cold intro', iconBg: _iconBg),
          const SizedBox(height: 8),
          _FeatureRow(icon: Icons.chat_bubble_outline_rounded, title: 'Chat once connected', sub: 'Straight into conversation', iconBg: _iconBg),
        ]);

      case _ContentType.venueList:
        return Column(children: [
          _VenueRow(icon: Icons.chair_outlined, title: 'Co-working spaces', isStar: false),
          const SizedBox(height: 12),
          _VenueRow(icon: Icons.mic_outlined, title: 'Conferences & exhibitions', isStar: false),
          const SizedBox(height: 12),
          _VenueRow(icon: Icons.coffee_outlined, title: 'Cafés & casual workspaces', isStar: false),
          const SizedBox(height: 12),
          _VenueRow(icon: Icons.star, title: 'Industry events & meetups', isStar: true),
        ]);

      case _ContentType.privacyList:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _PrivacyRow(icon: Icons.visibility_outlined, title: 'Visible mode', sub: 'Others nearby can discover your profile', iconColor: _primary, dark: _dark, muted: _muted, divider: true),
            _PrivacyRow(icon: Icons.block_outlined, title: 'Invisible mode', sub: 'Browse freely without appearing to others', iconColor: Colors.red, dark: _dark, muted: _muted, divider: true),
            _PrivacyRow(icon: Icons.settings_outlined, title: 'Industry filter', sub: 'Only visible to selected industries', iconColor: _primary, dark: _dark, muted: _muted, divider: false),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }
}

// ── Sub-widgets ───────────────────────────────────────────────────────────────

class _SplashPage extends StatelessWidget {
  final Color primary, dark, muted;
  final VoidCallback onNext;
  const _SplashPage({required this.primary, required this.dark, required this.muted, required this.onNext});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(children: [
        const Spacer(flex: 2),
        // Logo
        Image.asset('assets/Image/logo.png', height: 100, width: 100),
        const SizedBox(height: 16),
        Text('NexSpace', style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: primary)),
        Text('Why Not Connect?', style: TextStyle(fontSize: 14, color: muted, fontWeight: FontWeight.w500)),
        const Spacer(),
        Text('Your professional world,\nin the room with you',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: dark, height: 1.3)),
        const SizedBox(height: 16),
        Text('Connect with the right people — at the right place, at the right time.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: muted, height: 1.5)),
        const Spacer(),
        // Next Button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: onNext,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A5F),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
              elevation: 0,
            ),
            child: const Text(
              'Next',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white),
            ),
          ),
        ),
        const SizedBox(height: 24),
      ]),
    );
  }
}

class _AllSetPage extends StatelessWidget {
  final Color dark, muted;
  final VoidCallback onDone;
  const _AllSetPage({required this.dark, required this.muted, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(children: [
        const Spacer(flex: 2),
        // Checkmark icon
        Container(
          width: 80, height: 80,
          decoration: BoxDecoration(
            color: const Color(0xFF1E3A5F),
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Icon(Icons.check_rounded, size: 40, color: Colors.white),
        ),
        const SizedBox(height: 32),
        Text("You're all set.",
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: dark, height: 1.3)),
        const SizedBox(height: 16),
        Text('Build your profile and start discovering\nprofessionals around you.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 16, color: muted, height: 1.5)),
        const Spacer(flex: 3),
        // Build my profile button
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: onDone,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF1E3A5F),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
              elevation: 0,
            ),
            child: const Text(
              'Build my profile',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text('Privacy settings can be changed anytime',
          style: TextStyle(fontSize: 13, color: muted)),
        const SizedBox(height: 24),
      ]),
    );
  }
}

class _Footer extends StatelessWidget {
  final int page, totalPages;
  final Color primary, muted;
  final VoidCallback onBack, onNext;
  const _Footer({required this.page, required this.totalPages, required this.primary, required this.muted, required this.onBack, required this.onNext});

  @override
  Widget build(BuildContext context) {
    final isLast = page == totalPages - 1;
    return Row(
      children: [
        // Back Button
        page > 0
            ? TextButton(
                onPressed: onBack,
                child: Text('Back', style: TextStyle(fontSize: 16, color: muted, fontWeight: FontWeight.w500)),
              )
            : const SizedBox(width: 80),
        const Spacer(),
        // Next/Let's go Button
        ElevatedButton(
          onPressed: onNext,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E3A5F), foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
            elevation: 0,
          ),
          child: Text(isLast ? "Let's go" : 'Next', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      ],
    );
  }
}

class _MiniCard extends StatelessWidget {
  final String initials, name, role, dist;
  final Color primary, dark, muted;
  const _MiniCard({required this.initials, required this.name, required this.role, required this.dist, required this.primary, required this.dark, required this.muted});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LColors.tealBg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: primary.withOpacity(0.15),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(initials, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: primary)),
          ),
        ),
        const SizedBox(height: 12),
        Text(name, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: dark)),
        const SizedBox(height: 2),
        Text(role, style: TextStyle(fontSize: 12, color: muted)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: primary.withOpacity(0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(dist, style: TextStyle(fontSize: 11, color: primary, fontWeight: FontWeight.w600)),
        ),
      ]),
    );
  }
}

class _FeatureRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? sub;
  final Color iconBg;
  const _FeatureRow({required this.icon, required this.title, this.sub, required this.iconBg});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: iconBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: LColors.teal.withOpacity(0.15),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 20, color: LColors.teal),
        ),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1E3A5F))),
          if (sub != null) ...[
            const SizedBox(height: 2),
            Text(sub!, style: TextStyle(fontSize: 13, color: LColors.textSecondary)),
          ],
        ])),
      ]),
    );
  }
}

class _VenueRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isStar;
  const _VenueRow({required this.icon, required this.title, this.isStar = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: LColors.tealBg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(children: [
        Container(
          width: 36, height: 36,
          decoration: BoxDecoration(
            color: isStar ? Colors.amber.withOpacity(0.15) : LColors.teal.withOpacity(0.15),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: isStar ? Colors.amber : LColors.teal),
        ),
        const SizedBox(width: 14),
        Text(title, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: Color(0xFF1E3A5F))),
      ]),
    );
  }
}

class _PrivacyRow extends StatelessWidget {
  final IconData icon;
  final String title, sub;
  final bool divider;
  final Color iconColor, dark, muted;
  const _PrivacyRow({required this.icon, required this.title, required this.sub, required this.divider, required this.iconColor, required this.dark, required this.muted});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Row(children: [
          Container(
            width: 40, height: 40,
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: dark)),
            const SizedBox(height: 2),
            Text(sub, style: TextStyle(fontSize: 13, color: muted)),
          ])),
        ]),
      ),
      if (divider) Divider(height: 0, thickness: 0.5, color: Colors.grey.withOpacity(0.2)),
    ]);
  }
}

// ── Data types ────────────────────────────────────────────────────────────────

enum _PageType    { splash, content, allSet }
enum _ContentType { none, miniCards, connectFeatures, venueList, privacyList }

class _IntroData {
  final _PageType type;
  final IconData  icon;
  final String    title, subtitle;
  final _ContentType contentType;
  const _IntroData({
    required this.type,
    this.icon         = Icons.circle,
    this.title        = '',
    this.subtitle     = '',
    this.contentType  = _ContentType.none,
  });
}