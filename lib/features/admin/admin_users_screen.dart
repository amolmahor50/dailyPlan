import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../models/app_settings.dart';
import '../../providers/app_providers.dart';
import '../../shared_widgets/common_widgets.dart';

class AdminUsersScreen extends ConsumerStatefulWidget {
  const AdminUsersScreen({super.key});

  @override
  ConsumerState<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends ConsumerState<AdminUsersScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => ref.read(adminUsersProvider.notifier).load());
  }

  Future<void> _showCreateUserDialog() async {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final emailCtrl = TextEditingController();
    final passwordCtrl = TextEditingController();
    var selectedRole = AppRole.user;
    var isCreating = false;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: const Text('Create User'),
          content: Form(
            key: formKey,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameCtrl,
                    decoration: const InputDecoration(labelText: 'Full Name *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Enter name' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    decoration: const InputDecoration(labelText: 'Email *'),
                    validator: (v) => (v == null || !v.contains('@'))
                        ? 'Enter valid email'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: passwordCtrl,
                    obscureText: true,
                    decoration: const InputDecoration(labelText: 'Password *'),
                    validator: (v) => (v == null || v.length < 6)
                        ? 'Minimum 6 characters'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<AppRole>(
                    initialValue: selectedRole,
                    decoration: const InputDecoration(labelText: 'Role'),
                    items: const [
                      DropdownMenuItem(
                        value: AppRole.user,
                        child: Text('User'),
                      ),
                      DropdownMenuItem(
                        value: AppRole.admin,
                        child: Text('Admin'),
                      ),
                    ],
                    onChanged: (r) {
                      if (r != null) setDialogState(() => selectedRole = r);
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: isCreating ? null : () => Navigator.of(ctx).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: isCreating
                  ? null
                  : () async {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      setDialogState(() => isCreating = true);
                      try {
                        await ref
                            .read(adminUsersProvider.notifier)
                            .createUser(
                              name: nameCtrl.text.trim(),
                              email: emailCtrl.text.trim(),
                              password: passwordCtrl.text,
                              appRole: selectedRole,
                            );
                        if (ctx.mounted) Navigator.of(ctx).pop();
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('User created successfully.'),
                            ),
                          );
                        }
                      } catch (e) {
                        setDialogState(() => isCreating = false);
                        if (mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('Failed: $e')),
                          );
                        }
                      }
                    },
              child: isCreating
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileProvider);
    final usersState = ref.watch(adminUsersProvider);

    if (!profile.isAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Admin Access')),
        body: const Center(
          child: Text('Only administrators can manage users.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Users'),
        actions: [
          IconButton(
            tooltip: 'Create User',
            icon: const Icon(Icons.person_add_alt_1_rounded, size: 20),
            onPressed: _showCreateUserDialog,
          ),
          IconButton(
            tooltip: 'Refresh',
            icon: const Icon(Icons.refresh_rounded, size: 20),
            onPressed: () => ref.read(adminUsersProvider.notifier).load(),
          ),
        ],
      ),
      body: usersState.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '$err',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () => ref.read(adminUsersProvider.notifier).load(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          ),
        ),
        data: (users) {
          if (users.isEmpty) {
            return const Center(child: Text('No users found.'));
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(0, 12, 0, 84),
            children: [
              SectionHeader(
                title: 'Registered Users (${users.length})',
                padding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              const SizedBox(height: 8),
              FlatSection(
                dividerIndent: 16,
                children: [
                  for (final user in users) _UserAccessTile(user: user),
                ],
              ),
            ],
          );
        },
      ),
      floatingActionButton: CompactAddButton(
        tooltip: 'Create User',
        onPressed: _showCreateUserDialog,
      ),
    );
  }
}

class _UserAccessTile extends ConsumerWidget {
  const _UserAccessTile({required this.user});

  final UserProfile user;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isPrimaryAdmin =
        user.email.trim().toLowerCase() == 'amolmahor50@gmail.com';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.name.isNotEmpty ? user.name : user.email,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      user.email,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              CompactSwitch(
                value: user.isActive,
                onChanged: isPrimaryAdmin
                    ? (_) {}
                    : (val) {
                        ref
                            .read(adminUsersProvider.notifier)
                            .updateAccess(
                              userId: user.id,
                              appRole: user.appRole,
                              isActive: val,
                            );
                      },
              ),
            ],
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<AppRole>(
            key: ValueKey('role_${user.id}_${user.appRole.name}'),
            initialValue: user.appRole,
            isDense: true,
            decoration: const InputDecoration(
              labelText: 'Role',
              contentPadding: EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: AppRole.admin,
                child: Text('Admin', style: TextStyle(fontSize: 13)),
              ),
              DropdownMenuItem(
                value: AppRole.user,
                child: Text('User', style: TextStyle(fontSize: 13)),
              ),
            ],
            onChanged: isPrimaryAdmin
                ? null
                : (role) {
                    if (role == null) return;
                    ref
                        .read(adminUsersProvider.notifier)
                        .updateAccess(
                          userId: user.id,
                          appRole: role,
                          isActive: user.isActive,
                        );
                  },
          ),
          if (isPrimaryAdmin) ...[
            const SizedBox(height: 6),
            const Text(
              'Primary Admin (Full Access)',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
