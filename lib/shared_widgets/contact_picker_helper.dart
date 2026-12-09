import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../core/theme/app_colors.dart';
import '../models/person.dart';
import '../providers/app_providers.dart';
import 'common_widgets.dart';

const List<int> _contactAvatarPalette = [
  0xFF0F766E,
  0xFF0369A1,
  0xFFB45309,
  0xFF7C3AED,
  0xFF047857,
  0xFFBE123C,
];

/// Opens the device's system Contacts picker, imports the selected contact
/// into [peopleProvider], and returns the imported [Person] (or null if cancelled).
Future<Person?> importSystemContact(
  BuildContext context,
  WidgetRef ref,
) async {
  final messenger = ScaffoldMessenger.of(context);
  bool granted = false;
  try {
    granted = await FlutterContacts.requestPermission(readonly: true);
  } catch (_) {
    granted = false;
  }

  if (!granted) {
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Contacts permission is required to import contacts.'),
      ),
    );
    return null;
  }

  final contacts = await FlutterContacts.getContacts(withProperties: true);
  if (!context.mounted) return null;

  final existingPhones = ref
      .read(peopleProvider)
      .map((p) => p.phone.replaceAll(RegExp(r'\s+'), ''))
      .toSet();

  final available = contacts.where((c) {
    if (c.phones.isEmpty) return false;
    final normalized = c.phones.first.number.replaceAll(RegExp(r'\s+'), '');
    return !existingPhones.contains(normalized);
  }).toList();

  var query = '';
  Person? imported;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
    ),
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setModalState) {
        final filtered = query.isEmpty
            ? available
            : available.where((c) {
                final name = c.displayName.toLowerCase();
                final phone = c.phones.isNotEmpty ? c.phones.first.number : '';
                return name.contains(query) || phone.contains(query);
              }).toList();

        return SafeArea(
          top: false,
          maintainBottomViewPadding: true,
          child: Padding(
            padding: EdgeInsets.only(
              bottom: MediaQuery.viewInsetsOf(ctx).bottom,
            ),
            child: DraggableScrollableSheet(
              expand: false,
              initialChildSize: 0.65,
              minChildSize: 0.4,
              maxChildSize: 0.9,
              builder: (ctx, scrollCtrl) => Column(
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 36,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey.withValues(alpha: 0.35),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  const Padding(
                    padding: EdgeInsets.fromLTRB(16, 14, 16, 8),
                    child: Row(
                      children: [
                        Icon(
                          Icons.contacts_outlined,
                          size: 19,
                          color: AppColors.primary,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'Import from System Contacts',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
                    child: SearchField(
                      hint: 'Search system contacts',
                      onChanged: (v) =>
                          setModalState(() => query = v.trim().toLowerCase()),
                    ),
                  ),
                  const Divider(height: 1),
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(
                            child: Text(
                              'No new contacts available to import.',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 13,
                              ),
                            ),
                          )
                        : ListView.separated(
                            controller: scrollCtrl,
                            itemCount: filtered.length,
                            separatorBuilder: (_, _) =>
                                const Divider(height: 1, indent: 64),
                            itemBuilder: (ctx, i) {
                              final c = filtered[i];
                              final phone = c.phones.first.number;
                              final email = c.emails.isNotEmpty
                                  ? c.emails.first.address
                                  : '';
                              final color =
                                  _contactAvatarPalette[i %
                                      _contactAvatarPalette.length];
                              final preview = Person(
                                id: 'preview-$i',
                                name: c.displayName,
                                phone: phone,
                                email: email,
                                relation: PersonRelation.friend,
                                avatarColorValue: color,
                                createdAt: DateTime.now(),
                              );
                              return ListTile(
                                leading: PersonAvatar(person: preview),
                                title: Text(
                                  c.displayName,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                  ),
                                ),
                                subtitle: Text(
                                  phone,
                                  style: const TextStyle(fontSize: 12),
                                ),
                                trailing: TextButton(
                                  onPressed: () async {
                                    final person = Person(
                                      id: const Uuid().v4(),
                                      name: c.displayName,
                                      phone: phone,
                                      email: email,
                                      relation: PersonRelation.friend,
                                      avatarColorValue: color,
                                      createdAt: DateTime.now(),
                                    );
                                    await ref
                                        .read(peopleProvider.notifier)
                                        .add(person);
                                    imported = person;
                                    if (ctx.mounted) Navigator.of(ctx).pop();
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          '${c.displayName} imported from contacts',
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text('Import'),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    ),
  );

  return imported;
}
