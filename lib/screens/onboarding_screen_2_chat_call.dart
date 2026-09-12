import 'package:flutter/material.dart';

import '../theme/mentorlync_colors.dart';
import '../widgets/onboarding_common.dart';

/// SCR-03 — Onboarding 2: "Chat, Call & Video — All In-App".
///
/// Second of the 3-screen onboarding carousel. Communicates the in-app
/// communication + privacy value prop via a live-looking chat + active-call
/// preview.
class OnboardingChatCallScreen extends StatelessWidget {
  const OnboardingChatCallScreen({
    super.key,
    this.onBack,
    this.onSkip,
    this.onContinue,
  });

  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final VoidCallback? onContinue;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MentorLyncColors.surfaceGrey,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              OnboardingTopBar(
                activeIndex: 1,
                onBack: onBack,
                onSkip: onSkip,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const StatusDotLabel(label: 'IN-APP ADVISORY'),
                  SkipAction(onTap: onSkip),
                ],
              ),
              const SizedBox(height: 16),
              const _ChatAndCallPreviewCard(),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  _FeatureChip(
                    icon: Icons.bolt,
                    label: 'WebRTC HD Audio & Video',
                  ),
                  _FeatureChip(
                    icon: Icons.shield_outlined,
                    label: 'Transcript Protected',
                  ),
                ],
              ),
              const SizedBox(height: 22),
              const OnboardingHeadlineBlock(
                headline: 'Chat, Call & Video — All In-App',
                body:
                    'Communicate directly with industry leaders through '
                    'secure voice, crystal-clear video, and rich messaging. '
                    'Zero personal contact info required.',
              ),
              const Spacer(),
              const Center(child: OnboardingProgressDots(activeIndex: 1)),
              const SizedBox(height: 16),
              OnboardingPrimaryButton(
                label: 'Continue',
                onPressed: onContinue,
              ),
              const SizedBox(height: 10),
              const OnboardingFooterCaption(
                text: 'Step 2 of 3 • Swipe to explore features',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The stacked chat-message + active-call feature preview.
class _ChatAndCallPreviewCard extends StatelessWidget {
  const _ChatAndCallPreviewCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: MentorLyncColors.surfaceGreyStrong,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          const PillBadge(
            label: '100% Private • No Phone Numbers',
            leading: Icon(
              Icons.lock_outline,
              size: 13,
              color: MentorLyncColors.teal,
            ),
            dense: true,
          ),
          const SizedBox(height: 12),
          const _ChatBubbleCard(),
          const SizedBox(height: 12),
          const _ActiveCallCard(),
        ],
      ),
    );
  }
}

class _ChatBubbleCard extends StatelessWidget {
  const _ChatBubbleCard();

  @override
  Widget build(BuildContext context) {
    return FeaturePreviewCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 16,
                backgroundColor: MentorLyncColors.tealTintStrong,
                child: Text(
                  'EV',
                  style: TextStyle(
                    fontFamily: MentorLyncText.fontFamily,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: MentorLyncColors.teal,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: RichText(
                  text: const TextSpan(
                    children: [
                      TextSpan(
                        text: 'Elena Vance ',
                        style: TextStyle(
                          fontFamily: MentorLyncText.fontFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: MentorLyncColors.ink,
                        ),
                      ),
                      TextSpan(
                        text: '· VP Product',
                        style: TextStyle(
                          fontFamily: MentorLyncText.fontFamily,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: MentorLyncColors.inkMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const Text('10:42 AM', style: MentorLyncText.caption),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: MentorLyncColors.tealTint,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "I've reviewed your pitch deck. Let's hop on an audio "
                  'call to discuss the pricing model!',
                  style: TextStyle(
                    fontFamily: MentorLyncText.fontFamily,
                    fontSize: 13,
                    height: 1.4,
                    color: MentorLyncColors.ink,
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Icon(
                    Icons.done_all,
                    size: 14,
                    color: MentorLyncColors.teal.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ActiveCallCard extends StatelessWidget {
  const _ActiveCallCard();

  @override
  Widget build(BuildContext context) {
    return FeaturePreviewCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Row(
                children: [
                  Icon(
                    Icons.circle,
                    size: 8,
                    color: MentorLyncColors.onlineGreen,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Encrypted Call • 12:48',
                    style: TextStyle(
                      fontFamily: MentorLyncText.fontFamily,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: MentorLyncColors.ink,
                    ),
                  ),
                ],
              ),
              Icon(Icons.graphic_eq, size: 18, color: MentorLyncColors.teal),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const CircleAvatar(
                radius: 18,
                backgroundColor: MentorLyncColors.tealTintStrong,
                child: Text(
                  'EV',
                  style: TextStyle(
                    fontFamily: MentorLyncText.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: MentorLyncColors.teal,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Elena Vance',
                          style: TextStyle(
                            fontFamily: MentorLyncText.fontFamily,
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: MentorLyncColors.ink,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: MentorLyncColors.tealTint,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Text(
                            'Speaking',
                            style: TextStyle(
                              fontFamily: MentorLyncText.fontFamily,
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: MentorLyncColors.teal,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Text(
                      'Ultra-HD WebRTC Session',
                      style: MentorLyncText.caption,
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.graphic_eq,
                size: 16,
                color: MentorLyncColors.inkFaint,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _CallControlPill(
                  icon: Icons.mic_none,
                  label: 'Mute',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CallControlPill(
                  icon: Icons.volume_up,
                  label: 'Speaker',
                  isActive: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _CallControlPill(
                  icon: Icons.videocam_outlined,
                  label: 'Video',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CallControlPill extends StatelessWidget {
  const _CallControlPill({
    required this.icon,
    required this.label,
    this.isActive = false,
  });

  final IconData icon;
  final String label;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: isActive ? MentorLyncColors.tealTintStrong : MentorLyncColors.surfaceGrey,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 16,
            color: isActive ? MentorLyncColors.teal : MentorLyncColors.inkMuted,
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontFamily: MentorLyncText.fontFamily,
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isActive ? MentorLyncColors.teal : MentorLyncColors.inkMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _FeatureChip extends StatelessWidget {
  const _FeatureChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return PillBadge(
      label: label,
      leading: Icon(icon, size: 12, color: MentorLyncColors.teal),
      background: MentorLyncColors.white,
      dense: true,
    );
  }
}
