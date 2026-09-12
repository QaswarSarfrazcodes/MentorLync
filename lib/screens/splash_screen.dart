import 'package:flutter/material.dart';

import '../theme/mentorlync_colors.dart';
import '../widgets/onboarding_common.dart';

/// SCR-01 — Splash Screen.
///
/// Shows the MentorLync mark while the app resolves the session/credential
/// check, animating a determinate progress bar up to the target percentage
/// (54% in the mockup) with a status label that updates alongside it.
///
/// Wire [onFinished] to navigate to onboarding / home once the real
/// credential-resolution check completes; a demo animation is included so
/// this screen is runnable stand-alone.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, this.onFinished});

  final VoidCallback? onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  static const double _targetProgress = 0.54;

  late final AnimationController _controller;
  late final Animation<double> _progress;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );
    _progress = Tween<double>(begin: 0, end: _targetProgress).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic),
    )..addStatusListener((status) {
        if (status == AnimationStatus.completed) {
          widget.onFinished?.call();
        }
      });
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MentorLyncColors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Stack(
            children: [
              // Soft teal-to-white glow behind the top of the screen.
              Positioned(
                top: -40,
                left: -60,
                right: -60,
                child: IgnorePointer(
                  child: Container(
                    height: 220,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(200),
                      gradient: RadialGradient(
                        colors: [
                          MentorLyncColors.tealTint.withValues(alpha: 0.9),
                          MentorLyncColors.white.withValues(alpha: 0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              Column(
                children: [
                  const SizedBox(height: 12),
                  const _SystemConnectedBadge(),
                  const Spacer(flex: 3),
                  const _MentorLyncMark(),
                  const SizedBox(height: 16),
                  const Text(
                    'MentorLync',
                    style: TextStyle(
                      fontFamily: MentorLyncText.fontFamily,
                      fontSize: 24,
                      fontWeight: FontWeight.w800,
                      color: MentorLyncColors.ink,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Executive Mentorship & Real-Time Advisory',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontFamily: MentorLyncText.fontFamily,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: MentorLyncColors.teal,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Direct access to verified leaders, board\nadvisors, and industry pioneers.',
                    textAlign: TextAlign.center,
                    style: MentorLyncText.body,
                  ),
                  const SizedBox(height: 28),
                  AnimatedBuilder(
                    animation: _progress,
                    builder: (context, _) => _CredentialProgressBar(
                      progress: _progress.value,
                    ),
                  ),
                  const Spacer(flex: 4),
                  const PillBadge(
                    label: 'Enterprise Grade • Verified Advisory Network',
                    leading: Icon(
                      Icons.shield_outlined,
                      size: 14,
                      color: MentorLyncColors.teal,
                    ),
                    dense: true,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(
                        Icons.lock_outline,
                        size: 12,
                        color: MentorLyncColors.inkFaint,
                      ),
                      SizedBox(width: 4),
                      Text(
                        'v1.0.4 • Protected by MentorLync Escrow Guarantee',
                        style: MentorLyncText.caption,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SystemConnectedBadge extends StatelessWidget {
  const _SystemConnectedBadge();

  @override
  Widget build(BuildContext context) {
    return const PillBadge(
      label: 'SYSTEM CONNECTED',
      leading: Icon(
        Icons.circle,
        size: 8,
        color: MentorLyncColors.onlineGreen,
      ),
      dense: true,
    );
  }
}

/// The determinate loading bar + "Resolving verified credentials... 54%"
/// status row shown under the tagline.
class _CredentialProgressBar extends StatelessWidget {
  const _CredentialProgressBar({required this.progress});

  final double progress;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 4,
            backgroundColor: MentorLyncColors.divider,
            valueColor: const AlwaysStoppedAnimation(MentorLyncColors.teal),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Resolving verified credentials...',
              style: MentorLyncText.caption,
            ),
            Text(
              '${(progress * 100).round()}%',
              style: const TextStyle(
                fontFamily: MentorLyncText.fontFamily,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: MentorLyncColors.teal,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// The MentorLync logo mark: two overlapping "advisor / mentee" silhouettes
/// inside a teal roundel, with a thin swoosh arc wrapping the top-right —
/// approximated from the provided mockup using vector primitives so it
/// needs no external image asset. Swap this widget for an `Image.asset` of
/// the real exported logo whenever one is available.
class _MentorLyncMark extends StatelessWidget {
  const _MentorLyncMark();

  @override
  Widget build(BuildContext context) {
    const double size = 88;
    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              color: MentorLyncColors.teal,
              shape: BoxShape.circle,
            ),
          ),
          CustomPaint(
            size: const Size(size, size),
            painter: _SwooshPainter(),
          ),
          const Icon(
            Icons.supervisor_account_rounded,
            color: MentorLyncColors.white,
            size: 44,
          ),
        ],
      ),
    );
  }
}

/// Draws the thin partial-ring "swoosh" that wraps the top-right of the mark.
class _SwooshPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..color = MentorLyncColors.white.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final Rect rect = Rect.fromLTWH(-6, -6, size.width + 12, size.height + 12);
    // Sweeps roughly across the top and right edge of the circle.
    canvas.drawArc(rect, -2.6, 2.1, false, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
