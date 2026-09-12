import 'package:flutter/material.dart';

import '../theme/mentorlync_colors.dart';

/// PillBadge displays a compact capsule badge with an optional leading icon,
/// custom background tint, and border color.
class PillBadge extends StatelessWidget {
  const PillBadge({
    super.key,
    required this.label,
    this.leading,
    this.trailing,
    this.background,
    this.borderColor,
    this.foreground,
    this.dense = false,
  });

  final String label;
  final Widget? leading;
  final Widget? trailing;
  final Color? background;
  final Color? borderColor;
  final Color? foreground;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    final effectiveBg = background ?? MentorLyncColors.tealTint;
    final effectiveFg = foreground ?? MentorLyncColors.teal;
    final effectiveBorder = borderColor ?? effectiveBg;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 10 : 14,
        vertical: dense ? 4 : 7,
      ),
      decoration: BoxDecoration(
        color: effectiveBg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: effectiveBorder, width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[
            leading!,
            SizedBox(width: dense ? 5 : 6),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: MentorLyncText.fontFamily,
              fontSize: dense ? 11 : 12,
              fontWeight: FontWeight.w600,
              color: effectiveFg,
            ),
          ),
          if (trailing != null) ...[
            SizedBox(width: dense ? 5 : 6),
            trailing!,
          ],
        ],
      ),
    );
  }
}

/// StatusDotLabel displays a small status indicator dot with an uppercase label.
class StatusDotLabel extends StatelessWidget {
  const StatusDotLabel({
    super.key,
    required this.label,
    this.dotColor = MentorLyncColors.teal,
  });

  final String label;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 7, color: dotColor),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontFamily: MentorLyncText.fontFamily,
            fontSize: 11,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.8,
            color: MentorLyncColors.teal,
          ),
        ),
      ],
    );
  }
}

/// SkipAction renders a clickable "Skip" action link in the top bar.
class SkipAction extends StatelessWidget {
  const SkipAction({super.key, this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: Text(
          'Skip',
          style: TextStyle(
            fontFamily: MentorLyncText.fontFamily,
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: MentorLyncColors.inkMuted,
          ),
        ),
      ),
    );
  }
}

/// FeaturePreviewCard provides the standard white rounded surface with subtle
/// border and elevation used across all preview cards.
class FeaturePreviewCard extends StatelessWidget {
  const FeaturePreviewCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: MentorLyncColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: MentorLyncColors.divider),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: child,
    );
  }
}

/// OnboardingHeadlineBlock displays the primary headline and descriptive body copy.
class OnboardingHeadlineBlock extends StatelessWidget {
  const OnboardingHeadlineBlock({
    super.key,
    required this.headline,
    required this.body,
  });

  final String headline;
  final String body;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(headline, style: MentorLyncText.headline),
        const SizedBox(height: 8),
        Text(body, style: MentorLyncText.body),
      ],
    );
  }
}

/// OnboardingProgressDots renders the 3-step carousel dot indicators.
class OnboardingProgressDots extends StatelessWidget {
  const OnboardingProgressDots({
    super.key,
    required this.activeIndex,
    this.totalCount = 3,
  });

  final int activeIndex;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(totalCount, (index) {
        final isActive = index == activeIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          margin: const EdgeInsets.symmetric(horizontal: 3),
          height: 6,
          width: isActive ? 24 : 6,
          decoration: BoxDecoration(
            color: isActive ? MentorLyncColors.teal : MentorLyncColors.divider,
            borderRadius: BorderRadius.circular(999),
          ),
        );
      }),
    );
  }
}

/// OnboardingPrimaryButton is the main brand-teal CTA button.
class OnboardingPrimaryButton extends StatelessWidget {
  const OnboardingPrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: MentorLyncColors.teal,
          foregroundColor: MentorLyncColors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
        child: Text(
          label,
          style: const TextStyle(
            fontFamily: MentorLyncText.fontFamily,
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// OnboardingFooterCaption renders the subtle step indicator under the primary CTA.
class OnboardingFooterCaption extends StatelessWidget {
  const OnboardingFooterCaption({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: MentorLyncText.caption,
      ),
    );
  }
}

/// OnboardingTopBar provides the top navigation row with a back arrow and skip action.
class OnboardingTopBar extends StatelessWidget {
  const OnboardingTopBar({
    super.key,
    required this.activeIndex,
    this.onBack,
    this.onSkip,
  });

  final int activeIndex;
  final VoidCallback? onBack;
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        if (onBack != null)
          IconButton(
            icon: const Icon(Icons.arrow_back, color: MentorLyncColors.ink, size: 20),
            onPressed: onBack,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
            splashRadius: 20,
          )
        else
          const SizedBox(width: 32, height: 32),
        SkipAction(onTap: onSkip),
      ],
    );
  }
}
