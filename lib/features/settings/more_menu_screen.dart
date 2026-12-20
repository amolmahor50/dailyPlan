import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';

class MoreMenuScreen extends ConsumerWidget {
  const MoreMenuScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profile = ref.watch(profileProvider);
    final settings = ref.watch(settingsProvider);
    final isDark =
        settings.themeMode == ThemeMode.dark ||
        (settings.themeMode == ThemeMode.system &&
            Theme.of(context).brightness == Brightness.dark);

    return Scaffold(
      appBar: AppBar(title: const Text('Menu')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(0, 12, 0, 24),
        children: [
          const SectionHeader(
            title: 'Ledger & Contacts',
            padding: EdgeInsets.symmetric(horizontal: 16),
          ),
          const SizedBox(height: 8),
          FlatSection(
            dividerIndent: 58,
            children: [
              _MenuTile(
                icon: Icons.contacts_outlined,
                color: AppColors.primaryAccent,
                title: 'Contacts',
                subtitle: 'Import from phone & view balances',
                onTap: () => context.push('/people'),
              ),
              _MenuTile(
                icon: Icons.payments_outlined,
                color: AppColors.lent,
                title: 'Repayments',
                subtitle: 'Record or review payments',
                onTap: () => context.push('/repayments'),
              ),
              _MenuTile(
                icon: Icons.receipt_long_outlined,
                color: AppColors.info,
                title: 'Transactions',
                subtitle: 'Searchable activity ledger',
                onTap: () => context.push('/transactions'),
              ),
              _MenuTile(
                icon: Icons.analytics_outlined,
                color: AppColors.settled,
                title: 'Reports',
                subtitle: 'View & share PDF / Excel reports',
                onTap: () => context.push('/reports'),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const SectionHeader(
            title: 'Account',
            padding: EdgeInsets.symmetric(horizontal: 16),
          ),
          const SizedBox(height: 8),
          FlatSection(
            dividerIndent: 58,
            children: [
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 2,
                ),
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.person_outline_rounded,
                    color: AppColors.primary,
                    size: 19,
                  ),
                ),
                title: Text(
                  profile.name,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                subtitle: Text(
                  '${profile.email} • ${profile.isAdmin ? 'Admin' : 'User'}',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              if (profile.isAdmin)
                _MenuTile(
                  icon: Icons.admin_panel_settings_outlined,
                  color: AppColors.primary,
                  title: 'Manage Users',
                  subtitle: 'Create users, assign roles & access',
                  onTap: () => context.push('/admin/users'),
                ),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 0,
                ),
                leading: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: Colors.blueGrey.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.dark_mode_outlined,
                    color: Colors.blueGrey,
                    size: 19,
                  ),
                ),
                title: const Text(
                  'Dark Mode',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
                ),
                trailing: CompactSwitch(
                  value: isDark,
                  onChanged: (v) {
                    ref
                        .read(settingsProvider.notifier)
                        .update(
                          settings.copyWith(
                            themeMode: v ? ThemeMode.dark : ThemeMode.light,
                          ),
                        );
                  },
                ),
                onTap: () {
                  ref
                      .read(settingsProvider.notifier)
                      .update(
                        settings.copyWith(
                          themeMode: isDark ? ThemeMode.light : ThemeMode.dark,
                        ),
                      );
                },
              ),
              _MenuTile(
                icon: Icons.logout_rounded,
                color: AppColors.overdue,
                title: 'Sign Out',
                subtitle: 'Return to sign-in screen',
                onTap: () async {
                  final ok = await showConfirmDialog(
                    context,
                    title: 'Sign Out?',
                    message: 'Return to the sign-in screen?',
                    confirmLabel: 'Sign Out',
                  );
                  if (ok && context.mounted) {
                    await ref.read(profileProvider.notifier).signOut();
                    if (context.mounted) context.go('/login');
                  }
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.icon,
    required this.color,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color color;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      onTap: onTap,
      leading: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 19),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(subtitle, style: const TextStyle(fontSize: 12)),
      trailing: const Icon(Icons.chevron_right_rounded, size: 20),
    );
  }
}
