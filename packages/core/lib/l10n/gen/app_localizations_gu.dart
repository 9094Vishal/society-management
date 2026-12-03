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

  @override
  String get myFlat => 'મારો ફ્લેટ';

  @override
  String get sectionPeople => 'વ્યક્તિઓ';

  @override
  String get sectionVehicles => 'વાહનો';

  @override
  String get sectionPets => 'પાલતુ પ્રાણીઓ';

  @override
  String get sectionPrivacy => 'ડિરેક્ટરીમાં ગોપનીયતા';

  @override
  String get addPerson => 'વ્યક્તિ ઉમેરો';

  @override
  String get addVehicle => 'વાહન ઉમેરો';

  @override
  String get addPet => 'પાલતુ ઉમેરો';

  @override
  String get roleOwner => 'માલિક';

  @override
  String get roleTenant => 'ભાડૂઆત';

  @override
  String get roleFamily => 'પરિવાર';

  @override
  String get you => 'તમે';

  @override
  String get statusInvited => 'આમંત્રિત. લૉગ ઇન કરતાં જ જોડાશે.';

  @override
  String get statusAwaiting => 'કમિટીની મંજૂરીની રાહ';

  @override
  String get nameLabel => 'નામ';

  @override
  String get nameOptional => 'નામ (વૈકલ્પિક)';

  @override
  String get addingAs => 'કયા સંબંધે ઉમેરો છો';

  @override
  String get save => 'સેવ કરો';

  @override
  String get remove => 'દૂર કરો';

  @override
  String removePersonConfirm(String name) {
    return '$name ને આ ફ્લેટમાંથી દૂર કરવા છે?';
  }

  @override
  String get personAdded =>
      'આમંત્રણ મોકલ્યું. આ નંબરથી લૉગ ઇન કરતાં જ તેઓ જોડાશે.';

  @override
  String get personAwaiting => 'મંજૂરી માટે કમિટીને મોકલ્યું.';

  @override
  String get vehicleNumber => 'રજિસ્ટ્રેશન નંબર';

  @override
  String get vehicleInvalid => 'MH 12 AB 1234 જેવો રજિસ્ટ્રેશન નંબર દાખલ કરો';

  @override
  String get vehicleKindCar => 'કાર';

  @override
  String get vehicleKindTwoWheeler => 'ટુ-વ્હીલર';

  @override
  String get vehicleKindOther => 'અન્ય';

  @override
  String get makeModel => 'કંપની અને મોડેલ (વૈકલ્પિક)';

  @override
  String get colour => 'રંગ (વૈકલ્પિક)';

  @override
  String get parkingSlot => 'પાર્કિંગ સ્લોટ (વૈકલ્પિક)';

  @override
  String get petName => 'પાલતુનું નામ';

  @override
  String get species => 'પ્રકાર';

  @override
  String get speciesDog => 'કૂતરો';

  @override
  String get speciesCat => 'બિલાડી';

  @override
  String get speciesOther => 'અન્ય';

  @override
  String get breed => 'જાતિ (વૈકલ્પિક)';

  @override
  String get noVehicles => 'કોઈ વાહન ઉમેર્યું નથી.';

  @override
  String get noPets => 'કોઈ પાલતુ ઉમેર્યું નથી.';

  @override
  String get directoryListMe => 'સોસાયટી ડિરેક્ટરીમાં મને બતાવો';

  @override
  String get directoryListMeHelp =>
      'પડોશીઓ તમારું નામ અને ફ્લેટ નંબર જોઈ શકશે.';

  @override
  String get directoryShowPhone => 'મારો મોબાઇલ નંબર પણ બતાવો';

  @override
  String get societyDirectory => 'સોસાયટી ડિરેક્ટરી';

  @override
  String get directoryEmpty =>
      'હજી કોઈએ ડિરેક્ટરીમાં દેખાવાનું પસંદ કર્યું નથી.';

  @override
  String get invalidPhone => 'સાચો 10 અંકનો મોબાઇલ નંબર દાખલ કરો';

  @override
  String actionFailed(String reason) {
    return 'આ થઈ શક્યું નહીં: $reason';
  }

  @override
  String sendInvites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count આમંત્રણ મોકલો',
      one: '1 આમંત્રણ મોકલો',
    );
    return '$_temp0';
  }

  @override
  String invitesSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count આમંત્રણ મોકલ્યાં.',
      one: '1 આમંત્રણ મોકલ્યું.',
    );
    return '$_temp0';
  }

  @override
  String invitesFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count મોકલી શકાયાં નહીં. પછી ફરી પ્રયાસ કરો.',
      one: '1 મોકલી શકાયું નહીં. પછી ફરી પ્રયાસ કરો.',
    );
    return '$_temp0';
  }

  @override
  String get colStatus => 'સ્થિતિ';

  @override
  String statusJoined(int count) {
    return '$count જોડાયા';
  }

  @override
  String get statusNotSent => 'મોકલ્યું નથી';

  @override
  String get statusSent => 'આમંત્રિત';

  @override
  String get requireApproval => 'રહેવાસીઓએ ઉમેરેલા લોકોને કમિટી મંજૂર કરે';

  @override
  String get requireApprovalHelp =>
      'ચાલુ હોય ત્યારે, રહેવાસીઓએ ઉમેરેલા ભાડૂઆત અને પરિવારજનો તમારી મંજૂરી પછી જ જોડાઈ શકશે.';

  @override
  String approvalsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count વ્યક્તિઓ મંજૂરીની રાહમાં',
      one: '1 વ્યક્તિ મંજૂરીની રાહમાં',
    );
    return '$_temp0';
  }

  @override
  String approvalAddedBy(String name) {
    return '$name એ ઉમેર્યા';
  }

  @override
  String get decline => 'નામંજૂર કરો';

  @override
  String get atTheGate => 'ગેટ પર';

  @override
  String get noVisitorsToday => 'આજે હજી કોઈ મહેમાન નથી.';

  @override
  String get visitorName => 'મહેમાનનું નામ';

  @override
  String get visitorPhoneOptional => 'મહેમાનનો મોબાઇલ (વૈકલ્પિક)';

  @override
  String get purposeLabel => 'આવવાનું કારણ';

  @override
  String get kindGuest => 'મહેમાન';

  @override
  String get kindDelivery => 'ડિલિવરી';

  @override
  String get kindCab => 'કેબ';

  @override
  String get kindService => 'સર્વિસ';

  @override
  String get kindDailyHelp => 'રોજિંદો સ્ટાફ';

  @override
  String get whichFlat => 'કયો ફ્લેટ?';

  @override
  String get searchFlat => 'ફ્લેટ શોધો';

  @override
  String get takePhoto => 'ફોટો લો';

  @override
  String get retakePhoto => 'ફરી લો';

  @override
  String get vehicleOptional => 'વાહન નંબર (વૈકલ્પિક)';

  @override
  String get sendForApproval => 'મંજૂરી માટે મોકલો';

  @override
  String requestSent(String flat) {
    return '$flat ને મોકલ્યું. જવાબની રાહ છે.';
  }

  @override
  String get statusWaiting => 'ફ્લેટના જવાબની રાહ';

  @override
  String get statusApproved => 'મંજૂર';

  @override
  String get statusDenied => 'નામંજૂર';

  @override
  String get statusLeftAtGate => 'ગેટ પર મૂકો';

  @override
  String get statusInside => 'અંદર';

  @override
  String get statusExited => 'ગયા';

  @override
  String get statusExpired => 'રદ';

  @override
  String get actionApprovedByCall => 'ફોન પર મંજૂર';

  @override
  String get actionDeniedByCall => 'ફોન પર નામંજૂર';

  @override
  String get actionCancel => 'મહેમાન જતા રહ્યા';

  @override
  String get actionLetIn => 'અંદર જવા દો';

  @override
  String get actionExit => 'બહાર ગયા';

  @override
  String get comingSoon => 'આગલા અપડેટમાં આવશે';

  @override
  String get chooseFlatFirst => 'ફ્લેટ પસંદ કરો';

  @override
  String visitorAtGate(String name) {
    return '$name ગેટ પર છે';
  }

  @override
  String get leaveAtGate => 'ગેટ પર મૂકો';

  @override
  String get decidedOnCall => 'ગાર્ડ સાથે ફોન પર નક્કી થયું';

  @override
  String get noVisits => 'હજી કોઈ મહેમાન નથી.';

  @override
  String get moreActions => 'વધુ';

  @override
  String get actionParcelCollected => 'સોંપી દીધું';

  @override
  String get enterCodeTitle => 'કોડ દાખલ કરો';

  @override
  String get codeHint => 'મહેમાન અથવા સ્ટાફનો 6 અંકનો કોડ';

  @override
  String get codeInvalid => 'આ કોડ અત્યારે માન્ય નથી.';

  @override
  String get codeUsedUp => 'આ કોડ પહેલેથી વપરાઈ ગયો છે.';

  @override
  String passFor(String flat) {
    return '$flat ના મહેમાન';
  }

  @override
  String validUntil(String time) {
    return '$time સુધી માન્ય';
  }

  @override
  String guestLetIn(String name, String flat) {
    return '$name ને $flat માટે અંદર જવા દીધા.';
  }

  @override
  String get checkIn => 'અંદર નોંધો';

  @override
  String get checkOut => 'બહાર નોંધો';

  @override
  String staffCheckedIn(String name) {
    return '$name અંદર આવ્યા.';
  }

  @override
  String staffCheckedOut(String name) {
    return '$name બહાર ગયા.';
  }

  @override
  String worksFor(String flats) {
    return '$flats માં કામ કરે છે';
  }

  @override
  String policeVerification(String status) {
    return 'પોલીસ ચકાસણી: $status';
  }

  @override
  String get verificationNotSubmitted => 'જમા નથી';

  @override
  String get verificationSubmitted => 'જમા કર્યું';

  @override
  String get verificationVerified => 'ચકાસાયેલ';

  @override
  String get verificationRejected => 'નામંજૂર';

  @override
  String offlineBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count એન્ટ્રી નેટવર્ક આવ્યે સિંક થશે.',
      one: '1 એન્ટ્રી નેટવર્ક આવ્યે સિંક થશે.',
      zero: 'સિંક માટે કંઈ બાકી નથી.',
    );
    return 'નેટવર્ક નથી. કોડ છતાં ચાલશે; $_temp0';
  }

  @override
  String syncingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count એન્ટ્રી સિંક થવાની બાકી.',
      one: '1 એન્ટ્રી સિંક થવાની બાકી.',
    );
    return '$_temp0';
  }

  @override
  String refusedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count એન્ટ્રી નામંજૂર થઈ:',
      one: '1 એન્ટ્રી નામંજૂર થઈ:',
    );
    return '$_temp0';
  }

  @override
  String get dismiss => 'બંધ કરો';

  @override
  String get clear => 'ભૂંસો';

  @override
  String get guestName => 'મહેમાનનું નામ';

  @override
  String get guestPhoneOptional => 'મહેમાનનો મોબાઇલ (વૈકલ્પિક)';

  @override
  String get passOnce => 'આજે એક વાર';

  @override
  String get passDays => 'ઘણા દિવસ';

  @override
  String passDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count દિવસ',
      one: '1 દિવસ',
    );
    return '$_temp0';
  }

  @override
  String get createPass => 'કોડ બનાવો';

  @override
  String passCreatedTitle(String name) {
    return '$name માટે કોડ';
  }

  @override
  String get passShareHelp =>
      'આ કોડ તમારા મહેમાનને મોકલો. ગેટ પર ગાર્ડ આ કોડ પૂછશે.';

  @override
  String get copyMessage => 'સંદેશ કૉપિ કરો';

  @override
  String get copied => 'કૉપિ થયું';

  @override
  String passShareMessage(String society, String code, String time) {
    return '$society: તમારો પ્રવેશ કોડ $code છે. $time સુધી માન્ય. ગાર્ડને બતાવો.';
  }

  @override
  String get activePasses => 'અગાઉથી મંજૂર મહેમાન';

  @override
  String get passOneVisit => 'એક વાર';

  @override
  String get passAnyVisits => 'ગમે તેટલી વાર';

  @override
  String get cancelPass => 'કોડ રદ કરો';

  @override
  String get deliveriesTitle => 'ડિલિવરી';

  @override
  String get ruleAsk => 'દર વખતે મને પૂછો';

  @override
  String get ruleLeaveAtGate => 'ગેટ પર મૂકી દો';

  @override
  String get ruleAllowIn => 'અંદર આવવા દો';

  @override
  String get dailyHelpTitle => 'રોજિંદો સ્ટાફ';

  @override
  String get addDailyHelp => 'સ્ટાફ ઉમેરો';

  @override
  String get noDailyHelp => 'કોઈ સ્ટાફ ઉમેર્યો નથી.';

  @override
  String get serviceMaid => 'કામવાળાં';

  @override
  String get serviceCook => 'રસોઈયા';

  @override
  String get serviceDriver => 'ડ્રાઇવર';

  @override
  String get serviceNanny => 'આયા';

  @override
  String get serviceCarCleaner => 'ગાડી સાફ કરનાર';

  @override
  String get serviceOther => 'અન્ય';

  @override
  String staffCode(String code) {
    return 'પ્રવેશ કોડ $code';
  }

  @override
  String staffAddedHelp(String name, String code) {
    return '$name નો પ્રવેશ કોડ $code છે. તેઓ રોજ ગાર્ડને આ કોડ કહેશે.';
  }

  @override
  String get attendanceTitle => 'હાજરી';

  @override
  String get noAttendance => 'હજી કોઈ એન્ટ્રી નથી.';

  @override
  String inAt(String time) {
    return 'અંદર $time';
  }

  @override
  String outAt(String time) {
    return 'બહાર $time';
  }

  @override
  String parcelCollectedAt(String time) {
    return '$time એ લીધું';
  }

  @override
  String get adminDailyHelp => 'રોજિંદો સ્ટાફ';

  @override
  String get colName => 'નામ';

  @override
  String get colService => 'કામ';

  @override
  String get colPhone => 'મોબાઇલ';

  @override
  String get colVerification => 'પોલીસ ચકાસણી';

  @override
  String get noStaff => 'હજી કોઈ સ્ટાફ નોંધાયેલ નથી.';

  @override
  String get guardVehicle => 'વાહન';

  @override
  String get raiseAlarm => 'એલાર્મ આપો';

  @override
  String get alertKindSos => 'SOS';

  @override
  String get alertKindMedical => 'મેડિકલ';

  @override
  String get alertKindFire => 'આગ';

  @override
  String get alertKindSecurity => 'સુરક્ષા';

  @override
  String get alarmNote => 'શું થઈ રહ્યું છે? (વૈકલ્પિક)';

  @override
  String get sendAlarm => 'એલાર્મ મોકલો';

  @override
  String alertFrom(String kind, String flat) {
    return '$flat તરફથી $kind';
  }

  @override
  String alertSocietyWide(String kind) {
    return 'આખી સોસાયટી માટે $kind એલાર્મ';
  }

  @override
  String get acknowledge => 'હું આવું છું';

  @override
  String get resolve => 'ઉકેલાઈ ગયું';

  @override
  String get alertAcknowledged => 'ગાર્ડ આવી રહ્યા છે.';

  @override
  String get alertSent => 'ગાર્ડ અને કમિટીને જાણ કરી દીધી છે.';

  @override
  String get cancelAlert => 'રદ કરો (ભૂલથી)';

  @override
  String get chooseGate => 'ગેટ પસંદ કરો';

  @override
  String gateRefusedClosed(String gate) {
    return '$gate બંધ છે.';
  }

  @override
  String gateRefusedKind(String gate, String kind) {
    return '$gate પર $kind નથી આવતા. તેમને બીજા ગેટ પર મોકલો.';
  }

  @override
  String gateRefusedVehicles(String gate) {
    return '$gate પર વાહનો નથી આવતા.';
  }

  @override
  String vehicleResident(String flat) {
    return 'રહેવાસીનું વાહન · $flat';
  }

  @override
  String get vehicleUnknown => 'આ નોંધાયેલ રહેવાસીનું વાહન નથી';

  @override
  String get vehicleIn => 'અંદર';

  @override
  String get vehicleOut => 'બહાર';

  @override
  String vehicleLoggedIn(String number) {
    return '$number અંદર નોંધાયું.';
  }

  @override
  String vehicleLoggedOut(String number) {
    return '$number બહાર નોંધાયું.';
  }

  @override
  String get logAsVisitor => 'મહેમાન તરીકે નોંધો';

  @override
  String get sosTitle => 'એલર્ટ મોકલો';

  @override
  String get sosHelp =>
      'ગાર્ડ અને કમિટીને તરત જાણ થશે. તમારા ઇમરજન્સી સંપર્કોને SMS જશે.';

  @override
  String get emergencyContacts => 'ઇમરજન્સી સંપર્કો';

  @override
  String get addContact => 'સંપર્ક ઉમેરો';

  @override
  String get noContacts =>
      'કોઈ ઇમરજન્સી સંપર્ક નથી. SOS મોકલો ત્યારે તેમને SMS જાય છે.';

  @override
  String get adminGates => 'ગેટ';

  @override
  String get addGate => 'ગેટ ઉમેરો';

  @override
  String get gateName => 'ગેટનું નામ';

  @override
  String get gateTakes => 'કોને અંદર આવવા દે છે';

  @override
  String get gateVehicles => 'વાહનોને મંજૂરી';

  @override
  String get gateOpen => 'ખુલ્લો';

  @override
  String get retentionTitle => 'ગોપનીયતા અને રેકોર્ડ રાખવાની મુદત';

  @override
  String get retentionVisits => 'મહેમાનોના રેકોર્ડ કેટલા દિવસ રાખવા';

  @override
  String get retentionPhotos => 'મહેમાનોના ફોટા કેટલા દિવસ રાખવા';

  @override
  String daysCount(int count) {
    return '$count દિવસ';
  }

  @override
  String get retentionHelp =>
      'જૂના રેકોર્ડ અને ફોટા દર રાત્રે આપમેળે કાઢી નાખવામાં આવે છે.';

  @override
  String get gateKindMain => 'મુખ્ય';

  @override
  String get gateKindPedestrian => 'પગપાળા';

  @override
  String get gateKindService => 'સર્વિસ';

  @override
  String get gateKindVehicle => 'વાહન';

  @override
  String get billingHeads => 'બિલિંગ શીર્ષક';

  @override
  String get addHead => 'શીર્ષક ઉમેરો';

  @override
  String get headMethod => 'કેવી રીતે લાગશે';

  @override
  String get methodFixed => 'દરેક ફ્લેટ પર નક્કી રકમ';

  @override
  String get methodPerSqft => 'કાર્પેટ એરિયાના પ્રતિ ચો. ફૂટ';

  @override
  String get methodNonOccupancy =>
      'નોન-ઓક્યુપન્સી (સર્વિસ ચાર્જના %, ભાડૂઆતવાળા ફ્લેટ)';

  @override
  String get rateRupees => 'દર મહિને રકમ (₹)';

  @override
  String get ratePerSqft => 'પ્રતિ ચો. ફૂટ દર મહિને દર (₹)';

  @override
  String get ratePercent => 'સર્વિસ ચાર્જની ટકાવારી';

  @override
  String get creditTo => 'કયા ખાતામાં';

  @override
  String get noHeads =>
      'હજી કોઈ શીર્ષક નથી. મેન્ટેનન્સ, સિંકિંગ ફંડ વગેરે ઉમેરો.';

  @override
  String headRateFixed(String amount) {
    return '$amount દર મહિને';
  }

  @override
  String headRatePerSqft(String amount) {
    return '$amount પ્રતિ ચો. ફૂટ દર મહિને';
  }

  @override
  String headRatePercent(String percent) {
    return 'સર્વિસ ચાર્જના $percent%';
  }

  @override
  String get billsTitle => 'બિલ';

  @override
  String get newBill => 'નવું બિલ';

  @override
  String get firstMonth => 'પહેલો મહિનો';

  @override
  String get periodLabel => 'સમયગાળો';

  @override
  String monthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count મહિના',
      one: '1 મહિનો',
    );
    return '$_temp0';
  }

  @override
  String get dueDate => 'ચુકવણીની તારીખ';

  @override
  String get previewBill => 'પહેલાં જુઓ';

  @override
  String get previewTitle => 'બિલનું પૂર્વાવલોકન';

  @override
  String missingArea(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count ફ્લેટનો કાર્પેટ એરિયા નથી, તેથી તેમના પર પ્રતિ ચો. ફૂટ ચાર્જ લગાવ્યો નથી.',
      one:
          '1 ફ્લેટનો કાર્પેટ એરિયા નથી, તેથી તેના પર પ્રતિ ચો. ફૂટ ચાર્જ લગાવ્યો નથી.',
    );
    return '$_temp0';
  }

  @override
  String get colTotal => 'કુલ';

  @override
  String get createDraft => 'ડ્રાફ્ટ તરીકે સેવ કરો';

  @override
  String get issueBills => 'જારી કરો';

  @override
  String issueConfirm(int count, String amount) {
    return 'કુલ $amount ના $count બિલ જારી કરવા છે? જારી બિલ ખાતામાં નોંધાય છે અને રદ થઈ શકતા નથી.';
  }

  @override
  String get runDraft => 'ડ્રાફ્ટ';

  @override
  String get runIssued => 'જારી';

  @override
  String runSummary(int count, String amount) {
    return '$count બિલ · $amount';
  }

  @override
  String get noBills => 'હજી કોઈ બિલ નથી.';

  @override
  String get adminDues => 'બાકી';

  @override
  String get oneOffCharge => 'એક વખતનો ચાર્જ';

  @override
  String get chargeDescription => 'શેના માટે?';

  @override
  String get amountRupees => 'રકમ (₹)';

  @override
  String get colBalance => 'બાકી';

  @override
  String advanceAmount(String amount) {
    return '$amount એડવાન્સ';
  }

  @override
  String get youOwe => 'તમારે ચૂકવવાના';

  @override
  String get nothingDue => 'કંઈ બાકી નથી';

  @override
  String paidAhead(String amount) {
    return 'એડવાન્સ ચૂકવ્યા: $amount';
  }

  @override
  String invoiceDue(String date) {
    return 'ચૂકવવાની તારીખ $date';
  }

  @override
  String get payComingSoon =>
      'ઑનલાઇન ચુકવણી ટૂંક સમયમાં આવી રહી છે. હાલ સોસાયટી ઓફિસમાં ચૂકવો.';

  @override
  String get payTitle => 'બાકી ચૂકવો';

  @override
  String get payAmount => 'ચૂકવવાની રકમ (₹)';

  @override
  String get payAmountHelp =>
      'તમે થોડો ભાગ, અથવા એડવાન્સ તરીકે વધુ પણ ચૂકવી શકો છો.';

  @override
  String get methodUpi => 'UPI';

  @override
  String get methodCard => 'કાર્ડ';

  @override
  String get methodNetbanking => 'નેટ બેંકિંગ';

  @override
  String get methodCash => 'રોકડ';

  @override
  String get methodCheque => 'ચેક';

  @override
  String get methodBankTransfer => 'બેંક ટ્રાન્સફર';

  @override
  String feeLine(String amount) {
    return 'ફી $amount';
  }

  @override
  String get noFee => 'કોઈ ફી નથી';

  @override
  String payTotal(String amount) {
    return '$amount ચૂકવો';
  }

  @override
  String get paymentWaiting =>
      'ખુલેલા પેજ પર ચુકવણી પૂર્ણ કરો. આ સ્ક્રીન આપમેળે અપડેટ થશે.';

  @override
  String get paymentDone => 'ચુકવણી મળી ગઈ';

  @override
  String receiptNumber(String number) {
    return 'રસીદ $number';
  }

  @override
  String paymentFailed(String reason) {
    return 'ચુકવણી થઈ નહીં: $reason';
  }

  @override
  String get demoConfirmPayment => 'ડેમો: ચૂકવ્યું ગણો';

  @override
  String get onlineNotReady =>
      'આ સોસાયટીમાં હજી ઑનલાઇન ચુકવણી શરૂ થઈ નથી. સોસાયટી ઓફિસમાં ચૂકવો.';

  @override
  String get done => 'થઈ ગયું';

  @override
  String get paymentsTitle => 'ચુકવણીઓ';

  @override
  String get noPayments => 'હજી કોઈ ચુકવણી નથી.';

  @override
  String get recordPayment => 'ચુકવણી નોંધો';

  @override
  String get referenceLabel => 'ચેક નંબર અથવા સંદર્ભ';

  @override
  String get receivedOn => 'મળ્યાની તારીખ';

  @override
  String paymentRecorded(String number) {
    return 'રસીદ $number નોંધાઈ.';
  }

  @override
  String get feeSettingsTitle => 'ઑનલાઇન ચુકવણી ફી';

  @override
  String get feeSettingsHelp =>
      'રહેવાસીઓ ઉપરથી ચૂકવશે તે ફી. UPI હંમેશા મફત છે.';

  @override
  String get cardFee => 'કાર્ડ ફી';

  @override
  String get netbankingFee => 'નેટ બેંકિંગ ફી';

  @override
  String get feeNone => 'નહીં (સોસાયટી ચૂકવશે)';

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String get onlineStatusReady => 'ઑનલાઇન ચુકવણી શરૂ છે.';

  @override
  String get onlineStatusNotReady =>
      'ઑનલાઇન ચુકવણી હજી શરૂ નથી. દરેક સોસાયટીનું પોતાનું મર્ચન્ટ ખાતું શરૂઆતમાં જોડવામાં આવે છે.';

  @override
  String get payStatusPending => 'બાકી';

  @override
  String get payStatusCaptured => 'મળ્યું';

  @override
  String get payStatusFailed => 'નિષ્ફળ';

  @override
  String get interestTitle => 'વ્યાજ અને વિલંબ ફી';

  @override
  String get interestRate => 'વાર્ષિક વ્યાજ (સાદું)';

  @override
  String get graceDays => 'છૂટનો સમયગાળો';

  @override
  String get lateFee => 'દરેક બાકી બિલ પર વિલંબ ફી (₹)';

  @override
  String get interestHelp =>
      'આગલા બિલમાં લાગે છે, ફક્ત બાકી ચાર્જ પર (વ્યાજ પર ક્યારેય નહીં). મહારાષ્ટ્રમાં વધુમાં વધુ 12% વાર્ષિક.';

  @override
  String get defaultersTitle => 'બાકી';

  @override
  String get noDefaulters => 'કોઈ બાકી બિલ નથી.';

  @override
  String get colOverdue => 'બાકી';

  @override
  String get colOldestDue => 'ક્યારથી બાકી';

  @override
  String get colDays => 'દિવસ';

  @override
  String get colReminded => 'છેલ્લું રિમાઇન્ડર';

  @override
  String get remind => 'યાદ અપાવો';

  @override
  String get reminderQueued =>
      'રિમાઇન્ડર કતારમાં છે. તે સવારે 9 થી રાત્રે 8 વચ્ચે મોકલાય છે.';

  @override
  String get kpiCollection => 'છેલ્લા બિલની વસૂલાત';

  @override
  String get kpiOutstanding => 'બાકી રકમ';

  @override
  String get kpiDefaulters => 'બાકીવાળા ફ્લેટ';

  @override
  String overdueSince(String date) {
    return '$date થી બાકી';
  }

  @override
  String get noticesTitle => 'સૂચનાઓ';

  @override
  String get noNotices => 'કોઈ સૂચના નથી.';

  @override
  String get newNotice => 'નવી સૂચના';

  @override
  String get noticeTitleLabel => 'શીર્ષક';

  @override
  String get noticeBodyLabel => 'સંદેશ';

  @override
  String get audienceLabel => 'કોને મોકલવું';

  @override
  String get audienceEveryone => 'બધા';

  @override
  String get audienceBlocks => 'પસંદ કરેલા બ્લોક';

  @override
  String get audienceRoles => 'પસંદ કરેલા લોકો';

  @override
  String get pinNotice => 'ઉપર પિન કરો';

  @override
  String get publish => 'મોકલો';

  @override
  String get emergencyBroadcast => 'ઇમરજન્સી સંદેશ';

  @override
  String get emergencyHelp => 'બધાને તરત જાય છે, પુશ અને SMS થી, રાત્રે પણ.';

  @override
  String get emergencyConfirm => 'આ ઇમરજન્સી સંદેશ હમણાં બધાને મોકલવો છે?';

  @override
  String get emergencyLabel => 'ઇમરજન્સી';

  @override
  String get pinnedLabel => 'પિન કરેલું';

  @override
  String readCount(int read, int audience) {
    return '$audience માંથી $read એ વાંચ્યું';
  }

  @override
  String get noticeSent => 'સૂચના મોકલાઈ ગઈ.';

  @override
  String get roleCommittee => 'કમિટી';

  @override
  String get categoryLabel => 'શેના વિશે છે?';

  @override
  String get whereLabel => 'ક્યાં?';

  @override
  String get whereMyFlat => 'મારો ફ્લેટ';

  @override
  String get whereCommon => 'સામાન્ય વિસ્તાર';

  @override
  String get locationLabel => 'કઈ જગ્યા? (લિફ્ટ, લોબી, પાર્કિંગ…)';

  @override
  String get describeProblem => 'સમસ્યા જણાવો';

  @override
  String get addPhoto => 'ફોટો ઉમેરો';

  @override
  String photosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ફોટા',
      one: '1 ફોટો',
    );
    return '$_temp0';
  }

  @override
  String get submitComplaint => 'જમા કરો';

  @override
  String complaintRaised(int number) {
    return 'ફરિયાદ #$number નોંધાઈ.';
  }

  @override
  String get noComplaints => 'કોઈ ફરિયાદ નથી.';

  @override
  String get tStatusOpen => 'ખુલ્લી';

  @override
  String get tStatusAssigned => 'સોંપાઈ';

  @override
  String get tStatusInProgress => 'કામ ચાલુ છે';

  @override
  String get tStatusResolved => 'ઉકેલાઈ';

  @override
  String get tStatusClosed => 'બંધ';

  @override
  String get tStatusReopened => 'ફરી ખોલી';

  @override
  String dueBy(String time) {
    return '$time સુધી';
  }

  @override
  String get overdueLabel => 'સમય વીતી ગયો';

  @override
  String get commentHint => 'ટિપ્પણી લખો';

  @override
  String get fixedButton => 'ઠીક થઈ ગયું';

  @override
  String get notFixedButton => 'હજી ઠીક નથી';

  @override
  String get whatIsWrong => 'હજી શું ખોટું છે?';

  @override
  String get rateService => 'કામ કેવું રહ્યું?';

  @override
  String get societyOffice => 'સોસાયટી ઓફિસ';

  @override
  String get assignTo => 'કોને સોંપવું';

  @override
  String get startWork => 'કામ શરૂ કરો';

  @override
  String get resolveLabel => 'ઉકેલાયું ગણો';

  @override
  String get resolutionNote => 'શું કર્યું? (વૈકલ્પિક)';

  @override
  String get kpiOpenComplaints => 'ખુલ્લી ફરિયાદો';

  @override
  String get kpiOverdueComplaints => 'સમય વીતી ગયેલી ફરિયાદો';
}
