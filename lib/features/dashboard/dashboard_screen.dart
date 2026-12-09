import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        await FlutterContacts.requestPermission(readonly: true);
      } catch (_) {}
    });
  }

  @override
  Widget build(BuildContext context) {
    final summary = ref.watch(dashboardSummaryProvider);
    final settings = ref.watch(settingsProvider);
    final profile = ref.watch(profileProvider);
    final isLoading = ref.watch(isInitialLoadingProvider);
    final currency = settings.currencyCode;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 60,
        titleSpacing: 16,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Hello, Good Morning Amol',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 1),
            Text(profile.name),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Sign Out',
            icon: const Icon(Icons.logout_rounded, size: 20),
            onPressed: () async {
              final ok = await showConfirmDialog(
                context,
                title: 'Sign Out?',
                message: 'Return to the sign-in screen?',
                confirmLabel: 'Sign Out',
              );
              if (ok && context.mounted) {
                await ref.read(profileProvider.notifier).logoutDemo();
                if (context.mounted) context.go('/login');
              }
            },
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: isLoading
          ? const DashboardSkeleton()
          : ListView(
              padding: const EdgeInsets.only(bottom: 24),
              children: [
                // Gradient Net Position Hero
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                  child: Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? const [Color(0xFF134E4A), Color(0xFF0F172A)]
                            : const [Color(0xFF0F766E), Color(0xFF064E3B)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.22),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Net Position',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12.5,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                summary.netPosition >= Decimal.zero
                                    ? 'Net Receivable'
                                    : 'Net Payable',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          AppFormatters.formatCurrency(
                            summary.netPosition,
                            currencyCode: currency,
                            showSign: true,
                          ),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                            fontFeatures: [FontFeature.tabularFigures()],
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _HeroColumn(
                                label: 'To Receive',
                                value: AppFormatters.formatCurrency(
                                  summary.totalReceivable,
                                  currencyCode: currency,
                                ),
                                color: const Color(0xFF6EE7B7),
                              ),
                            ),
                            Container(
                              width: 1,
                              height: 28,
                              color: Colors.white12,
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _HeroColumn(
                                label: 'To Pay',
                                value: AppFormatters.formatCurrency(
                                  summary.totalPayable,
                                  currencyCode: currency,
                                ),
                                color: const Color(0xFFFDA4AF),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),

                // Quick Actions with subtle gradient icons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _QuickActionTile(
                        icon: Icons.north_east_rounded,
                        label: 'Lend',
                        colors: const [Color(0xFF059669), Color(0xFF047857)],
                        onTap: () => context.push('/lending/create'),
                      ),
                      _QuickActionTile(
                        icon: Icons.south_west_rounded,
                        label: 'Borrow',
                        colors: const [Color(0xFFE11D48), Color(0xFFBE123C)],
                        onTap: () => context.push('/borrowing/create'),
                      ),
                      _QuickActionTile(
                        icon: Icons.group_outlined,
                        label: 'Shared',
                        colors: const [Color(0xFF0D9488), Color(0xFF0F766E)],
                        onTap: () => context.push('/splits/create'),
                      ),
                      _QuickActionTile(
                        icon: Icons.payments_outlined,
                        label: 'Settle',
                        colors: const [Color(0xFF0284C7), Color(0xFF0369A1)],
                        onTap: () => context.push('/repayments/add'),
                      ),
                    ],
                  ),
                ),

                if (summary.overdueCount > 0 ||
                    summary.upcomingDueCount > 0) ...[
                  const SizedBox(height: 14),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: InkWell(
                      onTap: () => context.push('/transactions'),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color:
                              (summary.overdueCount > 0
                                      ? AppColors.overdue
                                      : AppColors.warning)
                                  .withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              summary.overdueCount > 0
                                  ? Icons.error_outline_rounded
                                  : Icons.schedule_rounded,
                              size: 18,
                              color: summary.overdueCount > 0
                                  ? AppColors.overdue
                                  : AppColors.warning,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${summary.overdueCount} overdue • ${summary.upcomingDueCount} due within 14 days',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12.5,
                                ),
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 18),
                const SectionHeader(
                  title: 'Balances Breakdown',
                  padding: EdgeInsets.symmetric(horizontal: 16),
                ),
                const SizedBox(height: 8),

                FlatSection(
                  dividerIndent: 16,
                  children: [
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _BalanceCell(
                              label: 'Total Lent',
                              value: AppFormatters.formatCurrency(
                                summary.totalLentPrincipal,
                                currencyCode: currency,
                              ),
                              sub:
                                  'Rec: ${AppFormatters.formatCompactCurrency(summary.principalReceivable, currencyCode: currency)}',
                              onTap: () => context.go('/lending'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _BalanceCell(
                              label: 'Total Borrowed',
                              value: AppFormatters.formatCurrency(
                                summary.totalBorrowedPrincipal,
                                currencyCode: currency,
                              ),
                              sub:
                                  'Pay: ${AppFormatters.formatCompactCurrency(summary.principalPayable, currencyCode: currency)}',
                              onTap: () => context.go('/borrowing'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _BalanceCell(
                              label: 'Interest Receivable',
                              value: AppFormatters.formatCurrency(
                                summary.interestReceivable,
                                currencyCode: currency,
                              ),
                              valueColor: AppColors.lent,
                              onTap: () => context.push('/reports/interest'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _BalanceCell(
                              label: 'Interest Payable',
                              value: AppFormatters.formatCurrency(
                                summary.interestPayable,
                                currencyCode: currency,
                              ),
                              valueColor: AppColors.borrowed,
                              onTap: () => context.push('/reports/interest'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: _BalanceCell(
                              label: 'Repayments In',
                              value: AppFormatters.formatCurrency(
                                summary.totalRepaymentsReceived,
                                currencyCode: currency,
                              ),
                              onTap: () => context.push('/repayments'),
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _BalanceCell(
                              label: 'Shared Receivable',
                              value: AppFormatters.formatCurrency(
                                summary.splitReceivable,
                                currencyCode: currency,
                              ),
                              onTap: () => context.go('/splits'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _HeroColumn extends StatelessWidget {
  const _HeroColumn({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.white60, fontSize: 11.5),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          style: TextStyle(
            color: color,
            fontSize: 15.5,
            fontWeight: FontWeight.w700,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final List<Color> colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: Colors.white),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BalanceCell extends StatelessWidget {
  const _BalanceCell({
    required this.label,
    required this.value,
    this.sub,
    this.valueColor,
    required this.onTap,
  });

  final String label;
  final String value;
  final String? sub;
  final Color? valueColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              color: isDark
                  ? AppColors.darkTextSecondary
                  : AppColors.lightTextSecondary,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            value,
            style: TextStyle(
              fontSize: 16.5,
              fontWeight: FontWeight.w700,
              color: valueColor,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
          if (sub != null) ...[
            const SizedBox(height: 2),
            Text(
              sub!,
              style: TextStyle(
                fontSize: 11,
                color: isDark
                    ? AppColors.darkTextMuted
                    : AppColors.lightTextMuted,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
