import 'package:flutter/material.dart';

import 'screens/onboarding_screen_1_find_expert.dart';
import 'screens/onboarding_screen_2_chat_call.dart';
import 'screens/onboarding_screen_3_ai_copilot.dart';
import 'screens/splash_screen.dart';
import 'theme/mentorlync_colors.dart';
import 'widgets/onboarding_common.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MentorLyncApp());
}

/// Root application widget for MentorLync.
class MentorLyncApp extends StatelessWidget {
  const MentorLyncApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MentorLync',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: MentorLyncColors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: MentorLyncColors.teal,
          primary: MentorLyncColors.teal,
          surface: MentorLyncColors.white,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: MentorLyncColors.white,
          foregroundColor: MentorLyncColors.ink,
          elevation: 0,
        ),
      ),
      home: const OnboardingFlowCoordinator(),
    );
  }
}

/// Orchestrates navigation between Splash and Onboarding screens (SCR-01 to SCR-04).
class OnboardingFlowCoordinator extends StatefulWidget {
  const OnboardingFlowCoordinator({super.key});

  @override
  State<OnboardingFlowCoordinator> createState() =>
      _OnboardingFlowCoordinatorState();
}

class _OnboardingFlowCoordinatorState extends State<OnboardingFlowCoordinator> {
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _goTo(int pageIndex) {
    if (_pageController.hasClients) {
      _pageController.animateToPage(
        pageIndex,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _skipToFinal() => _goTo(3);

  void _onGetStarted(BuildContext context) {
    // Navigates to Role Selection (SCR-05)
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => const RoleSelectionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        physics: const NeverScrollableScrollPhysics(),
        children: [
          SplashScreen(
            onFinished: () => _goTo(1),
          ),
          OnboardingFindExpertScreen(
            onSkip: _skipToFinal,
            onExploreExperts: () => _goTo(2),
          ),
          OnboardingChatCallScreen(
            onBack: () => _goTo(1),
            onSkip: _skipToFinal,
            onContinue: () => _goTo(3),
          ),
          OnboardingAiCoPilotScreen(
            onBack: () => _goTo(2),
            onSkip: () {},
            onGetStarted: () => _onGetStarted(context),
          ),
        ],
      ),
    );
  }
}

/// SCR-05 — Role Selection (Seeker vs Expert account type).
class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MentorLyncColors.white,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: MentorLyncColors.ink),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const StatusDotLabel(label: 'GETTING STARTED'),
              const SizedBox(height: 16),
              const Text(
                'How will you use\nMentorLync?',
                style: MentorLyncText.headline,
              ),
              const SizedBox(height: 8),
              const Text(
                'Select your primary role. You can switch modes or apply as an expert anytime.',
                style: MentorLyncText.body,
              ),
              const SizedBox(height: 32),
              _RoleCard(
                title: 'I want advice',
                subtitle:
                    'Connect 1:1 with vetted leaders for career, strategy, and business consultations.',
                badge: 'SEEKER',
                icon: Icons.person_search_rounded,
                isRecommended: true,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Seeker role selected! Connecting to catalog...'),
                      backgroundColor: MentorLyncColors.teal,
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),
              _RoleCard(
                title: "I'm an expert",
                subtitle:
                    'Monetize your knowledge, host private calls, and advise ambitious operators.',
                badge: 'EXPERT',
                icon: Icons.verified_user_rounded,
                isRecommended: false,
                onTap: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Expert onboarding selected!'),
                      backgroundColor: MentorLyncColors.teal,
                    ),
                  );
                },
              ),
              const Spacer(),
              const Center(
                child: Text(
                  'Protected by MentorLync Escrow Guarantee',
                  style: MentorLyncText.caption,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleCard extends StatelessWidget {
  const _RoleCard({
    required this.title,
    required this.subtitle,
    required this.badge,
    required this.icon,
    required this.isRecommended,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final String badge;
  final IconData icon;
  final bool isRecommended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isRecommended ? MentorLyncColors.tealTint : MentorLyncColors.surfaceGrey,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isRecommended ? MentorLyncColors.teal : MentorLyncColors.divider,
            width: isRecommended ? 1.5 : 1,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isRecommended ? MentorLyncColors.teal : MentorLyncColors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isRecommended ? MentorLyncColors.white : MentorLyncColors.teal,
                size: 24,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontFamily: MentorLyncText.fontFamily,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: MentorLyncColors.ink,
                        ),
                      ),
                      const SizedBox(width: 8),
                      PillBadge(
                        label: badge,
                        dense: true,
                        background: isRecommended
                            ? MentorLyncColors.white
                            : MentorLyncColors.tealTint,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    subtitle,
                    style: MentorLyncText.body,
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: MentorLyncColors.inkFaint,
            ),
          ],
        ),
      ),
    );
  }
}
