// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Aangan';

  @override
  String get loginTitle => 'Log in with your mobile number';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get sendOtp => 'Send OTP';

  @override
  String get otpLabel => '6-digit OTP';

  @override
  String get verify => 'Verify';

  @override
  String get demoModeNotice =>
      'Demo mode: no backend connected. Any 10-digit number and OTP 123456 will work.';

  @override
  String get chooseRole => 'Continue as';

  @override
  String get roleResident => 'Resident';

  @override
  String get roleGuard => 'Guard';

  @override
  String get navHome => 'Home';

  @override
  String get navVisitors => 'Visitors';

  @override
  String get navDues => 'Dues';

  @override
  String get navHelpdesk => 'Helpdesk';

  @override
  String get duesTitle => 'Maintenance dues';

  @override
  String get payNow => 'Pay now';

  @override
  String get preapproveGuest => 'Pre-approve a guest';

  @override
  String get raiseComplaint => 'Raise a complaint';

  @override
  String get sos => 'SOS';

  @override
  String get guardNewVisitor => 'New visitor';

  @override
  String get guardDelivery => 'Delivery';

  @override
  String get guardDailyHelp => 'Daily help';

  @override
  String get guardEnterCode => 'Enter guest code';

  @override
  String get approve => 'Approve';

  @override
  String get deny => 'Deny';

  @override
  String get logout => 'Log out';

  @override
  String get adminDashboard => 'Dashboard';

  @override
  String get adminBilling => 'Billing';

  @override
  String get adminMembers => 'Members';

  @override
  String get adminHelpdesk => 'Helpdesk';

  @override
  String get adminNotices => 'Notices';

  @override
  String get collectionRate => 'Collection this month';

  @override
  String get openTickets => 'Open complaints';

  @override
  String get visitorsToday => 'Visitors today';

  @override
  String get chooseSociety => 'Choose a society';

  @override
  String get noMemberships =>
      'Your mobile number isn\'t linked to a society yet. Ask your committee to add you.';

  @override
  String get switchSociety => 'Switch society';

  @override
  String get retry => 'Try again';

  @override
  String get loadFailed =>
      'Couldn\'t load. Check your connection and try again.';

  @override
  String get setupTitle => 'Set up your society';

  @override
  String get setupIntro =>
      'You\'ll be the admin. You can add committee members later.';

  @override
  String get societyName => 'Society name';

  @override
  String get legalName => 'Registered name (optional)';

  @override
  String get registrationNumber => 'Registration number (optional)';

  @override
  String get stateLabel => 'State';

  @override
  String get stateMH => 'Maharashtra';

  @override
  String get stateGJ => 'Gujarat';

  @override
  String get city => 'City';

  @override
  String get address => 'Address (optional)';

  @override
  String get createSociety => 'Create society';

  @override
  String get requiredField => 'Required';

  @override
  String get membersEmpty =>
      'No flats yet. Import them from Excel to get started.';

  @override
  String get downloadTemplate => 'Download template';

  @override
  String get importExcel => 'Import from Excel';

  @override
  String get colFlat => 'Flat';

  @override
  String get colFloor => 'Floor';

  @override
  String get colArea => 'Area (sq ft)';

  @override
  String get colType => 'Type';

  @override
  String get colOwners => 'Owners';

  @override
  String get colTenants => 'Tenants';

  @override
  String get colInvites => 'Invites';

  @override
  String flatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count flats',
      one: '1 flat',
    );
    return '$_temp0';
  }

  @override
  String get importPreviewTitle => 'Check before importing';

  @override
  String importOwners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count owners to invite',
      one: '1 owner to invite',
    );
    return '$_temp0';
  }

  @override
  String importTenants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tenants to invite',
      one: '1 tenant to invite',
    );
    return '$_temp0';
  }

  @override
  String importDues(String amount) {
    return 'Opening dues $amount';
  }

  @override
  String importErrorsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count problems to fix',
      one: '1 problem to fix',
    );
    return '$_temp0';
  }

  @override
  String get importErrorsHelp =>
      'Fix these in your sheet and import it again. Nothing has been saved.';

  @override
  String importWarningsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count warnings',
      one: '1 warning',
    );
    return '$_temp0';
  }

  @override
  String importConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Import $count flats',
      one: 'Import 1 flat',
    );
    return '$_temp0';
  }

  @override
  String importDone(int created, int updated, int invites) {
    return 'Imported: $created new flats, $updated updated, $invites invites.';
  }

  @override
  String get cancel => 'Cancel';

  @override
  String issueRow(int row) {
    return 'Row $row';
  }

  @override
  String get issueNotExcel =>
      'This isn\'t an Excel .xlsx file. In Excel, use Save As and choose Excel Workbook.';

  @override
  String get issueNoHeader =>
      'Couldn\'t find a Flat number column. Start from the template.';

  @override
  String get issueEmpty => 'The sheet has no flats in it.';

  @override
  String get issueTooMany => 'Import at most 5,000 flats at a time.';

  @override
  String get issueMissingNumber => 'Flat number is missing.';

  @override
  String issueDuplicate(String flat, int other) {
    return '$flat is also on row $other.';
  }

  @override
  String issueInvalidPhone(String value) {
    return '\"$value\" isn\'t a valid 10-digit mobile number.';
  }

  @override
  String issueInvalidNumber(String value) {
    return '\"$value\" isn\'t a valid number.';
  }

  @override
  String issueInvalidAmount(String value) {
    return '\"$value\" isn\'t a valid amount.';
  }

  @override
  String get issueSamePhone => 'Owner and tenant have the same mobile number.';

  @override
  String get issueNameWithoutPhone =>
      'No mobile number, so this person won\'t be invited.';

  @override
  String get fieldFile => 'File';

  @override
  String get fieldBlock => 'Block';

  @override
  String get fieldNumber => 'Flat number';

  @override
  String get fieldFloor => 'Floor';

  @override
  String get fieldArea => 'Carpet area';

  @override
  String get fieldType => 'Flat type';

  @override
  String get fieldOwnerName => 'Owner name';

  @override
  String get fieldOwnerPhone => 'Owner mobile';

  @override
  String get fieldTenantName => 'Tenant name';

  @override
  String get fieldTenantPhone => 'Tenant mobile';

  @override
  String get fieldBalance => 'Opening balance';

  @override
  String importFailed(String reason) {
    return 'Import failed: $reason';
  }

  @override
  String get myFlat => 'My flat';

  @override
  String get sectionPeople => 'People';

  @override
  String get sectionVehicles => 'Vehicles';

  @override
  String get sectionPets => 'Pets';

  @override
  String get sectionPrivacy => 'Directory privacy';

  @override
  String get addPerson => 'Add person';

  @override
  String get addVehicle => 'Add vehicle';

  @override
  String get addPet => 'Add pet';

  @override
  String get roleOwner => 'Owner';

  @override
  String get roleTenant => 'Tenant';

  @override
  String get roleFamily => 'Family';

  @override
  String get you => 'You';

  @override
  String get statusInvited => 'Invited. Joins when they log in.';

  @override
  String get statusAwaiting => 'Waiting for committee approval';

  @override
  String get nameLabel => 'Name';

  @override
  String get nameOptional => 'Name (optional)';

  @override
  String get addingAs => 'Adding as';

  @override
  String get save => 'Save';

  @override
  String get remove => 'Remove';

  @override
  String removePersonConfirm(String name) {
    return 'Remove $name from this flat?';
  }

  @override
  String get personAdded =>
      'Invited. They join when they log in with this number.';

  @override
  String get personAwaiting => 'Sent to the committee for approval.';

  @override
  String get vehicleNumber => 'Registration number';

  @override
  String get vehicleInvalid => 'Enter a registration number like MH 12 AB 1234';

  @override
  String get vehicleKindCar => 'Car';

  @override
  String get vehicleKindTwoWheeler => 'Two-wheeler';

  @override
  String get vehicleKindOther => 'Other';

  @override
  String get makeModel => 'Make and model (optional)';

  @override
  String get colour => 'Colour (optional)';

  @override
  String get parkingSlot => 'Parking slot (optional)';

  @override
  String get petName => 'Pet\'s name';

  @override
  String get species => 'Type';

  @override
  String get speciesDog => 'Dog';

  @override
  String get speciesCat => 'Cat';

  @override
  String get speciesOther => 'Other';

  @override
  String get breed => 'Breed (optional)';

  @override
  String get noVehicles => 'No vehicles added.';

  @override
  String get noPets => 'No pets added.';

  @override
  String get directoryListMe => 'Show me in the society directory';

  @override
  String get directoryListMeHelp => 'Neighbours see your name and flat number.';

  @override
  String get directoryShowPhone => 'Also show my mobile number';

  @override
  String get societyDirectory => 'Society directory';

  @override
  String get directoryEmpty => 'No one has chosen to be listed yet.';

  @override
  String get invalidPhone => 'Enter a valid 10-digit mobile number';

  @override
  String actionFailed(String reason) {
    return 'Couldn\'t do that: $reason';
  }

  @override
  String sendInvites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Send $count invites',
      one: 'Send 1 invite',
    );
    return '$_temp0';
  }

  @override
  String invitesSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invites sent.',
      one: '1 invite sent.',
    );
    return '$_temp0';
  }

  @override
  String invitesFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count could not be sent. Try again later.',
      one: '1 could not be sent. Try again later.',
    );
    return '$_temp0';
  }

  @override
  String get colStatus => 'Status';

  @override
  String statusJoined(int count) {
    return '$count joined';
  }

  @override
  String get statusNotSent => 'Not sent';

  @override
  String get statusSent => 'Invited';

  @override
  String get requireApproval => 'Committee approves people residents add';

  @override
  String get requireApprovalHelp =>
      'When on, tenants and family added by residents can join only after you approve them.';

  @override
  String approvalsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count people waiting for approval',
      one: '1 person waiting for approval',
    );
    return '$_temp0';
  }

  @override
  String approvalAddedBy(String name) {
    return 'Added by $name';
  }

  @override
  String get decline => 'Decline';

  @override
  String get atTheGate => 'At the gate';

  @override
  String get noVisitorsToday => 'No visitors yet today.';

  @override
  String get visitorName => 'Visitor\'s name';

  @override
  String get visitorPhoneOptional => 'Visitor\'s mobile (optional)';

  @override
  String get purposeLabel => 'Purpose';

  @override
  String get kindGuest => 'Guest';

  @override
  String get kindDelivery => 'Delivery';

  @override
  String get kindCab => 'Cab';

  @override
  String get kindService => 'Service';

  @override
  String get kindDailyHelp => 'Daily help';

  @override
  String get whichFlat => 'Which flat?';

  @override
  String get searchFlat => 'Search flat';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get retakePhoto => 'Retake';

  @override
  String get vehicleOptional => 'Vehicle number (optional)';

  @override
  String get sendForApproval => 'Send for approval';

  @override
  String requestSent(String flat) {
    return 'Sent to $flat. Waiting for an answer.';
  }

  @override
  String get statusWaiting => 'Waiting for flat';

  @override
  String get statusApproved => 'Approved';

  @override
  String get statusDenied => 'Denied';

  @override
  String get statusLeftAtGate => 'Leave at gate';

  @override
  String get statusInside => 'Inside';

  @override
  String get statusExited => 'Left';

  @override
  String get statusExpired => 'Cancelled';

  @override
  String get actionApprovedByCall => 'Approved on call';

  @override
  String get actionDeniedByCall => 'Denied on call';

  @override
  String get actionCancel => 'Visitor left';

  @override
  String get actionLetIn => 'Let in';

  @override
  String get actionExit => 'Mark exit';

  @override
  String get comingSoon => 'Coming in the next update';

  @override
  String get chooseFlatFirst => 'Choose a flat';

  @override
  String visitorAtGate(String name) {
    return '$name is at the gate';
  }

  @override
  String get leaveAtGate => 'Leave at gate';

  @override
  String get decidedOnCall => 'Decided on a call with the guard';

  @override
  String get noVisits => 'No visitors yet.';

  @override
  String get moreActions => 'More';

  @override
  String get actionParcelCollected => 'Handed over';

  @override
  String get enterCodeTitle => 'Enter code';

  @override
  String get codeHint => '6-digit code from the guest or staff';

  @override
  String get codeInvalid => 'This code is not valid now.';

  @override
  String get codeUsedUp => 'This code has already been used.';

  @override
  String passFor(String flat) {
    return 'Guest for $flat';
  }

  @override
  String validUntil(String time) {
    return 'Valid until $time';
  }

  @override
  String guestLetIn(String name, String flat) {
    return '$name let in to $flat.';
  }

  @override
  String get checkIn => 'Check in';

  @override
  String get checkOut => 'Check out';

  @override
  String staffCheckedIn(String name) {
    return '$name checked in.';
  }

  @override
  String staffCheckedOut(String name) {
    return '$name checked out.';
  }

  @override
  String worksFor(String flats) {
    return 'Works for $flats';
  }

  @override
  String policeVerification(String status) {
    return 'Police verification: $status';
  }

  @override
  String get verificationNotSubmitted => 'Not submitted';

  @override
  String get verificationSubmitted => 'Submitted';

  @override
  String get verificationVerified => 'Verified';

  @override
  String get verificationRejected => 'Rejected';

  @override
  String offlineBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries will sync when the network is back.',
      one: '1 entry will sync when the network is back.',
      zero: 'nothing is waiting to sync.',
    );
    return 'No network. Codes still work; $_temp0';
  }

  @override
  String syncingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries waiting to sync.',
      one: '1 entry waiting to sync.',
    );
    return '$_temp0';
  }

  @override
  String refusedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count entries were refused:',
      one: '1 entry was refused:',
    );
    return '$_temp0';
  }

  @override
  String get dismiss => 'Dismiss';

  @override
  String get clear => 'Clear';

  @override
  String get guestName => 'Guest\'s name';

  @override
  String get guestPhoneOptional => 'Guest\'s mobile (optional)';

  @override
  String get passOnce => 'One visit today';

  @override
  String get passDays => 'Several days';

  @override
  String passDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get createPass => 'Create code';

  @override
  String passCreatedTitle(String name) {
    return 'Code for $name';
  }

  @override
  String get passShareHelp =>
      'Share this code with your guest. The guard will ask for it at the gate.';

  @override
  String get copyMessage => 'Copy message';

  @override
  String get copied => 'Copied';

  @override
  String passShareMessage(String society, String code, String time) {
    return '$society: your entry code is $code. Valid until $time. Show it to the guard.';
  }

  @override
  String get activePasses => 'Pre-approved guests';

  @override
  String get passOneVisit => 'One visit';

  @override
  String get passAnyVisits => 'Any number of visits';

  @override
  String get cancelPass => 'Cancel code';

  @override
  String get deliveriesTitle => 'Deliveries';

  @override
  String get ruleAsk => 'Ask me each time';

  @override
  String get ruleLeaveAtGate => 'Leave at the gate';

  @override
  String get ruleAllowIn => 'Let them in';

  @override
  String get dailyHelpTitle => 'Daily help';

  @override
  String get addDailyHelp => 'Add daily help';

  @override
  String get noDailyHelp => 'No daily help added.';

  @override
  String get serviceMaid => 'Maid';

  @override
  String get serviceCook => 'Cook';

  @override
  String get serviceDriver => 'Driver';

  @override
  String get serviceNanny => 'Nanny';

  @override
  String get serviceCarCleaner => 'Car cleaner';

  @override
  String get serviceOther => 'Other';

  @override
  String staffCode(String code) {
    return 'Entry code $code';
  }

  @override
  String staffAddedHelp(String name, String code) {
    return '$name\'s entry code is $code. They tell the guard this code every day.';
  }

  @override
  String get attendanceTitle => 'Attendance';

  @override
  String get noAttendance => 'No entries yet.';

  @override
  String inAt(String time) {
    return 'In $time';
  }

  @override
  String outAt(String time) {
    return 'Out $time';
  }

  @override
  String parcelCollectedAt(String time) {
    return 'Collected $time';
  }

  @override
  String get adminDailyHelp => 'Daily help';

  @override
  String get colName => 'Name';

  @override
  String get colService => 'Work';

  @override
  String get colPhone => 'Mobile';

  @override
  String get colVerification => 'Police verification';

  @override
  String get noStaff => 'No daily help registered yet.';

  @override
  String get guardVehicle => 'Vehicle';

  @override
  String get raiseAlarm => 'Raise alarm';

  @override
  String get alertKindSos => 'SOS';

  @override
  String get alertKindMedical => 'Medical';

  @override
  String get alertKindFire => 'Fire';

  @override
  String get alertKindSecurity => 'Security';

  @override
  String get alarmNote => 'What is happening? (optional)';

  @override
  String get sendAlarm => 'Send alarm';

  @override
  String alertFrom(String kind, String flat) {
    return '$kind from $flat';
  }

  @override
  String alertSocietyWide(String kind) {
    return '$kind alarm for the whole society';
  }

  @override
  String get acknowledge => 'On my way';

  @override
  String get resolve => 'Resolved';

  @override
  String get alertAcknowledged => 'A guard is on the way.';

  @override
  String get alertSent => 'Guards and the committee have been alerted.';

  @override
  String get cancelAlert => 'Cancel (false alarm)';

  @override
  String get chooseGate => 'Choose gate';

  @override
  String gateRefusedClosed(String gate) {
    return '$gate is closed.';
  }

  @override
  String gateRefusedKind(String gate, String kind) {
    return '$gate does not take $kind. Send them to another gate.';
  }

  @override
  String gateRefusedVehicles(String gate) {
    return '$gate does not take vehicles.';
  }

  @override
  String vehicleResident(String flat) {
    return 'Resident vehicle · $flat';
  }

  @override
  String get vehicleUnknown => 'Not a registered resident vehicle';

  @override
  String get vehicleIn => 'In';

  @override
  String get vehicleOut => 'Out';

  @override
  String vehicleLoggedIn(String number) {
    return '$number logged in.';
  }

  @override
  String vehicleLoggedOut(String number) {
    return '$number logged out.';
  }

  @override
  String get logAsVisitor => 'Log as visitor';

  @override
  String get sosTitle => 'Send an alert';

  @override
  String get sosHelp =>
      'Guards and the committee are alerted at once. Your emergency contacts get an SMS.';

  @override
  String get emergencyContacts => 'Emergency contacts';

  @override
  String get addContact => 'Add contact';

  @override
  String get noContacts =>
      'No emergency contacts. They get an SMS when you send an SOS.';

  @override
  String get adminGates => 'Gates';

  @override
  String get addGate => 'Add gate';

  @override
  String get gateName => 'Gate name';

  @override
  String get gateTakes => 'Lets in';

  @override
  String get gateVehicles => 'Vehicles allowed';

  @override
  String get gateOpen => 'Open';

  @override
  String get retentionTitle => 'Privacy and retention';

  @override
  String get retentionVisits => 'Keep visitor records for';

  @override
  String get retentionPhotos => 'Keep visitor photos for';

  @override
  String daysCount(int count) {
    return '$count days';
  }

  @override
  String get retentionHelp =>
      'Older records and photos are deleted automatically every night.';

  @override
  String get gateKindMain => 'Main';

  @override
  String get gateKindPedestrian => 'Pedestrian';

  @override
  String get gateKindService => 'Service';

  @override
  String get gateKindVehicle => 'Vehicle';

  @override
  String get billingHeads => 'Billing heads';

  @override
  String get addHead => 'Add billing head';

  @override
  String get headMethod => 'How it is charged';

  @override
  String get methodFixed => 'Fixed per flat';

  @override
  String get methodPerSqft => 'Per sq ft of carpet area';

  @override
  String get methodNonOccupancy =>
      'Non-occupancy (% of service charges, flats with tenants)';

  @override
  String get rateRupees => 'Amount per month (₹)';

  @override
  String get ratePerSqft => 'Rate per sq ft per month (₹)';

  @override
  String get ratePercent => 'Percent of service charges';

  @override
  String get creditTo => 'Credited to';

  @override
  String get noHeads =>
      'No billing heads yet. Add maintenance, sinking fund and the rest.';

  @override
  String headRateFixed(String amount) {
    return '$amount a month';
  }

  @override
  String headRatePerSqft(String amount) {
    return '$amount per sq ft a month';
  }

  @override
  String headRatePercent(String percent) {
    return '$percent% of service charges';
  }

  @override
  String get billsTitle => 'Bills';

  @override
  String get newBill => 'New bill';

  @override
  String get firstMonth => 'First month';

  @override
  String get periodLabel => 'Period';

  @override
  String monthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String get dueDate => 'Due date';

  @override
  String get previewBill => 'Preview';

  @override
  String get previewTitle => 'Bill preview';

  @override
  String missingArea(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count flats have no carpet area, so per-sq-ft charges are left out for them.',
      one:
          '1 flat has no carpet area, so per-sq-ft charges are left out for it.',
    );
    return '$_temp0';
  }

  @override
  String get colTotal => 'Total';

  @override
  String get createDraft => 'Save as draft';

  @override
  String get issueBills => 'Issue';

  @override
  String issueConfirm(int count, String amount) {
    return 'Issue $count bills totalling $amount? Issued bills are posted to the accounts and cannot be cancelled.';
  }

  @override
  String get runDraft => 'Draft';

  @override
  String get runIssued => 'Issued';

  @override
  String runSummary(int count, String amount) {
    return '$count bills · $amount';
  }

  @override
  String get noBills => 'No bills yet.';

  @override
  String get adminDues => 'Dues';

  @override
  String get oneOffCharge => 'One-off charge';

  @override
  String get chargeDescription => 'What is it for?';

  @override
  String get amountRupees => 'Amount (₹)';

  @override
  String get colBalance => 'Balance';

  @override
  String advanceAmount(String amount) {
    return '$amount advance';
  }

  @override
  String get youOwe => 'You owe';

  @override
  String get nothingDue => 'Nothing due';

  @override
  String paidAhead(String amount) {
    return 'Paid in advance: $amount';
  }

  @override
  String invoiceDue(String date) {
    return 'Due $date';
  }

  @override
  String get payComingSoon =>
      'Online payment is coming soon. Pay the society office for now.';

  @override
  String get payTitle => 'Pay dues';

  @override
  String get payAmount => 'Amount to pay (₹)';

  @override
  String get payAmountHelp => 'You can pay part, or more as an advance.';

  @override
  String get methodUpi => 'UPI';

  @override
  String get methodCard => 'Card';

  @override
  String get methodNetbanking => 'Net banking';

  @override
  String get methodCash => 'Cash';

  @override
  String get methodCheque => 'Cheque';

  @override
  String get methodBankTransfer => 'Bank transfer';

  @override
  String feeLine(String amount) {
    return 'Fee $amount';
  }

  @override
  String get noFee => 'No fee';

  @override
  String payTotal(String amount) {
    return 'Pay $amount';
  }

  @override
  String get paymentWaiting =>
      'Complete the payment on the page that opened. This screen updates by itself.';

  @override
  String get paymentDone => 'Payment received';

  @override
  String receiptNumber(String number) {
    return 'Receipt $number';
  }

  @override
  String paymentFailed(String reason) {
    return 'The payment did not go through: $reason';
  }

  @override
  String get demoConfirmPayment => 'Demo: mark as paid';

  @override
  String get onlineNotReady =>
      'Online payment is not set up for this society yet. Pay the society office.';

  @override
  String get done => 'Done';

  @override
  String get paymentsTitle => 'Payments';

  @override
  String get noPayments => 'No payments yet.';

  @override
  String get recordPayment => 'Record payment';

  @override
  String get referenceLabel => 'Cheque number or reference';

  @override
  String get receivedOn => 'Received on';

  @override
  String paymentRecorded(String number) {
    return 'Receipt $number recorded.';
  }

  @override
  String get feeSettingsTitle => 'Online payment fees';

  @override
  String get feeSettingsHelp =>
      'Fees residents pay on top. UPI is always free.';

  @override
  String get cardFee => 'Card fee';

  @override
  String get netbankingFee => 'Net banking fee';

  @override
  String get feeNone => 'None (society pays)';

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String get onlineStatusReady => 'Online payment is set up.';

  @override
  String get onlineStatusNotReady =>
      'Online payment is not set up yet. Each society\'s own merchant account is connected during onboarding.';

  @override
  String get payStatusPending => 'Pending';

  @override
  String get payStatusCaptured => 'Received';

  @override
  String get payStatusFailed => 'Failed';

  @override
  String get interestTitle => 'Interest and late fees';

  @override
  String get interestRate => 'Interest a year (simple)';

  @override
  String get graceDays => 'Grace period';

  @override
  String get lateFee => 'Late fee per overdue bill (₹)';

  @override
  String get interestHelp =>
      'Charged on the next bill, only on unpaid charges (never on interest). Maharashtra allows at most 12% a year.';

  @override
  String get defaultersTitle => 'Overdue';

  @override
  String get noDefaulters => 'No overdue bills.';

  @override
  String get colOverdue => 'Overdue';

  @override
  String get colOldestDue => 'Due since';

  @override
  String get colDays => 'Days';

  @override
  String get colReminded => 'Last reminder';

  @override
  String get remind => 'Remind';

  @override
  String get reminderQueued =>
      'Reminder queued. It is sent between 9 am and 8 pm.';

  @override
  String get kpiCollection => 'Collected, last bill';

  @override
  String get kpiOutstanding => 'Overdue dues';

  @override
  String get kpiDefaulters => 'Flats overdue';

  @override
  String overdueSince(String date) {
    return 'Overdue since $date';
  }

  @override
  String get noticesTitle => 'Notices';

  @override
  String get noNotices => 'No notices.';

  @override
  String get newNotice => 'New notice';

  @override
  String get noticeTitleLabel => 'Title';

  @override
  String get noticeBodyLabel => 'Message';

  @override
  String get audienceLabel => 'Send to';

  @override
  String get audienceEveryone => 'Everyone';

  @override
  String get audienceBlocks => 'Chosen blocks';

  @override
  String get audienceRoles => 'Chosen people';

  @override
  String get pinNotice => 'Pin to the top';

  @override
  String get publish => 'Send';

  @override
  String get emergencyBroadcast => 'Emergency broadcast';

  @override
  String get emergencyHelp =>
      'Goes to everyone at once, by push and SMS, even at night.';

  @override
  String get emergencyConfirm => 'Send this emergency message to everyone now?';

  @override
  String get emergencyLabel => 'EMERGENCY';

  @override
  String get pinnedLabel => 'Pinned';

  @override
  String readCount(int read, int audience) {
    return 'Read by $read of $audience';
  }

  @override
  String get noticeSent => 'Notice sent.';

  @override
  String get roleCommittee => 'Committee';

  @override
  String get categoryLabel => 'What is it about?';

  @override
  String get whereLabel => 'Where?';

  @override
  String get whereMyFlat => 'My flat';

  @override
  String get whereCommon => 'Common area';

  @override
  String get locationLabel => 'Which place? (lift, lobby, parking…)';

  @override
  String get describeProblem => 'Describe the problem';

  @override
  String get addPhoto => 'Add photo';

  @override
  String photosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count photos',
      one: '1 photo',
    );
    return '$_temp0';
  }

  @override
  String get submitComplaint => 'Submit';

  @override
  String complaintRaised(int number) {
    return 'Complaint #$number raised.';
  }

  @override
  String get noComplaints => 'No complaints.';

  @override
  String get tStatusOpen => 'Open';

  @override
  String get tStatusAssigned => 'Assigned';

  @override
  String get tStatusInProgress => 'In progress';

  @override
  String get tStatusResolved => 'Resolved';

  @override
  String get tStatusClosed => 'Closed';

  @override
  String get tStatusReopened => 'Reopened';

  @override
  String dueBy(String time) {
    return 'Due $time';
  }

  @override
  String get overdueLabel => 'Overdue';

  @override
  String get commentHint => 'Write a comment';

  @override
  String get fixedButton => 'It\'s fixed';

  @override
  String get notFixedButton => 'Still not fixed';

  @override
  String get whatIsWrong => 'What is still wrong?';

  @override
  String get rateService => 'How was it handled?';

  @override
  String get societyOffice => 'Society office';

  @override
  String get assignTo => 'Assign to';

  @override
  String get startWork => 'Start work';

  @override
  String get resolveLabel => 'Mark resolved';

  @override
  String get resolutionNote => 'What was done? (optional)';

  @override
  String get kpiOpenComplaints => 'Open complaints';

  @override
  String get kpiOverdueComplaints => 'Complaints overdue';
}
