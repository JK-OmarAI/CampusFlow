import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_theme.dart';

/// Subtle pill badge that clearly identifies seeded sample records.
class SampleBadge extends StatelessWidget {
  const SampleBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.violet.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(
          color: AppColors.violet.withValues(alpha: 0.4),
          width: 0.8,
        ),
      ),
      child: Text(
        context.l10n.sampleTag,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          color: AppColors.violet,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}
