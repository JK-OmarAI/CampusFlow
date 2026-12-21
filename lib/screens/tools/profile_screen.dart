import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/campus_emblem.dart';
import '../../core/widgets/confirm_dialog.dart';
import '../../core/widgets/section_header.dart';
import '../../models/user_account.dart';
import '../../providers/auth_provider.dart';
import '../../providers/demo_manager_provider.dart';
import '../../providers/locale_provider.dart';
import '../../providers/theme_provider.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _emailCtrl;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final user = ref.read(authProvider).currentUser;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    super.dispose();
  }

  String _mapAuthError(AuthErrorCode code, AppLocalizations l10n) {
    switch (code) {
      case AuthErrorCode.demoEmailLocked:
        return l10n.errDemoEmailLocked;
      case AuthErrorCode.emailInUse:
        return l10n.errEmailInUse;
      case AuthErrorCode.notSignedIn:
        return l10n.errNotSignedIn;
      case AuthErrorCode.storageFailure:
        return l10n.storageErrorTitle;
      default:
        return l10n.storageErrorTitle;
    }
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    final error = await ref
        .read(authProvider.notifier)
        .updateProfile(name: _nameCtrl.text, email: _emailCtrl.text);
    if (!mounted) return;
    setState(() => _isSaving = false);

    final l10n = context.l10n;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          error != null ? _mapAuthError(error, l10n) : l10n.profileUpdatedToast,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authProvider);
    final user = authState.currentUser;
    final isDemo = authState.isDemoUser;
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    final theme = Theme.of(context);
    final l10n = context.l10n;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileAndSettings)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            // Student Profile Card
            _studentCard(context, isDemo, user),

            const SizedBox(height: 20),

            // Appearance & Language
            SectionHeader(title: l10n.appearance),
            const SizedBox(height: 8),
            _appearanceCard(context, themeMode, locale),

            const SizedBox(height: 20),

            // Demo & Local Data Management
            SectionHeader(title: l10n.demoAndLocalData),
            const SizedBox(height: 8),
            _dataCard(context),

            const SizedBox(height: 20),

            // About & Logout
            SectionHeader(title: l10n.applicationInfo),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const CampusEmblem(size: 44),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l10n.appName} v1.0.0',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            l10n.appInfoSubtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            OutlinedButton.icon(
              key: const Key('logout_button'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.rose,
                side: const BorderSide(color: AppColors.rose),
              ),
              onPressed: () async {
                final ok = await showConfirmDialog(
                  context: context,
                  title: l10n.signOutTitle,
                  message: l10n.signOutMsg,
                  confirmLabel: l10n.signOut,
                );
                if (ok) {
                  await ref.read(authProvider.notifier).logout();
                }
              },
              icon: const Icon(Icons.logout_rounded),
              label: Text(l10n.signOut),
            ),
          ],
        ),
      ),
    );
  }

  Widget _studentCard(BuildContext context, bool isDemo, UserAccount? user) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.indigo.withValues(alpha: 0.18),
                    child: Text(
                      (user?.name.isNotEmpty == true ? user!.name[0] : 'S')
                          .toUpperCase(),
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.indigo,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user?.name ?? l10n.studentFallbackName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          l10n.localDemoAccount,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtrl,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l10n.studentName,
                  prefixIcon: const Icon(Icons.person_outline),
                ),
                validator: (v) => Validators.requiredText(
                  v,
                  fieldName: l10n.studentName,
                  l10n: l10n,
                ),
              ),
              const SizedBox(height: 12),
              TextFormField(
                key: const Key('profile_email_field'),
                controller: _emailCtrl,
                readOnly: isDemo,
                enabled: !isDemo,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: l10n.emailAddress,
                  prefixIcon: const Icon(Icons.email_outlined),
                  helperText: isDemo ? l10n.demoEmailLockedHelper : null,
                ),
                validator: (v) => Validators.email(v, l10n: l10n),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: _isSaving ? null : _saveProfile,
                child: Text(l10n.saveProfileChanges),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _appearanceCard(
    BuildContext context,
    ThemeMode themeMode,
    Locale locale,
  ) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.language,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<String>(
                key: const Key('language_selector'),
                segments: [
                  ButtonSegment(
                    value: 'en',
                    label: Text(l10n.languageEnglish),
                    icon: const Icon(Icons.language_rounded, size: 18),
                  ),
                  ButtonSegment(
                    value: 'ar',
                    label: Text(l10n.languageArabic),
                    icon: const Icon(Icons.translate_rounded, size: 18),
                  ),
                ],
                selected: {locale.languageCode},
                onSelectionChanged: (sel) {
                  ref
                      .read(localeProvider.notifier)
                      .setLocale(Locale(sel.first));
                },
              ),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.themeMode,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: SegmentedButton<ThemeMode>(
                key: const Key('theme_mode_selector'),
                segments: [
                  ButtonSegment(
                    value: ThemeMode.light,
                    label: Text(l10n.themeLight),
                    icon: const Icon(Icons.light_mode_outlined, size: 18),
                  ),
                  ButtonSegment(
                    value: ThemeMode.dark,
                    label: Text(l10n.themeDark),
                    icon: const Icon(Icons.dark_mode_outlined, size: 18),
                  ),
                  ButtonSegment(
                    value: ThemeMode.system,
                    label: Text(l10n.themeSystem),
                    icon: const Icon(Icons.brightness_auto_outlined, size: 18),
                  ),
                ],
                selected: {themeMode},
                onSelectionChanged: (sel) {
                  ref.read(themeModeProvider.notifier).setThemeMode(sel.first);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dataCard(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Column(
        children: [
          ListTile(
            leading: const Icon(
              Icons.auto_fix_high_rounded,
              color: AppColors.violet,
            ),
            title: Text(l10n.loadSampleData),
            subtitle: Text(l10n.loadSampleDataSub),
            onTap: () async {
              await ref.read(demoDataManagerProvider).loadSampleData();
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text(l10n.sampleDataLoadedToast)),
              );
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(
              Icons.cleaning_services_outlined,
              color: AppColors.amber,
            ),
            title: Text(l10n.removeSampleOnly),
            subtitle: Text(l10n.removeSampleOnlySub),
            onTap: () async {
              final ok = await showConfirmDialog(
                context: context,
                title: l10n.removeSampleTitle,
                message: l10n.removeSampleMsg,
                confirmLabel: l10n.removeSamplesBtn,
              );
              if (!ok) return;
              await ref.read(demoDataManagerProvider).removeSampleDataOnly();
              if (!context.mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.sampleRemovedToast)));
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(
              Icons.delete_forever_outlined,
              color: AppColors.rose,
            ),
            title: Text(l10n.clearAllLocalData),
            subtitle: Text(l10n.clearAllLocalDataSub),
            onTap: () async {
              final ok = await showConfirmDialog(
                context: context,
                title: l10n.clearAllTitle,
                message: l10n.clearAllMsg,
                confirmLabel: l10n.clearEverythingBtn,
              );
              if (!ok) return;
              await ref.read(demoDataManagerProvider).clearAllData();
              if (!context.mounted) return;
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(l10n.allDataClearedToast)));
            },
          ),
        ],
      ),
    );
  }
}
