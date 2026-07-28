import 'package:flutter/material.dart';

/// A flat, icon-composed "illustration" for a single onboarding slide.
///
/// There's no illustration/asset-generation tooling available in this
/// environment, so rather than reference stock photography or placeholder
/// images, each slide's artwork is built entirely from Material shapes and
/// icons: a soft gradient blob behind a glass-morphic circle holding the
/// primary icon, with a smaller accent badge layered on top. The gradient is
/// a deliberate blue/indigo/purple accent scoped to this decorative artwork
/// only — the rest of the flow (buttons, text, app bar) still uses the
/// app's real Material 3 theme, per "reuse the existing theme".
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    required this.gradientColors,
    required this.primaryIcon,
    required this.accentIcon,
    super.key,
  });

  final IconData accentIcon;
  final List<Color> gradientColors;
  final IconData primaryIcon;

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final double blobOpacity = isDark ? 0.28 : 0.16;

    return ExcludeSemantics(
      child: SizedBox(
        height: 260,
        width: 260,
        child: Stack(
          alignment: Alignment.center,
          children: <Widget>[
            Container(
              height: 260,
              width: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradientColors
                      .map((Color c) => c.withValues(alpha: blobOpacity))
                      .toList(),
                ),
              ),
            ),
            Container(
              height: 176,
              width: 176,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: gradientColors,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: gradientColors.last.withValues(alpha: 0.35),
                    blurRadius: 32,
                    offset: const Offset(0, 16),
                  ),
                ],
              ),
              child: Icon(
                primaryIcon,
                size: 76,
                color: colorScheme.onPrimary,
              ),
            ),
            Positioned(
              right: 20,
              bottom: 20,
              child: Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: colorScheme.surface,
                  boxShadow: <BoxShadow>[
                    BoxShadow(
                      color: colorScheme.shadow.withValues(alpha: isDark ? 0.4 : 0.12),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Icon(
                  accentIcon,
                  size: 26,
                  color: gradientColors.last,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
