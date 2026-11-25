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
}
