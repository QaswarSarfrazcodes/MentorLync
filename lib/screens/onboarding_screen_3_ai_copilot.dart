import 'package:flutter/material.dart';

import '../theme/mentorlync_colors.dart';
import '../widgets/onboarding_common.dart';

/// SCR-04 — Onboarding 3: "Prep Smarter with Your AI Assistant".
///
/// Third and final screen of the onboarding carousel. Communicates the AI
/// Co-Pilot / pre-session-brief value prop via a live-looking synthesized
/// agenda preview.
class OnboardingAiCoPilotScreen extends StatelessWidget {
  const OnboardingAiCoPilotScreen({
    super.key,
    this.onBack,
    this.onSkip,
    this.onGetStarted,
  });

  final VoidCallback? onBack;
  final VoidCallback? onSkip;
  final VoidCallback? onGetStarted;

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
                activeIndex: 2,
                onBack: onBack,
                onSkip: onSkip,
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const StatusDotLabel(label: 'AI PRE-SESSION BRIEF'),
                  SkipAction(onTap: onSkip),
                ],
              ),
              const SizedBox(height: 6),
              const Text(
                'Included Free with Every Booking',
                style: MentorLyncText.caption,
              ),
              const SizedBox(height: 12),
              const _AiAgendaPreviewCard(),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: const [
                  _StatChip(
                    icon: Icons.trending_up,
                    label: '3x Higher Session ROI',
                  ),
                  _StatChip(
                    icon: Icons.play_arrow,
                    label: 'Pre-Session Brief Auto-Sent',
                  ),
                ],
              ),
              const SizedBox(height: 18),
              const OnboardingHeadlineBlock(
                headline: 'Prep Smarter with Your AI Assistant',
                body:
                    'Generate pre-session briefs, pinpoint key bottlenecks, '
                    'and arrive with an agenda so you extract maximum value '
                    'from every paid consultation minute.',
              ),
              const Spacer(),
              const Center(child: OnboardingProgressDots(activeIndex: 2)),
              const SizedBox(height: 16),
              OnboardingPrimaryButton(
                label: 'Get Started',
                onPressed: onGetStarted,
              ),
              const SizedBox(height: 10),
              const OnboardingFooterCaption(
                text: 'Step 3 of 3 • Ready to find your mentor',
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The AI Co-Pilot feature preview: header + "preparing consultation with"
/// row, the 3-item synthesized agenda, and the time-saved footer row.
class _AiAgendaPreviewCard extends StatelessWidget {
  const _AiAgendaPreviewCard();

  @override
  Widget build(BuildContext context) {
    return FeaturePreviewCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: MentorLyncColors.teal,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 18,
                  color: MentorLyncColors.white,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'MentorLync AI Co-Pilot',
                      style: TextStyle(
                        fontFamily: MentorLyncText.fontFamily,
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: MentorLyncColors.ink,
                      ),
                    ),
                    Text(
                      'Smart Agenda Generator',
                      style: MentorLyncText.caption,
                    ),
                  ],
                ),
              ),
              const PillBadge(
                label: 'v2.4 Active',
                background: MentorLyncColors.tealTint,
                foreground: MentorLyncColors.teal,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: MentorLyncColors.surfaceGrey,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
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
                const SizedBox(width: 10),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Preparing consultation with',
                        style: MentorLyncText.caption,
                      ),
                      Text(
                        '1:1 Pricing Strategy with Elena Vance',
                        style: TextStyle(
                          fontFamily: MentorLyncText.fontFamily,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: MentorLyncColors.ink,
                        ),
                      ),
                    ],
                  ),
                ),
                const _CheckBadge(),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Text('SYNTHESIZED AGENDA', style: MentorLyncText.label),
              Text(
                '3 Target Focus Areas',
                style: TextStyle(
                  fontFamily: MentorLyncText.fontFamily,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: MentorLyncColors.teal,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const _AgendaItem(
            number: 1,
            title: 'Unit Economics Audit',
            subtitle: 'LTV/CAC ratio benchmarks for Series A runway',
          ),
          const SizedBox(height: 10),
          const _AgendaItem(
            number: 2,
            title: 'Tiered Packaging Model',
            subtitle: 'Self-serve motion vs Enterprise contract add-ons',
          ),
          const SizedBox(height: 10),
          const _AgendaItem(
            number: 3,
            title: 'Discounting Guardrails',
            subtitle: 'Annual upfront incentives & churn prevention rules',
          ),
          const SizedBox(height: 16),
          Row(
            children: const [
              Icon(Icons.timer_outlined, size: 16, color: MentorLyncColors.teal),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Saves ~20 mins of session intro time',
                  style: TextStyle(
                    fontFamily: MentorLyncText.fontFamily,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: MentorLyncColors.teal,
                  ),
                ),
              ),
              Icon(Icons.show_chart, size: 16, color: MentorLyncColors.teal),
            ],
          ),
        ],
      ),
    );
  }
}

class _AgendaItem extends StatelessWidget {
  const _AgendaItem({
    required this.number,
    required this.title,
    required this.subtitle,
  });

  final int number;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            color: MentorLyncColors.tealTint,
            shape: BoxShape.circle,
          ),
          child: Text(
            '$number',
            style: const TextStyle(
              fontFamily: MentorLyncText.fontFamily,
              fontSize: 11,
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
              Text(
                title,
                style: const TextStyle(
                  fontFamily: MentorLyncText.fontFamily,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: MentorLyncColors.ink,
                ),
              ),
              Text(subtitle, style: MentorLyncText.body),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const _CheckBadge(),
      ],
    );
  }
}

class _CheckBadge extends StatelessWidget {
  const _CheckBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 20,
      height: 20,
      alignment: Alignment.center,
      decoration: const BoxDecoration(
        color: MentorLyncColors.teal,
        shape: BoxShape.circle,
      ),
      child: const Icon(Icons.check, size: 12, color: MentorLyncColors.white),
    );
  }
}

class _StatChip extends StatelessWidget {
  const _StatChip({required this.icon, required this.label});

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
