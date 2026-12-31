import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Branded FluentSteps mark rendered with pastel blue & lavender gradient.
class FluentLogo extends StatelessWidget {
  final double size;

  const FluentLogo({super.key, this.size = 76});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'FluentSteps logo',
      image: true,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: AppTheme.heroGradientLight,
          borderRadius: BorderRadius.circular(size * 0.28),
          boxShadow: [
            BoxShadow(
              color: AppTheme.pastelBlue.withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Icon(
          Icons.record_voice_over_rounded,
          size: size * 0.5,
          color: AppTheme.deepIndigo,
        ),
      ),
    );
  }
}
