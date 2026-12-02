import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'new_visitor_screen.dart';

/// Vehicle in or out with the number typed by the guard (FR-GATE-08).
/// Residents' registered vehicles are recognised on the device, so this
/// works offline; unknown vehicles are logged too, or sent to the visitor flow.
class VehicleScreen extends ConsumerStatefulWidget {
  const VehicleScreen({super.key});

  @override
  ConsumerState<VehicleScreen> createState() => _VehicleScreenState();
}

class _VehicleScreenState extends ConsumerState<VehicleScreen> {
  final _number = TextEditingController();
  String? _normalised;
  bool _invalid = false;

  @override
  void dispose() {
    _number.dispose();
    super.dispose();
  }

  void _check() => setState(() {
        _normalised = normalizeVehicleNumber(_number.text);
        _invalid = _normalised == null;
      });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final society = ref.watch(activeMembershipProvider)!.societyId;
    final gateState = ref.watch(gateOfflineProvider(society));
    final gate = ref.read(gateOfflineProvider(society).notifier);
    final known = _normalised == null ? null : gate.knownVehicle(_normalised!);
    final refusal = gate.refusal(null, vehicle: true);

    Future<void> log(bool checkIn) async {
      final navigator = Navigator.of(context);
      final messenger = ScaffoldMessenger.of(context);
      await gate.logVehicle(_normalised!, checkIn: checkIn);
      navigator.pop();
      final shown = formatVehicleNumber(_normalised!);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(checkIn ? t.vehicleLoggedIn(shown) : t.vehicleLoggedOut(shown))));
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.guardVehicle)),
      body: ListView(
        padding: const EdgeInsets.all(AanganSpace.lg),
        children: [
          if (refusal != null && gateState.gate != null)
            Text(t.gateRefusalText(gateState.gate!, refusal),
                key: const Key('vehicle-refused'), style: const TextStyle(color: AanganColors.danger, fontSize: 18)),
          TextField(
            key: const Key('vehicle-number'),
            controller: _number,
            textCapitalization: TextCapitalization.characters,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: 2),
            decoration: InputDecoration(labelText: t.vehicleNumber, hintText: 'MH 12 AB 1234'),
            onChanged: (_) => setState(() => _normalised = null),
            onSubmitted: (_) => _check(),
          ),
          const SizedBox(height: AanganSpace.md),
          OutlinedButton(key: const Key('vehicle-check'), onPressed: _check, child: Text(t.verify)),
          if (_invalid) Text(t.vehicleInvalid, style: const TextStyle(color: AanganColors.danger)),
          if (_normalised != null) ...[
            const SizedBox(height: AanganSpace.lg),
            Text(formatVehicleNumber(_normalised!), style: Theme.of(context).textTheme.headlineSmall),
            Text(
              known == null ? t.vehicleUnknown : t.vehicleResident(known.unitLabel),
              key: const Key('vehicle-status'),
              style: TextStyle(color: known == null ? AanganColors.warning : AanganColors.success, fontSize: 18),
            ),
            const SizedBox(height: AanganSpace.lg),
            Row(children: [
              Expanded(
                child: FilledButton(
                  key: const Key('vehicle-in'),
                  onPressed: refusal == null ? () => log(true) : null,
                  child: Text(t.vehicleIn, style: const TextStyle(fontSize: 18)),
                ),
              ),
              const SizedBox(width: AanganSpace.md),
              Expanded(
                child: OutlinedButton(
                  key: const Key('vehicle-out'),
                  onPressed: refusal == null ? () => log(false) : null,
                  child: Text(t.vehicleOut, style: const TextStyle(fontSize: 18)),
                ),
              ),
            ]),
            if (known == null) ...[
              const SizedBox(height: AanganSpace.md),
              TextButton.icon(
                key: const Key('vehicle-as-visitor'),
                onPressed: () => Navigator.of(context).pushReplacement(MaterialPageRoute<void>(
                    builder: (_) => NewVisitorScreen(kind: VisitKind.cab, vehicleNumber: _normalised))),
                icon: const Icon(Icons.person_add_alt_1),
                label: Text(t.logAsVisitor),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
