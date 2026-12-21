import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/dashboard_stats_provider.dart';
import '../../providers/library_provider.dart';
import '../../routing/app_router.dart';

class ToolsHubScreen extends ConsumerWidget {
  const ToolsHubScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final stats = ref.watch(dashboardStatsProvider);
    final favCount = ref.watch(libraryProvider).favorites.length;
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.studentTools)),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final scale = MediaQuery.textScalerOf(context).scale(16) / 16;
            final columns = (constraints.maxWidth / (360 * scale))
                .floor()
                .clamp(1, 3);
            return GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: columns,
                mainAxisSpacing: 12,
                crossAxisSpacing: 12,
                mainAxisExtent:
                    (constraints.maxWidth < 360 ? 144.0 : 116.0) *
                    scale.clamp(1.0, 3.0),
              ),
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
              children: [
                _ToolTile(
                  key: const ValueKey(AppRoutes.gpa),
                  icon: Icons.calculate_rounded,
                  color: AppColors.emerald,
                  title: l10n.gpaCalculator,
                  subtitle: l10n.gpaHubSubtitle(stats.gpa.toStringAsFixed(2)),
                  onTap: () => context.push(AppRoutes.gpa),
                ),

                _ToolTile(
                  icon: Icons.timer_rounded,
                  color: AppColors.indigo,
                  title: l10n.focusTimer,
                  subtitle: l10n.focusHubSubtitle(stats.totalStudyMinutes),
                  onTap: () => context.push(AppRoutes.focus),
                ),

                _ToolTile(
                  icon: Icons.local_library_rounded,
                  color: AppColors.sky,
                  title: l10n.studyLibrary,
                  subtitle: l10n.libraryHubSubtitle(favCount),
                  onTap: () => context.push(AppRoutes.library),
                ),

                _ToolTile(
                  icon: Icons.insights_rounded,
                  color: AppColors.violet,
                  title: l10n.academicAnalytics,
                  subtitle: l10n.analyticsHubSubtitle,
                  onTap: () => context.push(AppRoutes.analytics),
                ),

                _ToolTile(
                  icon: Icons.person_outline_rounded,
                  color: AppColors.amber,
                  title: l10n.profileAndSettings,
                  subtitle: l10n.profileHubSubtitle,
                  onTap: () => context.push(AppRoutes.profile),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ToolTile extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _ToolTile({
    super.key,
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Center(
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),
          leading: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          title: Text(
            title,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(subtitle),
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: onTap,
        ),
      ),
    );
  }
}
