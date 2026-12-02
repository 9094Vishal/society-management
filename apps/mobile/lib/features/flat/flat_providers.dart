import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final unitPeopleProvider = FutureProvider.autoDispose.family<List<UnitPerson>, String>(
    (ref, unitId) => ref.watch(residentRepositoryProvider).people(unitId));

final vehiclesProvider = FutureProvider.autoDispose.family<List<Vehicle>, String>(
    (ref, unitId) => ref.watch(residentRepositoryProvider).vehicles(unitId));

final petsProvider =
    FutureProvider.autoDispose.family<List<Pet>, String>((ref, unitId) => ref.watch(residentRepositoryProvider).pets(unitId));

final directorySettingsProvider = FutureProvider.autoDispose.family<DirectorySettings, String>(
    (ref, membershipId) => ref.watch(residentRepositoryProvider).directorySettings(membershipId));

final directoryProvider = FutureProvider.autoDispose.family<List<DirectoryEntry>, String>(
    (ref, societyId) => ref.watch(residentRepositoryProvider).directory(societyId));

/// Runs a change, shows [success] or the reason it failed. Returns true on success.
Future<bool> runAction(BuildContext context, Future<void> Function() action, {String? success}) async {
  final messenger = ScaffoldMessenger.of(context);
  final t = AppLocalizations.of(context);
  try {
    await action();
    if (success != null) messenger..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(success)));
    return true;
  } on SocietyRepositoryException catch (e) {
    messenger..hideCurrentSnackBar()..showSnackBar(SnackBar(content: Text(t.actionFailed(e.message))));
    return false;
  }
}

final passesProvider = FutureProvider.autoDispose.family<List<VisitorPass>, String>(
    (ref, unitId) => ref.watch(residentRepositoryProvider).passes(unitId));

final deliveryRuleProvider = FutureProvider.autoDispose.family<DeliveryRule, String>(
    (ref, unitId) => ref.watch(residentRepositoryProvider).deliveryRule(unitId));

final dailyHelpProvider = FutureProvider.autoDispose.family<List<Staff>, String>(
    (ref, unitId) => ref.watch(residentRepositoryProvider).dailyHelp(unitId));

final attendanceProvider = FutureProvider.autoDispose.family<List<Visit>, String>(
    (ref, staffId) => ref.watch(residentRepositoryProvider).attendance(staffId));

final emergencyContactsProvider = FutureProvider.autoDispose<List<EmergencyContact>>(
    (ref) => ref.watch(residentRepositoryProvider).emergencyContacts());
