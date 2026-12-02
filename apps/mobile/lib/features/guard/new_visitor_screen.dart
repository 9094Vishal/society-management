import 'package:aangan_core/aangan_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

/// Takes a visitor photo. Behind a provider so tests can stand in for the camera.
abstract interface class PhotoCapture {
  /// JPEG bytes, or null if the guard cancelled.
  Future<List<int>?> take();
}

class CameraPhotoCapture implements PhotoCapture {
  @override
  Future<List<int>?> take() async {
    // Small and compressed: a face is enough, and the bucket caps files at 512 KB.
    final file = await ImagePicker().pickImage(source: ImageSource.camera, maxWidth: 800, imageQuality: 70);
    return file?.readAsBytes();
  }
}

final photoCaptureProvider = Provider<PhotoCapture>((_) => CameraPhotoCapture());

final _unitsProvider = FutureProvider.autoDispose.family<List<UnitOption>, String>(
    (ref, societyId) => ref.watch(gateRepositoryProvider).units(societyId));

/// Guard logs a walk-in visitor (FR-GATE-02). Kept to three taps for the
/// usual case: purpose, flat, send (NFR-18). Name is typed; photo, phone
/// and vehicle are optional.
class NewVisitorScreen extends ConsumerStatefulWidget {
  const NewVisitorScreen({super.key, this.kind = VisitKind.guest, this.vehicleNumber});
  final VisitKind kind;

  /// Pre-filled when the guard came from the vehicle screen.
  final String? vehicleNumber;

  @override
  ConsumerState<NewVisitorScreen> createState() => _NewVisitorScreenState();
}

class _NewVisitorScreenState extends ConsumerState<NewVisitorScreen> {
  final _name = TextEditingController();
  final _phone = TextEditingController();
  late final _vehicle = TextEditingController(text: widget.vehicleNumber == null ? '' : formatVehicleNumber(widget.vehicleNumber!));
  final _search = TextEditingController();
  late VisitKind _kind = widget.kind;
  UnitOption? _unit;
  List<int>? _photo;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    for (final c in [_name, _phone, _vehicle, _search]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _send() async {
    final t = AppLocalizations.of(context);
    final membership = ref.read(activeMembershipProvider)!;
    if (_unit == null) return setState(() => _error = t.chooseFlatFirst);
    if (_name.text.trim().isEmpty) return setState(() => _error = '${t.visitorName}: ${t.requiredField}');
    final phone = _phone.text.trim().isEmpty ? null : normalizeIndianMobile(_phone.text);
    if (_phone.text.trim().isNotEmpty && phone == null) return setState(() => _error = t.invalidPhone);
    final vehicle = _vehicle.text.trim().isEmpty ? null : normalizeVehicleNumber(_vehicle.text);
    if (_vehicle.text.trim().isNotEmpty && vehicle == null) return setState(() => _error = t.vehicleInvalid);
    final gateState = ref.read(gateOfflineProvider(membership.societyId));
    final refusal = gateState.gate?.refuses(_kind, vehicle: vehicle != null);
    if (refusal != null) return setState(() => _error = t.gateRefusalText(gateState.gate!, refusal, kind: _kind));

    setState(() {
      _busy = true;
      _error = null;
    });
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(gateOfflineProvider(membership.societyId).notifier).logVisit(NewVisit(
            societyId: membership.societyId,
            unitId: _unit!.id,
            visitorName: _name.text.trim(),
            kind: _kind,
            visitorPhone: phone,
            purpose: t.visitKindName(_kind),
            vehicleNumber: vehicle,
            photoJpeg: _photo,
            gateId: gateState.gateId,
          ));
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(t.requestSent(_unit!.label))));
    } on SocietyRepositoryException catch (e) {
      setState(() => _error = t.actionFailed(e.message));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final societyId = ref.watch(activeMembershipProvider)?.societyId ?? '';
    final units = ref.watch(_unitsProvider(societyId)).value ?? const [];
    final query = _search.text.trim().toLowerCase().replaceAll(' ', '');
    final matches = units.where((u) => u.label.toLowerCase().replaceAll('-', '').contains(query.replaceAll('-', ''))).take(24);
    const gap = SizedBox(height: AanganSpace.lg);

    return Scaffold(
      appBar: AppBar(title: Text(t.guardNewVisitor)),
      body: ListView(
        padding: const EdgeInsets.all(AanganSpace.lg),
        children: [
          Text(t.purposeLabel, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AanganSpace.sm),
          Wrap(spacing: AanganSpace.sm, runSpacing: AanganSpace.sm, children: [
            for (final k in const [VisitKind.guest, VisitKind.delivery, VisitKind.cab, VisitKind.service])
              ChoiceChip(
                key: Key('kind-${k.name}'),
                label: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AanganSpace.sm, vertical: AanganSpace.xs),
                  child: Text(t.visitKindName(k), style: const TextStyle(fontSize: 18)),
                ),
                selected: _kind == k,
                onSelected: (_) => setState(() => _kind = k),
              ),
          ]),
          gap,
          Text(t.whichFlat, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AanganSpace.sm),
          TextField(
            key: const Key('flat-search'),
            controller: _search,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: t.searchFlat, prefixIcon: const Icon(Icons.search)),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AanganSpace.sm),
          Wrap(spacing: AanganSpace.sm, runSpacing: AanganSpace.sm, children: [
            for (final u in matches)
              ChoiceChip(
                key: Key('flat-${u.label}'),
                label: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AanganSpace.sm, vertical: AanganSpace.xs),
                  child: Text(u.label, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                ),
                selected: _unit?.id == u.id,
                onSelected: (_) => setState(() => _unit = u),
              ),
          ]),
          gap,
          TextField(
            key: const Key('visitor-name'),
            controller: _name,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: t.visitorName),
          ),
          gap,
          Row(children: [
            Expanded(
              child: TextField(
                key: const Key('visitor-phone'),
                controller: _phone,
                keyboardType: TextInputType.phone,
                inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9 +]'))],
                decoration: InputDecoration(labelText: t.visitorPhoneOptional),
              ),
            ),
            const SizedBox(width: AanganSpace.md),
            OutlinedButton.icon(
              key: const Key('take-photo'),
              onPressed: () async {
                final photo = await ref.read(photoCaptureProvider).take();
                if (photo != null) setState(() => _photo = photo);
              },
              icon: Icon(_photo == null ? Icons.photo_camera_outlined : Icons.check_circle, color: _photo == null ? null : AanganColors.success),
              label: Text(_photo == null ? t.takePhoto : t.retakePhoto),
            ),
          ]),
          gap,
          TextField(
            controller: _vehicle,
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(labelText: t.vehicleOptional),
          ),
          if (_error != null) ...[
            gap,
            Text(_error!, style: const TextStyle(color: AanganColors.danger, fontSize: 16)),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AanganSpace.lg),
          child: FilledButton.icon(
            key: const Key('send-visit'),
            onPressed: _busy ? null : _send,
            icon: const Icon(Icons.send),
            label: Text(t.sendForApproval, style: const TextStyle(fontSize: 18)),
          ),
        ),
      ),
    );
  }
}
