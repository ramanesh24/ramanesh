import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/safety_badges.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({
    super.key,
    required this.onGetStarted,
    required this.onLogin,
    this.onRegister,
  });

  final VoidCallback onGetStarted;
  final VoidCallback onLogin;
  final VoidCallback? onRegister;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final palette = context.safetyColors;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                children: [
                  Row(
                    children: [
                      const PlaygroundLensLogo(size: 40),
                      const SizedBox(width: 10),
                      Text(
                        'PlaygroundLens',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Hero safety banner
                  Container(
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          palette.heroStart,
                          palette.heroMiddle,
                          palette.heroEnd,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(26),
                      boxShadow: [
                        BoxShadow(
                          color: palette.heroShadow,
                          blurRadius: 22,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        Positioned(
                          right: -30,
                          top: -36,
                          child: Container(
                            width: 140,
                            height: 140,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white.withValues(alpha: 0.09),
                            ),
                          ),
                        ),
                        Positioned(
                          left: -24,
                          bottom: -44,
                          child: Container(
                            width: 112,
                            height: 112,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF38BDF8).withValues(
                                alpha: 0.16,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.18),
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: const Text(
                                  'CHILD SAFETY FIRST',
                                  style: TextStyle(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: 0.9,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Text(
                                'Keep Every Playground Safe for Kids',
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                  height: 1.18,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Most playground injuries—like falls, worn swing hooks, head entrapment gaps, and sharp debris—can be prevented with a quick visual safety check before children play.',
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.45,
                                  color: Colors.white.withValues(alpha: 0.92),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Quick metrics pill row
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                        horizontal: 12,
                      ),
                      child: Row(
                        children: [
                          _QuickStat(
                            value: '27',
                            label: 'Safety checks',
                            color: scheme.primary,
                          ),
                          _StatDivider(color: palette.subtleBorder),
                          _QuickStat(
                            value: '8',
                            label: 'Equip. zones',
                            color: palette.infoAccent,
                          ),
                          _StatDivider(color: palette.subtleBorder),
                          _QuickStat(
                            value: '100%',
                            label: 'Offline ready',
                            color: palette.safe,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    'Why inspect with PlaygroundLens?',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 12),

                  _SafetyHighlightCard(
                    icon: Icons.fact_check_outlined,
                    iconColor: scheme.primary,
                    iconBg: scheme.primaryContainer,
                    title: 'Guided Equipment Checks',
                    description:
                        'Inspect swings, slides, climbers, surfacing, seesaws, sandboxes, and gates with clear Pass / Issue prompts.',
                  ),
                  const SizedBox(height: 10),
                  _SafetyHighlightCard(
                    icon: Icons.add_a_photo_outlined,
                    iconColor: palette.high,
                    iconBg: palette.highContainer,
                    title: 'Photo Hazards & Follow-Up',
                    description:
                        'Snap photos of broken or worn parts, tag severity levels, and share clean plain-text maintenance reports.',
                  ),
                  const SizedBox(height: 10),
                  _SafetyHighlightCard(
                    icon: Icons.straighten_rounded,
                    iconColor: palette.safe,
                    iconBg: palette.safeContainer,
                    title: 'Built-In Safety Calculators',
                    description:
                        'Check recommended fall-zone surfacing depth and flag 3.5–9.0 in head entrapment hazards on the spot.',
                  ),
                ],
              ),
            ),

            // Pinned bottom action bar
            Container(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLowest,
                border: Border(top: BorderSide(color: palette.subtleBorder)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: onGetStarted,
                      icon: const Icon(Icons.arrow_forward_rounded),
                      label: const Text('Get Started'),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: onLogin,
                      icon: const Icon(Icons.login_rounded, size: 19),
                      label: const Text('Login'),
                    ),
                  ),
                  if (onRegister != null) ...[
                    const SizedBox(height: 4),
                    TextButton(
                      onPressed: onRegister,
                      child: const Text('New here? Create an account'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SafetyHighlightCard extends StatelessWidget {
  const _SafetyHighlightCard({
    required this.icon,
    required this.iconColor,
    required this.iconBg,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color iconColor;
  final Color iconBg;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: iconBg,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(icon, color: iconColor, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickStat extends StatelessWidget {
  const _QuickStat({
    required this.value,
    required this.label,
    required this.color,
  });

  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 19,
              fontWeight: FontWeight.w800,
              color: color,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.labelSmall?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _StatDivider extends StatelessWidget {
  const _StatDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(width: 1, height: 32, color: color);
  }
}
