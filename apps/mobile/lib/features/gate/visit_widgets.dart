import 'dart:typed_data';

import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

final societyVisitsProvider = StreamProvider.autoDispose.family<List<Visit>, String>(
    (ref, societyId) => ref.watch(gateRepositoryProvider).watchSocietyVisits(societyId));

final unitVisitsProvider = StreamProvider.autoDispose.family<List<Visit>, String>(
    (ref, unitId) => ref.watch(gateRepositoryProvider).watchUnitVisits(unitId));

final _photoProvider =
    FutureProvider.autoDispose.family<Uint8List?, String>((ref, path) => ref.watch(gateRepositoryProvider).photo(path));

/// The visitor's photo, or an icon for the kind of visit.
class VisitAvatar extends ConsumerWidget {
  const VisitAvatar({super.key, required this.visit, this.size = 48});
  final Visit visit;
  final double size;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = visit.photoPath == null ? null : ref.watch(_photoProvider(visit.photoPath!)).value;
    return ClipRRect(
      borderRadius: BorderRadius.circular(AanganRadius.md),
      child: Container(
        width: size,
        height: size,
        color: AanganColors.brandTint,
        child: bytes != null
            // A damaged or half-uploaded photo falls back to the icon.
            ? Image.memory(bytes, fit: BoxFit.cover, errorBuilder: (_, _, _) => _icon())
            : _icon(),
      ),
    );
  }

  Widget _icon() => Icon(
                switch (visit.kind) {
                  VisitKind.delivery => Icons.local_shipping_outlined,
                  VisitKind.cab => Icons.local_taxi_outlined,
                  VisitKind.service => Icons.handyman_outlined,
                  VisitKind.dailyHelp => Icons.badge_outlined,
                  VisitKind.guest => Icons.person_outline,
                },
                color: AanganColors.brand,
                size: size * 0.55,
              );
}

class VisitStatusBadge extends StatelessWidget {
  const VisitStatusBadge({super.key, required this.status});
  final VisitStatus status;

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final (fg, bg) = switch (status) {
      VisitStatus.pending => (AanganColors.warning, AanganColors.warningSurface),
      VisitStatus.approved || VisitStatus.inside || VisitStatus.leftAtGate => (AanganColors.success, const Color(0xFFE5F4E4)),
      VisitStatus.denied => (AanganColors.danger, const Color(0xFFFBEBEB)),
      VisitStatus.exited || VisitStatus.expired => (AanganColors.ink2, AanganColors.background),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AanganSpace.sm, vertical: 2),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AanganRadius.sm)),
      child: Text(t.visitStatusName(status), style: TextStyle(color: fg, fontWeight: FontWeight.w600)),
    );
  }
}

String visitTime(BuildContext context, DateTime time) =>
    DateFormat.jm(Localizations.localeOf(context).toLanguageTag()).format(time);
