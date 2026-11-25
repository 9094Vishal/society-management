// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Gujarati (`gu`).
class AppLocalizationsGu extends AppLocalizations {
  AppLocalizationsGu([String locale = 'gu']) : super(locale);

  @override
  String get appName => 'આંગણ';

  @override
  String get loginTitle => 'તમારા મોબાઇલ નંબરથી લૉગ ઇન કરો';

  @override
  String get phoneLabel => 'મોબાઇલ નંબર';

  @override
  String get sendOtp => 'OTP મોકલો';

  @override
  String get otpLabel => '6 અંકનો OTP';

  @override
  String get verify => 'ચકાસો';

  @override
  String get demoModeNotice =>
      'ડેમો મોડ: કોઈ સર્વર જોડાયેલ નથી. કોઈપણ 10 અંકનો નંબર અને OTP 123456 ચાલશે.';

  @override
  String get chooseRole => 'આ રીતે આગળ વધો';

  @override
  String get roleResident => 'રહેવાસી';

  @override
  String get roleGuard => 'ગાર્ડ';

  @override
  String get navHome => 'હોમ';

  @override
  String get navVisitors => 'મહેમાન';

  @override
  String get navDues => 'બાકી રકમ';

  @override
  String get navHelpdesk => 'ફરિયાદો';

  @override
  String get duesTitle => 'મેન્ટેનન્સ બાકી';

  @override
  String get payNow => 'હમણાં ચૂકવો';

  @override
  String get preapproveGuest => 'મહેમાનને અગાઉથી મંજૂરી આપો';

  @override
  String get raiseComplaint => 'ફરિયાદ નોંધાવો';

  @override
  String get sos => 'SOS';

  @override
  String get guardNewVisitor => 'નવો મહેમાન';

  @override
  String get guardDelivery => 'ડિલિવરી';

  @override
  String get guardDailyHelp => 'રોજિંદો સ્ટાફ';

  @override
  String get guardEnterCode => 'મહેમાન કોડ દાખલ કરો';

  @override
  String get approve => 'મંજૂર કરો';

  @override
  String get deny => 'નામંજૂર કરો';

  @override
  String get logout => 'લૉગ આઉટ';

  @override
  String get adminDashboard => 'ડેશબોર્ડ';

  @override
  String get adminBilling => 'બિલિંગ';

  @override
  String get adminMembers => 'સભ્યો';

  @override
  String get adminHelpdesk => 'ફરિયાદો';

  @override
  String get adminNotices => 'સૂચનાઓ';

  @override
  String get collectionRate => 'આ મહિનાની વસૂલાત';

  @override
  String get openTickets => 'ખુલ્લી ફરિયાદો';

  @override
  String get visitorsToday => 'આજના મહેમાન';

  @override
  String get chooseSociety => 'સોસાયટી પસંદ કરો';

  @override
  String get noMemberships =>
      'તમારો મોબાઇલ નંબર હજી કોઈ સોસાયટી સાથે જોડાયેલ નથી. તમારી કમિટીને ઉમેરવા કહો.';

  @override
  String get switchSociety => 'સોસાયટી બદલો';

  @override
  String get retry => 'ફરી પ્રયાસ કરો';

  @override
  String get loadFailed =>
      'લોડ થઈ શક્યું નહીં. કનેક્શન તપાસીને ફરી પ્રયાસ કરો.';

  @override
  String get setupTitle => 'તમારી સોસાયટી સેટ કરો';

  @override
  String get setupIntro => 'તમે એડમિન રહેશો. કમિટી સભ્યોને પછી ઉમેરી શકો છો.';

  @override
  String get societyName => 'સોસાયટીનું નામ';

  @override
  String get legalName => 'નોંધાયેલ નામ (વૈકલ્પિક)';

  @override
  String get registrationNumber => 'નોંધણી નંબર (વૈકલ્પિક)';

  @override
  String get stateLabel => 'રાજ્ય';

  @override
  String get stateMH => 'મહારાષ્ટ્ર';

  @override
  String get stateGJ => 'ગુજરાત';

  @override
  String get city => 'શહેર';

  @override
  String get address => 'સરનામું (વૈકલ્પિક)';

  @override
  String get createSociety => 'સોસાયટી બનાવો';

  @override
  String get requiredField => 'જરૂરી';

  @override
  String get membersEmpty =>
      'હજી કોઈ ફ્લેટ નથી. શરૂ કરવા Excel માંથી ઇમ્પોર્ટ કરો.';

  @override
  String get downloadTemplate => 'ટેમ્પલેટ ડાઉનલોડ કરો';

  @override
  String get importExcel => 'Excel માંથી ઇમ્પોર્ટ કરો';

  @override
  String get colFlat => 'ફ્લેટ';

  @override
  String get colFloor => 'માળ';

  @override
  String get colArea => 'ક્ષેત્રફળ (ચો. ફૂટ)';

  @override
  String get colType => 'પ્રકાર';

  @override
  String get colOwners => 'માલિક';

  @override
  String get colTenants => 'ભાડૂઆત';

  @override
  String get colInvites => 'આમંત્રણ';

  @override
  String flatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ફ્લેટ',
      one: '1 ફ્લેટ',
    );
    return '$_temp0';
  }

  @override
  String get importPreviewTitle => 'ઇમ્પોર્ટ પહેલાં તપાસો';

  @override
  String importOwners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count માલિકોને આમંત્રણ',
      one: '1 માલિકને આમંત્રણ',
    );
    return '$_temp0';
  }

  @override
  String importTenants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ભાડૂઆતોને આમંત્રણ',
      one: '1 ભાડૂઆતને આમંત્રણ',
    );
    return '$_temp0';
  }

  @override
  String importDues(String amount) {
    return 'શરૂઆતી બાકી $amount';
  }

  @override
  String importErrorsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ભૂલો સુધારો',
      one: '1 ભૂલ સુધારો',
    );
    return '$_temp0';
  }

  @override
  String get importErrorsHelp =>
      'આ ભૂલો તમારી શીટમાં સુધારીને ફરી ઇમ્પોર્ટ કરો. હજી કંઈ સેવ થયું નથી.';

  @override
  String importWarningsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ચેતવણીઓ',
      one: '1 ચેતવણી',
    );
    return '$_temp0';
  }

  @override
  String importConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ફ્લેટ ઇમ્પોર્ટ કરો',
      one: '1 ફ્લેટ ઇમ્પોર્ટ કરો',
    );
    return '$_temp0';
  }

  @override
  String importDone(int created, int updated, int invites) {
    return 'ઇમ્પોર્ટ થયું: $created નવા ફ્લેટ, $updated અપડેટ, $invites આમંત્રણ.';
  }

  @override
  String get cancel => 'રદ કરો';

  @override
  String issueRow(int row) {
    return 'પંક્તિ $row';
  }

  @override
  String get issueNotExcel =>
      'આ Excel .xlsx ફાઇલ નથી. Excel માં Save As પસંદ કરી Excel Workbook તરીકે સેવ કરો.';

  @override
  String get issueNoHeader => 'Flat number કૉલમ મળી નહીં. ટેમ્પલેટથી શરૂ કરો.';

  @override
  String get issueEmpty => 'શીટમાં કોઈ ફ્લેટ નથી.';

  @override
  String get issueTooMany => 'એક વખતે વધુમાં વધુ 5,000 ફ્લેટ ઇમ્પોર્ટ કરો.';

  @override
  String get issueMissingNumber => 'ફ્લેટ નંબર નથી.';

  @override
  String issueDuplicate(String flat, int other) {
    return '$flat પંક્તિ $other માં પણ છે.';
  }

  @override
  String issueInvalidPhone(String value) {
    return '\"$value\" સાચો 10 અંકનો મોબાઇલ નંબર નથી.';
  }

  @override
  String issueInvalidNumber(String value) {
    return '\"$value\" સાચી સંખ્યા નથી.';
  }

  @override
  String issueInvalidAmount(String value) {
    return '\"$value\" સાચી રકમ નથી.';
  }

  @override
  String get issueSamePhone => 'માલિક અને ભાડૂઆતનો મોબાઇલ નંબર એક જ છે.';

  @override
  String get issueNameWithoutPhone =>
      'મોબાઇલ નંબર નથી, તેથી તેમને આમંત્રણ નહીં જાય.';

  @override
  String get fieldFile => 'ફાઇલ';

  @override
  String get fieldBlock => 'બ્લોક';

  @override
  String get fieldNumber => 'ફ્લેટ નંબર';

  @override
  String get fieldFloor => 'માળ';

  @override
  String get fieldArea => 'કાર્પેટ એરિયા';

  @override
  String get fieldType => 'ફ્લેટનો પ્રકાર';

  @override
  String get fieldOwnerName => 'માલિકનું નામ';

  @override
  String get fieldOwnerPhone => 'માલિકનો મોબાઇલ';

  @override
  String get fieldTenantName => 'ભાડૂઆતનું નામ';

  @override
  String get fieldTenantPhone => 'ભાડૂઆતનો મોબાઇલ';

  @override
  String get fieldBalance => 'શરૂઆતી બાકી';

  @override
  String importFailed(String reason) {
    return 'ઇમ્પોર્ટ થયું નહીં: $reason';
  }
}
