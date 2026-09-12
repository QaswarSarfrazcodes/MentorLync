import 'package:flutter/material.dart';

import '../theme/mentorlync_colors.dart';
import '../widgets/onboarding_common.dart';

/// SCR-02 — Onboarding 1: "Find the Right Expert, Faster".
///
/// First of the 3-screen onboarding carousel. Communicates the discovery
/// value prop via a live-looking mentor card preview.
class OnboardingFindExpertScreen extends StatelessWidget {
  const OnboardingFindExpertScreen({
    super.key,
    this.onSkip,
    this.onExploreExperts,
  });

  final VoidCallback? onSkip;
  final VoidCallback? onExploreExperts;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MentorLyncColors.surfaceGrey,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const StatusDotLabel(label: 'CURATED DISCOVERY'),
                  SkipAction(onTap: onSkip),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: PillBadge(
                  label: '9,400+ Vetted Mentors',
                  leading: const Icon(
                    Icons.verified,
                    size: 14,
                    color: MentorLyncColors.teal,
                  ),
                  dense: true,
                ),
              ),
              const SizedBox(height: 16),
              const _MentorPreviewCard(),
              const SizedBox(height: 28),
              const OnboardingHeadlineBlock(
                headline: 'Find the Right Expert, Faster',
                body:
                    'Connect 1:1 with vetted executive leaders and '
                    'operators across SaaS, tech, and venture. Instant '
                    'bookings protected by escrow guarantee.',
              ),
              const Spacer(),
              const Center(child: OnboardingProgressDots(activeIndex: 0)),
              const SizedBox(height: 16),
              OnboardingPrimaryButton(
                label: 'Explore Experts',
                onPressed: onExploreExperts,
              ),
              const SizedBox(height: 10),
              const OnboardingFooterCaption(
                text: 'Step 1 of 3 • Swipe to explore features',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The mentor-card feature preview: AI match score + escrow row, profile
/// row with avatar/name/rate, rating/availability row, and expertise tags.
class _MentorPreviewCard extends StatelessWidget {
  const _MentorPreviewCard();

  @override
  Widget build(BuildContext context) {
    return FeaturePreviewCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              PillBadge(
                label: 'AI Match Score: 98% Match',
                background: MentorLyncColors.tealTint,
                borderColor: MentorLyncColors.tealTint,
                foreground: MentorLyncColors.teal,
                leading: const Icon(
                  Icons.auto_awesome,
                  size: 13,
                  color: MentorLyncColors.teal,
                ),
                dense: true,
              ),
              Row(
                children: const [
                  Icon(
                    Icons.shield_outlined,
                    size: 14,
                    color: MentorLyncColors.inkFaint,
                  ),
                  SizedBox(width: 4),
                  Text('Instant Escrow', style: MentorLyncText.caption),
                ],
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _AvatarWithOnlineDot(initials: 'EV'),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Elena Vance',
                      style: TextStyle(
                        fontFamily: MentorLyncText.fontFamily,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: MentorLyncColors.ink,
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'VP of Product, Ex-Airbnb & Stripe',
                      style: MentorLyncText.body,
                    ),
                  ],
                ),
              ),
              const Text(
                '\$120/session',
                style: TextStyle(
                  fontFamily: MentorLyncText.fontFamily,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: MentorLyncColors.teal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: const [
              Icon(Icons.star_rounded, size: 16, color: MentorLyncColors.star),
              SizedBox(width: 4),
              Text(
                '4.98',
                style: TextStyle(
                  fontFamily: MentorLyncText.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: MentorLyncColors.ink,
                ),
              ),
              SizedBox(width: 4),
              Text('(142)', style: MentorLyncText.caption),
              SizedBox(width: 10),
              Icon(Icons.circle, size: 6, color: MentorLyncColors.onlineGreen),
              SizedBox(width: 6),
              Text(
                'Available Today',
                style: TextStyle(
                  fontFamily: MentorLyncText.fontFamily,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: MentorLyncColors.onlineGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: const [
              _TagChip(label: '#B2B SaaS'),
              _TagChip(label: '#PLG Funnels'),
              _TagChip(label: '#Scale 50M+'),
            ],
          ),
        ],
      ),
    );
  }
}

class _AvatarWithOnlineDot extends StatelessWidget {
  const _AvatarWithOnlineDot({required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 44,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: MentorLyncColors.tealTintStrong,
            child: Text(
              initials,
              style: const TextStyle(
                fontFamily: MentorLyncText.fontFamily,
                fontWeight: FontWeight.w700,
                color: MentorLyncColors.teal,
              ),
            ),
          ),
          Positioned(
            right: -1,
            bottom: -1,
            child: Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: MentorLyncColors.onlineGreen,
                shape: BoxShape.circle,
                border: Border.all(color: MentorLyncColors.white, width: 2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  const _TagChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: MentorLyncColors.surfaceGreyStrong,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontFamily: MentorLyncText.fontFamily,
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: MentorLyncColors.inkMuted,
        ),
      ),
    );
  }
}
