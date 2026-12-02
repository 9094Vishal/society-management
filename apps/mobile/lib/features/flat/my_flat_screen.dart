import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'daily_help.dart';
import 'flat_forms.dart';
import 'flat_providers.dart';

/// The resident's flat: people, vehicles, pets and directory privacy
/// (FR-RES-01/02/03).
class MyFlatScreen extends ConsumerWidget {
  const MyFlatScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final m = ref.watch(activeMembershipProvider);
    if (m == null || m.unitId == null) return const SizedBox.shrink();
    final unitId = m.unitId!;
    final canAdd = rolesICanAdd(m.role).where((r) => r != MemberRole.owner).toList();

    return Scaffold(
      appBar: AppBar(title: Text('${t.myFlat} · ${m.unitLabel ?? ''}')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: AanganSpace.xxl),
        children: [
          _Section(
            title: t.sectionPeople,
            action: canAdd.isEmpty
                ? null
                : TextButton.icon(
                    key: const Key('add-person'),
                    onPressed: () => showAddPersonSheet(context, ref, unitId: unitId, roles: canAdd),
                    icon: const Icon(Icons.person_add_alt),
                    label: Text(t.addPerson),
                  ),
          ),
          _AsyncList(
            value: ref.watch(unitPeopleProvider(unitId)),
            empty: '',
            builder: (p) => _PersonTile(person: p, unitId: unitId),
          ),
          _Section(
            title: t.sectionVehicles,
            action: TextButton.icon(
              key: const Key('add-vehicle'),
              onPressed: () => showAddVehicleSheet(context, ref, societyId: m.societyId, unitId: unitId),
              icon: const Icon(Icons.add),
              label: Text(t.addVehicle),
            ),
          ),
          _AsyncList(
            value: ref.watch(vehiclesProvider(unitId)),
            empty: t.noVehicles,
            builder: (v) => ListTile(
              leading: Icon(switch (v.kind) {
                VehicleKind.car => Icons.directions_car_outlined,
                VehicleKind.twoWheeler => Icons.two_wheeler,
                VehicleKind.other => Icons.local_shipping_outlined,
              }),
              title: Text(formatVehicleNumber(v.number), style: const TextStyle(fontWeight: FontWeight.w600)),
              subtitle: Text([t.vehicleKindName(v.kind), v.makeModel, v.colour, v.parkingSlot]
                  .whereType<String>()
                  .where((s) => s.isNotEmpty)
                  .join(' · ')),
              trailing: IconButton(
                tooltip: t.remove,
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  if (await runAction(context, () => ref.read(residentRepositoryProvider).deleteVehicle(v.id))) {
                    ref.invalidate(vehiclesProvider(unitId));
                  }
                },
              ),
            ),
          ),
          _Section(
            title: t.sectionPets,
            action: TextButton.icon(
              key: const Key('add-pet'),
              onPressed: () => showAddPetSheet(context, ref, societyId: m.societyId, unitId: unitId),
              icon: const Icon(Icons.add),
              label: Text(t.addPet),
            ),
          ),
          _AsyncList(
            value: ref.watch(petsProvider(unitId)),
            empty: t.noPets,
            builder: (p) => ListTile(
              leading: const Icon(Icons.pets_outlined),
              title: Text(p.name),
              subtitle: Text([t.speciesName(p.species), p.breed].whereType<String>().join(' · ')),
              trailing: IconButton(
                tooltip: t.remove,
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  if (await runAction(context, () => ref.read(residentRepositoryProvider).deletePet(p.id))) {
                    ref.invalidate(petsProvider(unitId));
                  }
                },
              ),
            ),
          ),
          _Section(title: t.deliveriesTitle),
          DeliveryRuleSection(unitId: unitId, canChange: m.role == MemberRole.owner || m.role == MemberRole.tenant),
          _Section(
            title: t.dailyHelpTitle,
            action: TextButton.icon(
              key: const Key('add-staff'),
              onPressed: () => showAddDailyHelpSheet(context, unitId: unitId),
              icon: const Icon(Icons.add),
              label: Text(t.addDailyHelp),
            ),
          ),
          DailyHelpSection(unitId: unitId),
          _Section(
            title: t.emergencyContacts,
            action: (ref.watch(emergencyContactsProvider).value?.length ?? 0) >= 3
                ? null
                : TextButton.icon(
                    key: const Key('add-contact'),
                    onPressed: () => showAddContactSheet(context),
                    icon: const Icon(Icons.add),
                    label: Text(t.addContact),
                  ),
          ),
          const EmergencyContactsSection(),
          _Section(title: t.sectionPrivacy),
          _PrivacySettings(membershipId: m.id),
          ListTile(
            key: const Key('open-directory'),
            leading: const Icon(Icons.contacts_outlined),
            title: Text(t.societyDirectory),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => context.push('/resident/directory'),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, this.action});
  final String title;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AanganSpace.lg, AanganSpace.xl, AanganSpace.sm, AanganSpace.xs),
        child: Row(children: [
          Expanded(child: Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700))),
          ?action,
        ]),
      );
}

class _AsyncList<T> extends StatelessWidget {
  const _AsyncList({required this.value, required this.empty, required this.builder});
  final AsyncValue<List<T>> value;
  final String empty;
  final Widget Function(T item) builder;

  @override
  Widget build(BuildContext context) => switch (value) {
        AsyncData(:final value) when value.isEmpty => Padding(
            padding: const EdgeInsets.symmetric(horizontal: AanganSpace.lg),
            child: Text(empty, style: const TextStyle(color: AanganColors.ink3)),
          ),
        AsyncData(:final value) => Column(children: [for (final item in value) builder(item)]),
        AsyncError() => Padding(
            padding: const EdgeInsets.symmetric(horizontal: AanganSpace.lg),
            child: Text(AppLocalizations.of(context).loadFailed, style: const TextStyle(color: AanganColors.danger)),
          ),
        _ => const Padding(padding: EdgeInsets.all(AanganSpace.lg), child: LinearProgressIndicator()),
      };
}

class _PersonTile extends ConsumerWidget {
  const _PersonTile({required this.person, required this.unitId});
  final UnitPerson person;
  final String unitId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final p = person;
    final name = (p.fullName?.isNotEmpty ?? false) ? p.fullName! : (p.phone ?? '');
    final status = switch (p.status) {
      InviteState.pending => t.statusInvited,
      InviteState.awaitingApproval => t.statusAwaiting,
      InviteState.active => null,
    };
    return ListTile(
      leading: CircleAvatar(
        backgroundColor: p.isInvite ? AanganColors.border : AanganColors.brandTint,
        foregroundColor: AanganColors.brand,
        child: Text(name.isEmpty ? '?' : name.characters.first.toUpperCase()),
      ),
      title: Text(p.isMe ? '$name (${t.you})' : name),
      subtitle: Text([t.roleName(p.role), ?status].join(' · '),
          style: TextStyle(color: p.status == InviteState.awaitingApproval ? AanganColors.warning : null)),
      trailing: p.canRemove && !p.isMe
          ? IconButton(
              tooltip: t.remove,
              icon: const Icon(Icons.person_remove_outlined),
              onPressed: () async {
                final ok = await showDialog<bool>(
                  context: context,
                  builder: (context) => AlertDialog(
                    content: Text(t.removePersonConfirm(name)),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context, false), child: Text(t.cancel)),
                      FilledButton(
                        key: const Key('confirm-remove'),
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(t.remove),
                      ),
                    ],
                  ),
                );
                if (ok != true || !context.mounted) return;
                final repo = ref.read(residentRepositoryProvider);
                if (await runAction(context, () => p.isInvite ? repo.cancelInvite(p.id) : repo.removeMember(p.id))) {
                  ref.invalidate(unitPeopleProvider(unitId));
                }
              },
            )
          : null,
    );
  }
}

class _PrivacySettings extends ConsumerWidget {
  const _PrivacySettings({required this.membershipId});
  final String membershipId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final settings = ref.watch(directorySettingsProvider(membershipId)).value;
    if (settings == null) return const SizedBox(height: AanganTouch.min);

    Future<void> update(DirectorySettings next) async {
      if (await runAction(context, () => ref.read(residentRepositoryProvider).setDirectorySettings(membershipId, next))) {
        ref.invalidate(directorySettingsProvider(membershipId));
      }
    }

    return Column(children: [
      SwitchListTile(
        key: const Key('list-me'),
        title: Text(t.directoryListMe),
        subtitle: Text(t.directoryListMeHelp),
        value: settings.listed,
        onChanged: (v) => update(DirectorySettings(listed: v, showPhone: v && settings.showPhone)),
      ),
      SwitchListTile(
        key: const Key('show-phone'),
        title: Text(t.directoryShowPhone),
        value: settings.showPhone,
        onChanged: settings.listed ? (v) => update(DirectorySettings(listed: true, showPhone: v)) : null,
      ),
    ]);
  }
}

/// Neighbours who chose to be listed (FR-RES-03).
class DirectoryScreen extends ConsumerWidget {
  const DirectoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final m = ref.watch(activeMembershipProvider);
    if (m == null) return const SizedBox.shrink();
    return Scaffold(
      appBar: AppBar(title: Text(t.societyDirectory)),
      body: switch (ref.watch(directoryProvider(m.societyId))) {
        AsyncData(:final value) when value.isEmpty =>
          Center(child: Padding(padding: const EdgeInsets.all(AanganSpace.xl), child: Text(t.directoryEmpty))),
        AsyncData(:final value) => ListView(children: [
            for (final e in value)
              ListTile(
                leading: CircleAvatar(
                  backgroundColor: AanganColors.brandTint,
                  foregroundColor: AanganColors.brand,
                  child: Text(e.fullName.isEmpty ? '?' : e.fullName.characters.first.toUpperCase()),
                ),
                title: Text(e.fullName),
                subtitle: Text('${e.unitLabel} · ${t.roleName(e.role)}'),
                trailing: e.phone == null ? null : Text(e.phone!),
              ),
          ]),
        AsyncError() => Center(child: Text(t.loadFailed)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}
