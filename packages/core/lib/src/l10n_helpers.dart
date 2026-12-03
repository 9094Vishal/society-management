import '../l10n/gen/app_localizations.dart';
import 'models/flat.dart';
import 'models/gates.dart';
import 'models/passes.dart';
import 'models/roles.dart';
import 'data/community_repository.dart';
import 'data/payment_repository.dart';
import 'models/visit.dart';

extension AanganLabels on AppLocalizations {
  String roleName(MemberRole role) => switch (role) {
        MemberRole.owner => roleOwner,
        MemberRole.tenant => roleTenant,
        MemberRole.family => roleFamily,
        MemberRole.guard => roleGuard,
        _ => roleResident,
      };

  String vehicleKindName(VehicleKind kind) => switch (kind) {
        VehicleKind.car => vehicleKindCar,
        VehicleKind.twoWheeler => vehicleKindTwoWheeler,
        VehicleKind.other => vehicleKindOther,
      };

  String speciesName(String species) => switch (species) {
        'dog' => speciesDog,
        'cat' => speciesCat,
        _ => speciesOther,
      };
}

extension VisitLabels on AppLocalizations {
  String visitKindName(VisitKind kind) => switch (kind) {
        VisitKind.guest => kindGuest,
        VisitKind.delivery => kindDelivery,
        VisitKind.cab => kindCab,
        VisitKind.service => kindService,
        VisitKind.dailyHelp => kindDailyHelp,
      };

  String visitStatusName(VisitStatus status) => switch (status) {
        VisitStatus.pending => statusWaiting,
        VisitStatus.approved => statusApproved,
        VisitStatus.denied => statusDenied,
        VisitStatus.leftAtGate => statusLeftAtGate,
        VisitStatus.inside => statusInside,
        VisitStatus.exited => statusExited,
        VisitStatus.expired => statusExpired,
      };

  String guardActionName(GuardAction action) => switch (action) {
        GuardAction.approvedByCall => actionApprovedByCall,
        GuardAction.deniedByCall => actionDeniedByCall,
        GuardAction.cancel => actionCancel,
        GuardAction.letIn => actionLetIn,
        GuardAction.exit => actionExit,
        GuardAction.parcelCollected => actionParcelCollected,
      };

  String serviceName(String service) => switch (service) {
        'maid' => serviceMaid,
        'cook' => serviceCook,
        'driver' => serviceDriver,
        'nanny' => serviceNanny,
        'car_cleaner' => serviceCarCleaner,
        _ => serviceOther,
      };

  String verificationName(PoliceVerification v) => switch (v) {
        PoliceVerification.notSubmitted => verificationNotSubmitted,
        PoliceVerification.submitted => verificationSubmitted,
        PoliceVerification.verified => verificationVerified,
        PoliceVerification.rejected => verificationRejected,
      };

  String deliveryRuleName(DeliveryRule r) => switch (r) {
        DeliveryRule.ask => ruleAsk,
        DeliveryRule.leaveAtGate => ruleLeaveAtGate,
        DeliveryRule.allowIn => ruleAllowIn,
      };
}

extension GateLabels on AppLocalizations {
  String alertKindName(AlertKind k) => switch (k) {
        AlertKind.sos => alertKindSos,
        AlertKind.medical => alertKindMedical,
        AlertKind.fire => alertKindFire,
        AlertKind.security => alertKindSecurity,
      };

  String gateKindName(String kind) => switch (kind) {
        'pedestrian' => gateKindPedestrian,
        'service' => gateKindService,
        'vehicle' => gateKindVehicle,
        _ => gateKindMain,
      };

  /// Why the device's gate refuses someone, in words.
  String gateRefusalText(Gate gate, GateRefusal refusal, {VisitKind? kind}) => switch (refusal) {
        GateRefusal.closed => gateRefusedClosed(gate.name),
        GateRefusal.kind => gateRefusedKind(gate.name, kind == null ? '' : visitKindName(kind)),
        GateRefusal.vehicles => gateRefusedVehicles(gate.name),
      };
}

extension PaymentLabels on AppLocalizations {
  String payMethodName(PayMethod m) => switch (m) {
        PayMethod.upi => methodUpi,
        PayMethod.card => methodCard,
        PayMethod.netbanking => methodNetbanking,
        PayMethod.cash => methodCash,
        PayMethod.cheque => methodCheque,
        PayMethod.bankTransfer => methodBankTransfer,
      };

  String payStatusName(String status) => switch (status) {
        'captured' => payStatusCaptured,
        'failed' => payStatusFailed,
        _ => payStatusPending,
      };
}

extension CommunityLabels on AppLocalizations {
  String ticketStatusName(TicketStatus s) => switch (s) {
        TicketStatus.open => tStatusOpen,
        TicketStatus.assigned => tStatusAssigned,
        TicketStatus.inProgress => tStatusInProgress,
        TicketStatus.resolved => tStatusResolved,
        TicketStatus.closed => tStatusClosed,
        TicketStatus.reopened => tStatusReopened,
      };
}
