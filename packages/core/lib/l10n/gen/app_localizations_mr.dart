// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Marathi (`mr`).
class AppLocalizationsMr extends AppLocalizations {
  AppLocalizationsMr([String locale = 'mr']) : super(locale);

  @override
  String get appName => 'अंगण';

  @override
  String get loginTitle => 'तुमच्या मोबाइल नंबरने लॉग इन करा';

  @override
  String get phoneLabel => 'मोबाइल नंबर';

  @override
  String get sendOtp => 'OTP पाठवा';

  @override
  String get otpLabel => '6 अंकी OTP';

  @override
  String get verify => 'पडताळा';

  @override
  String get demoModeNotice =>
      'डेमो मोड: सर्व्हर जोडलेला नाही. कोणताही 10 अंकी नंबर आणि OTP 123456 चालेल.';

  @override
  String get chooseRole => 'या रूपात पुढे जा';

  @override
  String get roleResident => 'रहिवासी';

  @override
  String get roleGuard => 'गार्ड';

  @override
  String get navHome => 'होम';

  @override
  String get navVisitors => 'पाहुणे';

  @override
  String get navDues => 'थकबाकी';

  @override
  String get navHelpdesk => 'तक्रारी';

  @override
  String get duesTitle => 'मेंटेनन्स थकबाकी';

  @override
  String get payNow => 'आता भरा';

  @override
  String get preapproveGuest => 'पाहुण्याला आधीच परवानगी द्या';

  @override
  String get raiseComplaint => 'तक्रार नोंदवा';

  @override
  String get sos => 'SOS';

  @override
  String get guardNewVisitor => 'नवीन पाहुणा';

  @override
  String get guardDelivery => 'डिलिव्हरी';

  @override
  String get guardDailyHelp => 'रोजचे कर्मचारी';

  @override
  String get guardEnterCode => 'पाहुण्याचा कोड टाका';

  @override
  String get approve => 'मंजूर करा';

  @override
  String get deny => 'नाकारा';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get adminDashboard => 'डॅशबोर्ड';

  @override
  String get adminBilling => 'बिलिंग';

  @override
  String get adminMembers => 'सभासद';

  @override
  String get adminHelpdesk => 'तक्रारी';

  @override
  String get adminNotices => 'सूचना';

  @override
  String get collectionRate => 'या महिन्याची वसुली';

  @override
  String get openTickets => 'प्रलंबित तक्रारी';

  @override
  String get visitorsToday => 'आजचे पाहुणे';

  @override
  String get chooseSociety => 'सोसायटी निवडा';

  @override
  String get noMemberships =>
      'तुमचा मोबाइल नंबर अजून कोणत्याही सोसायटीशी जोडलेला नाही. तुमच्या कमिटीला जोडायला सांगा.';

  @override
  String get switchSociety => 'सोसायटी बदला';

  @override
  String get retry => 'पुन्हा प्रयत्न करा';

  @override
  String get loadFailed => 'लोड झाले नाही. कनेक्शन तपासून पुन्हा प्रयत्न करा.';

  @override
  String get setupTitle => 'तुमची सोसायटी सेट करा';

  @override
  String get setupIntro =>
      'तुम्ही अॅडमिन असाल. कमिटी सदस्यांना नंतर जोडू शकता.';

  @override
  String get societyName => 'सोसायटीचे नाव';

  @override
  String get legalName => 'नोंदणीकृत नाव (ऐच्छिक)';

  @override
  String get registrationNumber => 'नोंदणी क्रमांक (ऐच्छिक)';

  @override
  String get stateLabel => 'राज्य';

  @override
  String get stateMH => 'महाराष्ट्र';

  @override
  String get stateGJ => 'गुजरात';

  @override
  String get city => 'शहर';

  @override
  String get address => 'पत्ता (ऐच्छिक)';

  @override
  String get createSociety => 'सोसायटी तयार करा';

  @override
  String get requiredField => 'आवश्यक';

  @override
  String get membersEmpty =>
      'अजून एकही फ्लॅट नाही. सुरुवात करण्यासाठी Excel मधून इम्पोर्ट करा.';

  @override
  String get downloadTemplate => 'टेम्पलेट डाउनलोड करा';

  @override
  String get importExcel => 'Excel मधून इम्पोर्ट करा';

  @override
  String get colFlat => 'फ्लॅट';

  @override
  String get colFloor => 'मजला';

  @override
  String get colArea => 'क्षेत्रफळ (चौ. फूट)';

  @override
  String get colType => 'प्रकार';

  @override
  String get colOwners => 'मालक';

  @override
  String get colTenants => 'भाडेकरू';

  @override
  String get colInvites => 'आमंत्रणे';

  @override
  String flatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ्लॅट',
      one: '1 फ्लॅट',
    );
    return '$_temp0';
  }

  @override
  String get importPreviewTitle => 'इम्पोर्टपूर्वी तपासा';

  @override
  String importOwners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मालकांना आमंत्रण',
      one: '1 मालकाला आमंत्रण',
    );
    return '$_temp0';
  }

  @override
  String importTenants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count भाडेकरूंना आमंत्रण',
      one: '1 भाडेकरूला आमंत्रण',
    );
    return '$_temp0';
  }

  @override
  String importDues(String amount) {
    return 'सुरुवातीची थकबाकी $amount';
  }

  @override
  String importErrorsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चुका दुरुस्त करा',
      one: '1 चूक दुरुस्त करा',
    );
    return '$_temp0';
  }

  @override
  String get importErrorsHelp =>
      'या चुका शीटमध्ये दुरुस्त करून पुन्हा इम्पोर्ट करा. अजून काहीही सेव्ह झालेले नाही.';

  @override
  String importWarningsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सूचना',
      one: '1 सूचना',
    );
    return '$_temp0';
  }

  @override
  String importConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ्लॅट इम्पोर्ट करा',
      one: '1 फ्लॅट इम्पोर्ट करा',
    );
    return '$_temp0';
  }

  @override
  String importDone(int created, int updated, int invites) {
    return 'इम्पोर्ट झाले: $created नवीन फ्लॅट, $updated अपडेट, $invites आमंत्रणे.';
  }

  @override
  String get cancel => 'रद्द करा';

  @override
  String issueRow(int row) {
    return 'ओळ $row';
  }

  @override
  String get issueNotExcel =>
      'ही Excel .xlsx फाइल नाही. Excel मध्ये Save As निवडून Excel Workbook म्हणून सेव्ह करा.';

  @override
  String get issueNoHeader =>
      'Flat number कॉलम सापडला नाही. टेम्पलेटपासून सुरुवात करा.';

  @override
  String get issueEmpty => 'शीटमध्ये एकही फ्लॅट नाही.';

  @override
  String get issueTooMany => 'एका वेळी जास्तीत जास्त 5,000 फ्लॅट इम्पोर्ट करा.';

  @override
  String get issueMissingNumber => 'फ्लॅट नंबर नाही.';

  @override
  String issueDuplicate(String flat, int other) {
    return '$flat ओळ $other मध्येही आहे.';
  }

  @override
  String issueInvalidPhone(String value) {
    return '\"$value\" हा योग्य 10 अंकी मोबाइल नंबर नाही.';
  }

  @override
  String issueInvalidNumber(String value) {
    return '\"$value\" ही योग्य संख्या नाही.';
  }

  @override
  String issueInvalidAmount(String value) {
    return '\"$value\" ही योग्य रक्कम नाही.';
  }

  @override
  String get issueSamePhone => 'मालक आणि भाडेकरूचा मोबाइल नंबर एकच आहे.';

  @override
  String get issueNameWithoutPhone =>
      'मोबाइल नंबर नाही, त्यामुळे यांना आमंत्रण जाणार नाही.';

  @override
  String get fieldFile => 'फाइल';

  @override
  String get fieldBlock => 'विंग';

  @override
  String get fieldNumber => 'फ्लॅट नंबर';

  @override
  String get fieldFloor => 'मजला';

  @override
  String get fieldArea => 'कार्पेट एरिया';

  @override
  String get fieldType => 'फ्लॅटचा प्रकार';

  @override
  String get fieldOwnerName => 'मालकाचे नाव';

  @override
  String get fieldOwnerPhone => 'मालकाचा मोबाइल';

  @override
  String get fieldTenantName => 'भाडेकरूचे नाव';

  @override
  String get fieldTenantPhone => 'भाडेकरूचा मोबाइल';

  @override
  String get fieldBalance => 'सुरुवातीची थकबाकी';

  @override
  String importFailed(String reason) {
    return 'इम्पोर्ट झाले नाही: $reason';
  }

  @override
  String get myFlat => 'माझा फ्लॅट';

  @override
  String get sectionPeople => 'व्यक्ती';

  @override
  String get sectionVehicles => 'वाहने';

  @override
  String get sectionPets => 'पाळीव प्राणी';

  @override
  String get sectionPrivacy => 'डिरेक्टरीतील गोपनीयता';

  @override
  String get addPerson => 'व्यक्ती जोडा';

  @override
  String get addVehicle => 'वाहन जोडा';

  @override
  String get addPet => 'पाळीव प्राणी जोडा';

  @override
  String get roleOwner => 'मालक';

  @override
  String get roleTenant => 'भाडेकरू';

  @override
  String get roleFamily => 'कुटुंब';

  @override
  String get you => 'तुम्ही';

  @override
  String get statusInvited => 'आमंत्रित. लॉग इन करताच जोडले जातील.';

  @override
  String get statusAwaiting => 'कमिटीच्या मंजुरीची प्रतीक्षा';

  @override
  String get nameLabel => 'नाव';

  @override
  String get nameOptional => 'नाव (ऐच्छिक)';

  @override
  String get addingAs => 'कोणत्या नात्याने जोडत आहात';

  @override
  String get save => 'सेव्ह करा';

  @override
  String get remove => 'काढा';

  @override
  String removePersonConfirm(String name) {
    return '$name यांना या फ्लॅटमधून काढायचे?';
  }

  @override
  String get personAdded =>
      'आमंत्रण पाठवले. या नंबरने लॉग इन करताच ते जोडले जातील.';

  @override
  String get personAwaiting => 'मंजुरीसाठी कमिटीकडे पाठवले.';

  @override
  String get vehicleNumber => 'नोंदणी क्रमांक';

  @override
  String get vehicleInvalid => 'MH 12 AB 1234 सारखा नोंदणी क्रमांक टाका';

  @override
  String get vehicleKindCar => 'कार';

  @override
  String get vehicleKindTwoWheeler => 'दुचाकी';

  @override
  String get vehicleKindOther => 'इतर';

  @override
  String get makeModel => 'कंपनी आणि मॉडेल (ऐच्छिक)';

  @override
  String get colour => 'रंग (ऐच्छिक)';

  @override
  String get parkingSlot => 'पार्किंग स्लॉट (ऐच्छिक)';

  @override
  String get petName => 'पाळीव प्राण्याचे नाव';

  @override
  String get species => 'प्रकार';

  @override
  String get speciesDog => 'कुत्रा';

  @override
  String get speciesCat => 'मांजर';

  @override
  String get speciesOther => 'इतर';

  @override
  String get breed => 'जात (ऐच्छिक)';

  @override
  String get noVehicles => 'एकही वाहन जोडलेले नाही.';

  @override
  String get noPets => 'एकही पाळीव प्राणी जोडलेला नाही.';

  @override
  String get directoryListMe => 'सोसायटी डिरेक्टरीत मला दाखवा';

  @override
  String get directoryListMeHelp =>
      'शेजाऱ्यांना तुमचे नाव आणि फ्लॅट नंबर दिसेल.';

  @override
  String get directoryShowPhone => 'माझा मोबाइल नंबरही दाखवा';

  @override
  String get societyDirectory => 'सोसायटी डिरेक्टरी';

  @override
  String get directoryEmpty => 'अजून कोणीही डिरेक्टरीत दिसणे निवडलेले नाही.';

  @override
  String get invalidPhone => 'योग्य 10 अंकी मोबाइल नंबर टाका';

  @override
  String actionFailed(String reason) {
    return 'हे करता आले नाही: $reason';
  }

  @override
  String sendInvites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आमंत्रणे पाठवा',
      one: '1 आमंत्रण पाठवा',
    );
    return '$_temp0';
  }

  @override
  String invitesSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आमंत्रणे पाठवली.',
      one: '1 आमंत्रण पाठवले.',
    );
    return '$_temp0';
  }

  @override
  String invitesFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count पाठवता आली नाहीत. नंतर पुन्हा प्रयत्न करा.',
      one: '1 पाठवता आले नाही. नंतर पुन्हा प्रयत्न करा.',
    );
    return '$_temp0';
  }

  @override
  String get colStatus => 'स्थिती';

  @override
  String statusJoined(int count) {
    return '$count जोडले';
  }

  @override
  String get statusNotSent => 'पाठवले नाही';

  @override
  String get statusSent => 'आमंत्रित';

  @override
  String get requireApproval =>
      'रहिवाशांनी जोडलेल्या व्यक्तींना कमिटीची मंजुरी';

  @override
  String get requireApprovalHelp =>
      'सुरू असल्यास, रहिवाशांनी जोडलेले भाडेकरू आणि कुटुंबीय तुमच्या मंजुरीनंतरच जोडले जातील.';

  @override
  String approvalsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count व्यक्ती मंजुरीच्या प्रतीक्षेत',
      one: '1 व्यक्ती मंजुरीच्या प्रतीक्षेत',
    );
    return '$_temp0';
  }

  @override
  String approvalAddedBy(String name) {
    return '$name यांनी जोडले';
  }

  @override
  String get decline => 'नाकारा';

  @override
  String get atTheGate => 'गेटवर';

  @override
  String get noVisitorsToday => 'आज अजून एकही पाहुणा नाही.';

  @override
  String get visitorName => 'पाहुण्याचे नाव';

  @override
  String get visitorPhoneOptional => 'पाहुण्याचा मोबाइल (ऐच्छिक)';

  @override
  String get purposeLabel => 'येण्याचे कारण';

  @override
  String get kindGuest => 'पाहुणा';

  @override
  String get kindDelivery => 'डिलिव्हरी';

  @override
  String get kindCab => 'कॅब';

  @override
  String get kindService => 'सर्व्हिस';

  @override
  String get kindDailyHelp => 'रोजचे कर्मचारी';

  @override
  String get whichFlat => 'कोणता फ्लॅट?';

  @override
  String get searchFlat => 'फ्लॅट शोधा';

  @override
  String get takePhoto => 'फोटो घ्या';

  @override
  String get retakePhoto => 'पुन्हा घ्या';

  @override
  String get vehicleOptional => 'वाहन क्रमांक (ऐच्छिक)';

  @override
  String get sendForApproval => 'मंजुरीसाठी पाठवा';

  @override
  String requestSent(String flat) {
    return '$flat ला पाठवले. उत्तराची वाट पाहत आहे.';
  }

  @override
  String get statusWaiting => 'फ्लॅटच्या उत्तराची वाट';

  @override
  String get statusApproved => 'मंजूर';

  @override
  String get statusDenied => 'नाकारले';

  @override
  String get statusLeftAtGate => 'गेटवर ठेवा';

  @override
  String get statusInside => 'आत';

  @override
  String get statusExited => 'गेले';

  @override
  String get statusExpired => 'रद्द';

  @override
  String get actionApprovedByCall => 'फोनवर मंजूर';

  @override
  String get actionDeniedByCall => 'फोनवर नाकारले';

  @override
  String get actionCancel => 'पाहुणा निघून गेला';

  @override
  String get actionLetIn => 'आत सोडा';

  @override
  String get actionExit => 'बाहेर गेले';

  @override
  String get comingSoon => 'पुढच्या अपडेटमध्ये येईल';

  @override
  String get chooseFlatFirst => 'फ्लॅट निवडा';

  @override
  String visitorAtGate(String name) {
    return '$name गेटवर आहेत';
  }

  @override
  String get leaveAtGate => 'गेटवर ठेवा';

  @override
  String get decidedOnCall => 'गार्डशी फोनवर ठरले';

  @override
  String get noVisits => 'अजून एकही पाहुणा नाही.';

  @override
  String get moreActions => 'आणखी';

  @override
  String get actionParcelCollected => 'सुपूर्द केले';

  @override
  String get enterCodeTitle => 'कोड टाका';

  @override
  String get codeHint => 'पाहुणे किंवा कर्मचाऱ्यांचा 6 अंकी कोड';

  @override
  String get codeInvalid => 'हा कोड सध्या वैध नाही.';

  @override
  String get codeUsedUp => 'हा कोड आधीच वापरला गेला आहे.';

  @override
  String passFor(String flat) {
    return '$flat चे पाहुणे';
  }

  @override
  String validUntil(String time) {
    return '$time पर्यंत वैध';
  }

  @override
  String guestLetIn(String name, String flat) {
    return '$name यांना $flat साठी आत सोडले.';
  }

  @override
  String get checkIn => 'आत नोंदवा';

  @override
  String get checkOut => 'बाहेर नोंदवा';

  @override
  String staffCheckedIn(String name) {
    return '$name आत आले.';
  }

  @override
  String staffCheckedOut(String name) {
    return '$name बाहेर गेले.';
  }

  @override
  String worksFor(String flats) {
    return '$flats येथे काम करतात';
  }

  @override
  String policeVerification(String status) {
    return 'पोलीस पडताळणी: $status';
  }

  @override
  String get verificationNotSubmitted => 'सादर नाही';

  @override
  String get verificationSubmitted => 'सादर केले';

  @override
  String get verificationVerified => 'पडताळले';

  @override
  String get verificationRejected => 'नाकारले';

  @override
  String offlineBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नोंदी नेटवर्क आल्यावर सिंक होतील.',
      one: '1 नोंद नेटवर्क आल्यावर सिंक होईल.',
      zero: 'सिंकसाठी काहीही बाकी नाही.',
    );
    return 'नेटवर्क नाही. कोड तरीही चालतील; $_temp0';
  }

  @override
  String syncingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नोंदी सिंक होणे बाकी.',
      one: '1 नोंद सिंक होणे बाकी.',
    );
    return '$_temp0';
  }

  @override
  String refusedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नोंदी नाकारल्या गेल्या:',
      one: '1 नोंद नाकारली गेली:',
    );
    return '$_temp0';
  }

  @override
  String get dismiss => 'बंद करा';

  @override
  String get clear => 'पुसा';

  @override
  String get guestName => 'पाहुण्याचे नाव';

  @override
  String get guestPhoneOptional => 'पाहुण्याचा मोबाइल (ऐच्छिक)';

  @override
  String get passOnce => 'आज एकदा';

  @override
  String get passDays => 'अनेक दिवस';

  @override
  String passDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिवस',
      one: '1 दिवस',
    );
    return '$_temp0';
  }

  @override
  String get createPass => 'कोड तयार करा';

  @override
  String passCreatedTitle(String name) {
    return '$name साठी कोड';
  }

  @override
  String get passShareHelp =>
      'हा कोड तुमच्या पाहुण्यांना पाठवा. गेटवर गार्ड हा कोड विचारतील.';

  @override
  String get copyMessage => 'संदेश कॉपी करा';

  @override
  String get copied => 'कॉपी झाले';

  @override
  String passShareMessage(String society, String code, String time) {
    return '$society: तुमचा प्रवेश कोड $code आहे. $time पर्यंत वैध. गार्डला दाखवा.';
  }

  @override
  String get activePasses => 'आधीच मंजूर पाहुणे';

  @override
  String get passOneVisit => 'एकदा';

  @override
  String get passAnyVisits => 'कितीही वेळा';

  @override
  String get cancelPass => 'कोड रद्द करा';

  @override
  String get deliveriesTitle => 'डिलिव्हरी';

  @override
  String get ruleAsk => 'प्रत्येक वेळी मला विचारा';

  @override
  String get ruleLeaveAtGate => 'गेटवर ठेवा';

  @override
  String get ruleAllowIn => 'आत येऊ द्या';

  @override
  String get dailyHelpTitle => 'रोजचे कर्मचारी';

  @override
  String get addDailyHelp => 'कर्मचारी जोडा';

  @override
  String get noDailyHelp => 'एकही कर्मचारी जोडलेला नाही.';

  @override
  String get serviceMaid => 'मोलकरीण';

  @override
  String get serviceCook => 'स्वयंपाकी';

  @override
  String get serviceDriver => 'ड्रायव्हर';

  @override
  String get serviceNanny => 'आया';

  @override
  String get serviceCarCleaner => 'गाडी धुणारे';

  @override
  String get serviceOther => 'इतर';

  @override
  String staffCode(String code) {
    return 'प्रवेश कोड $code';
  }

  @override
  String staffAddedHelp(String name, String code) {
    return '$name यांचा प्रवेश कोड $code आहे. ते रोज गार्डला हा कोड सांगतील.';
  }

  @override
  String get attendanceTitle => 'हजेरी';

  @override
  String get noAttendance => 'अजून एकही नोंद नाही.';

  @override
  String inAt(String time) {
    return 'आत $time';
  }

  @override
  String outAt(String time) {
    return 'बाहेर $time';
  }

  @override
  String parcelCollectedAt(String time) {
    return '$time ला घेतले';
  }

  @override
  String get adminDailyHelp => 'रोजचे कर्मचारी';

  @override
  String get colName => 'नाव';

  @override
  String get colService => 'काम';

  @override
  String get colPhone => 'मोबाइल';

  @override
  String get colVerification => 'पोलीस पडताळणी';

  @override
  String get noStaff => 'अजून एकही कर्मचारी नोंदलेला नाही.';

  @override
  String get guardVehicle => 'वाहन';

  @override
  String get raiseAlarm => 'अलार्म द्या';

  @override
  String get alertKindSos => 'SOS';

  @override
  String get alertKindMedical => 'वैद्यकीय';

  @override
  String get alertKindFire => 'आग';

  @override
  String get alertKindSecurity => 'सुरक्षा';

  @override
  String get alarmNote => 'काय होत आहे? (ऐच्छिक)';

  @override
  String get sendAlarm => 'अलार्म पाठवा';

  @override
  String alertFrom(String kind, String flat) {
    return '$flat कडून $kind';
  }

  @override
  String alertSocietyWide(String kind) {
    return 'संपूर्ण सोसायटीसाठी $kind अलार्म';
  }

  @override
  String get acknowledge => 'मी येत आहे';

  @override
  String get resolve => 'सुटले';

  @override
  String get alertAcknowledged => 'गार्ड येत आहेत.';

  @override
  String get alertSent => 'गार्ड आणि कमिटीला कळवले आहे.';

  @override
  String get cancelAlert => 'रद्द करा (चुकून)';

  @override
  String get chooseGate => 'गेट निवडा';

  @override
  String gateRefusedClosed(String gate) {
    return '$gate बंद आहे.';
  }

  @override
  String gateRefusedKind(String gate, String kind) {
    return '$gate येथे $kind येत नाहीत. त्यांना दुसऱ्या गेटवर पाठवा.';
  }

  @override
  String gateRefusedVehicles(String gate) {
    return '$gate येथे वाहने येत नाहीत.';
  }

  @override
  String vehicleResident(String flat) {
    return 'रहिवाशांचे वाहन · $flat';
  }

  @override
  String get vehicleUnknown => 'हे नोंदलेले रहिवासी वाहन नाही';

  @override
  String get vehicleIn => 'आत';

  @override
  String get vehicleOut => 'बाहेर';

  @override
  String vehicleLoggedIn(String number) {
    return '$number आत नोंदवले.';
  }

  @override
  String vehicleLoggedOut(String number) {
    return '$number बाहेर नोंदवले.';
  }

  @override
  String get logAsVisitor => 'पाहुणा म्हणून नोंदवा';

  @override
  String get sosTitle => 'अलर्ट पाठवा';

  @override
  String get sosHelp =>
      'गार्ड आणि कमिटीला लगेच कळेल. तुमच्या आपत्कालीन संपर्कांना SMS जाईल.';

  @override
  String get emergencyContacts => 'आपत्कालीन संपर्क';

  @override
  String get addContact => 'संपर्क जोडा';

  @override
  String get noContacts =>
      'एकही आपत्कालीन संपर्क नाही. SOS पाठवल्यावर त्यांना SMS जातो.';

  @override
  String get adminGates => 'गेट';

  @override
  String get addGate => 'गेट जोडा';

  @override
  String get gateName => 'गेटचे नाव';

  @override
  String get gateTakes => 'कोणाला आत सोडते';

  @override
  String get gateVehicles => 'वाहनांना परवानगी';

  @override
  String get gateOpen => 'उघडे';

  @override
  String get retentionTitle => 'गोपनीयता आणि नोंदी ठेवण्याचा कालावधी';

  @override
  String get retentionVisits => 'पाहुण्यांच्या नोंदी किती दिवस ठेवायच्या';

  @override
  String get retentionPhotos => 'पाहुण्यांचे फोटो किती दिवस ठेवायचे';

  @override
  String daysCount(int count) {
    return '$count दिवस';
  }

  @override
  String get retentionHelp =>
      'जुन्या नोंदी आणि फोटो दररोज रात्री आपोआप हटवले जातात.';

  @override
  String get gateKindMain => 'मुख्य';

  @override
  String get gateKindPedestrian => 'पादचारी';

  @override
  String get gateKindService => 'सर्व्हिस';

  @override
  String get gateKindVehicle => 'वाहन';

  @override
  String get billingHeads => 'बिलिंग शीर्ष';

  @override
  String get addHead => 'शीर्ष जोडा';

  @override
  String get headMethod => 'कसे आकारले जाईल';

  @override
  String get methodFixed => 'प्रत्येक फ्लॅटसाठी ठरावीक रक्कम';

  @override
  String get methodPerSqft => 'कार्पेट एरियाच्या प्रति चौ. फूट';

  @override
  String get methodNonOccupancy =>
      'नॉन-ऑक्युपन्सी (सेवा शुल्काचे %, भाडेकरू असलेले फ्लॅट)';

  @override
  String get rateRupees => 'दरमहा रक्कम (₹)';

  @override
  String get ratePerSqft => 'प्रति चौ. फूट दरमहा दर (₹)';

  @override
  String get ratePercent => 'सेवा शुल्काची टक्केवारी';

  @override
  String get creditTo => 'कोणत्या खात्यात';

  @override
  String get noHeads =>
      'अजून एकही शीर्ष नाही. देखभाल, सिंकिंग फंड इत्यादी जोडा.';

  @override
  String headRateFixed(String amount) {
    return '$amount दरमहा';
  }

  @override
  String headRatePerSqft(String amount) {
    return '$amount प्रति चौ. फूट दरमहा';
  }

  @override
  String headRatePercent(String percent) {
    return 'सेवा शुल्काच्या $percent%';
  }

  @override
  String get billsTitle => 'बिले';

  @override
  String get newBill => 'नवीन बिल';

  @override
  String get firstMonth => 'पहिला महिना';

  @override
  String get periodLabel => 'कालावधी';

  @override
  String monthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महिने',
      one: '1 महिना',
    );
    return '$_temp0';
  }

  @override
  String get dueDate => 'देय तारीख';

  @override
  String get previewBill => 'आधी पाहा';

  @override
  String get previewTitle => 'बिलाचे पूर्वावलोकन';

  @override
  String missingArea(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count फ्लॅटचा कार्पेट एरिया नाही, म्हणून त्यांवर प्रति चौ. फूट शुल्क लावलेले नाही.',
      one:
          '1 फ्लॅटचा कार्पेट एरिया नाही, म्हणून त्यावर प्रति चौ. फूट शुल्क लावलेले नाही.',
    );
    return '$_temp0';
  }

  @override
  String get colTotal => 'एकूण';

  @override
  String get createDraft => 'मसुदा म्हणून सेव्ह करा';

  @override
  String get issueBills => 'जारी करा';

  @override
  String issueConfirm(int count, String amount) {
    return 'एकूण $amount ची $count बिले जारी करायची? जारी केलेली बिले हिशेबात नोंदवली जातात आणि रद्द करता येत नाहीत.';
  }

  @override
  String get runDraft => 'मसुदा';

  @override
  String get runIssued => 'जारी';

  @override
  String runSummary(int count, String amount) {
    return '$count बिले · $amount';
  }

  @override
  String get noBills => 'अजून एकही बिल नाही.';

  @override
  String get adminDues => 'थकबाकी';

  @override
  String get oneOffCharge => 'एकवेळचे शुल्क';

  @override
  String get chargeDescription => 'कशासाठी?';

  @override
  String get amountRupees => 'रक्कम (₹)';

  @override
  String get colBalance => 'शिल्लक';

  @override
  String advanceAmount(String amount) {
    return '$amount आगाऊ';
  }

  @override
  String get youOwe => 'तुमची थकबाकी';

  @override
  String get nothingDue => 'काहीही थकबाकी नाही';

  @override
  String paidAhead(String amount) {
    return 'आगाऊ भरले: $amount';
  }

  @override
  String invoiceDue(String date) {
    return 'देय $date';
  }

  @override
  String get payComingSoon =>
      'ऑनलाइन पेमेंट लवकरच येत आहे. तोपर्यंत सोसायटी ऑफिसमध्ये भरा.';

  @override
  String get payTitle => 'थकबाकी भरा';

  @override
  String get payAmount => 'भरायची रक्कम (₹)';

  @override
  String get payAmountHelp =>
      'तुम्ही काही भाग, किंवा आगाऊ म्हणून जास्तही भरू शकता.';

  @override
  String get methodUpi => 'UPI';

  @override
  String get methodCard => 'कार्ड';

  @override
  String get methodNetbanking => 'नेट बँकिंग';

  @override
  String get methodCash => 'रोख';

  @override
  String get methodCheque => 'धनादेश';

  @override
  String get methodBankTransfer => 'बँक ट्रान्सफर';

  @override
  String feeLine(String amount) {
    return 'शुल्क $amount';
  }

  @override
  String get noFee => 'शुल्क नाही';

  @override
  String payTotal(String amount) {
    return '$amount भरा';
  }

  @override
  String get paymentWaiting =>
      'उघडलेल्या पानावर पेमेंट पूर्ण करा. ही स्क्रीन आपोआप अपडेट होईल.';

  @override
  String get paymentDone => 'पेमेंट मिळाले';

  @override
  String receiptNumber(String number) {
    return 'पावती $number';
  }

  @override
  String paymentFailed(String reason) {
    return 'पेमेंट झाले नाही: $reason';
  }

  @override
  String get demoConfirmPayment => 'डेमो: भरले म्हणून नोंदवा';

  @override
  String get onlineNotReady =>
      'या सोसायटीसाठी ऑनलाइन पेमेंट अजून सुरू झालेले नाही. सोसायटी ऑफिसमध्ये भरा.';

  @override
  String get done => 'झाले';

  @override
  String get paymentsTitle => 'पेमेंट';

  @override
  String get noPayments => 'अजून एकही पेमेंट नाही.';

  @override
  String get recordPayment => 'पेमेंट नोंदवा';

  @override
  String get referenceLabel => 'धनादेश क्रमांक किंवा संदर्भ';

  @override
  String get receivedOn => 'मिळाल्याची तारीख';

  @override
  String paymentRecorded(String number) {
    return 'पावती $number नोंदवली.';
  }

  @override
  String get feeSettingsTitle => 'ऑनलाइन पेमेंट शुल्क';

  @override
  String get feeSettingsHelp =>
      'रहिवासी वरून भरतील ते शुल्क. UPI नेहमी मोफत आहे.';

  @override
  String get cardFee => 'कार्ड शुल्क';

  @override
  String get netbankingFee => 'नेट बँकिंग शुल्क';

  @override
  String get feeNone => 'नाही (सोसायटी भरेल)';

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String get onlineStatusReady => 'ऑनलाइन पेमेंट सुरू आहे.';

  @override
  String get onlineStatusNotReady =>
      'ऑनलाइन पेमेंट अजून सुरू नाही. प्रत्येक सोसायटीचे स्वतःचे मर्चंट खाते सुरुवातीला जोडले जाते.';

  @override
  String get payStatusPending => 'प्रलंबित';

  @override
  String get payStatusCaptured => 'मिळाले';

  @override
  String get payStatusFailed => 'अयशस्वी';

  @override
  String get interestTitle => 'व्याज आणि विलंब शुल्क';

  @override
  String get interestRate => 'वार्षिक व्याज (सरळ)';

  @override
  String get graceDays => 'सवलत कालावधी';

  @override
  String get lateFee => 'प्रत्येक थकीत बिलावर विलंब शुल्क (₹)';

  @override
  String get interestHelp =>
      'पुढच्या बिलात लागते, फक्त थकीत शुल्कावर (व्याजावर कधीच नाही). महाराष्ट्रात जास्तीत जास्त 12% वार्षिक.';

  @override
  String get defaultersTitle => 'थकीत';

  @override
  String get noDefaulters => 'एकही थकीत बिल नाही.';

  @override
  String get colOverdue => 'थकीत';

  @override
  String get colOldestDue => 'केव्हापासून देय';

  @override
  String get colDays => 'दिवस';

  @override
  String get colReminded => 'शेवटचे स्मरण';

  @override
  String get remind => 'आठवण करून द्या';

  @override
  String get reminderQueued =>
      'स्मरण रांगेत आहे. ते सकाळी 9 ते रात्री 8 दरम्यान पाठवले जाते.';

  @override
  String get kpiCollection => 'मागील बिलाची वसुली';

  @override
  String get kpiOutstanding => 'थकीत रक्कम';

  @override
  String get kpiDefaulters => 'थकीत फ्लॅट';

  @override
  String overdueSince(String date) {
    return '$date पासून थकीत';
  }

  @override
  String get noticesTitle => 'सूचना';

  @override
  String get noNotices => 'एकही सूचना नाही.';

  @override
  String get newNotice => 'नवीन सूचना';

  @override
  String get noticeTitleLabel => 'शीर्षक';

  @override
  String get noticeBodyLabel => 'संदेश';

  @override
  String get audienceLabel => 'कोणाला पाठवायचे';

  @override
  String get audienceEveryone => 'सर्व';

  @override
  String get audienceBlocks => 'निवडलेल्या विंग';

  @override
  String get audienceRoles => 'निवडलेले लोक';

  @override
  String get pinNotice => 'वर पिन करा';

  @override
  String get publish => 'पाठवा';

  @override
  String get emergencyBroadcast => 'आपत्कालीन संदेश';

  @override
  String get emergencyHelp => 'सर्वांना लगेच जातो, पुश आणि SMS ने, रात्रीही.';

  @override
  String get emergencyConfirm => 'हा आपत्कालीन संदेश आत्ता सर्वांना पाठवायचा?';

  @override
  String get emergencyLabel => 'आपत्कालीन';

  @override
  String get pinnedLabel => 'पिन केलेले';

  @override
  String readCount(int read, int audience) {
    return '$audience पैकी $read जणांनी वाचले';
  }

  @override
  String get noticeSent => 'सूचना पाठवली.';

  @override
  String get roleCommittee => 'कमिटी';

  @override
  String get categoryLabel => 'कशाबद्दल आहे?';

  @override
  String get whereLabel => 'कुठे?';

  @override
  String get whereMyFlat => 'माझा फ्लॅट';

  @override
  String get whereCommon => 'सामायिक जागा';

  @override
  String get locationLabel => 'कोणती जागा? (लिफ्ट, लॉबी, पार्किंग…)';

  @override
  String get describeProblem => 'समस्या सांगा';

  @override
  String get addPhoto => 'फोटो जोडा';

  @override
  String photosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फोटो',
      one: '1 फोटो',
    );
    return '$_temp0';
  }

  @override
  String get submitComplaint => 'सादर करा';

  @override
  String complaintRaised(int number) {
    return 'तक्रार #$number नोंदवली.';
  }

  @override
  String get noComplaints => 'एकही तक्रार नाही.';

  @override
  String get tStatusOpen => 'खुली';

  @override
  String get tStatusAssigned => 'सोपवली';

  @override
  String get tStatusInProgress => 'काम सुरू आहे';

  @override
  String get tStatusResolved => 'सोडवली';

  @override
  String get tStatusClosed => 'बंद';

  @override
  String get tStatusReopened => 'पुन्हा उघडली';

  @override
  String dueBy(String time) {
    return '$time पर्यंत';
  }

  @override
  String get overdueLabel => 'वेळ उलटून गेली';

  @override
  String get commentHint => 'टिप्पणी लिहा';

  @override
  String get fixedButton => 'दुरुस्त झाले';

  @override
  String get notFixedButton => 'अजूनही दुरुस्त नाही';

  @override
  String get whatIsWrong => 'अजून काय चुकीचे आहे?';

  @override
  String get rateService => 'काम कसे झाले?';

  @override
  String get societyOffice => 'सोसायटी ऑफिस';

  @override
  String get assignTo => 'कोणाला सोपवायचे';

  @override
  String get startWork => 'काम सुरू करा';

  @override
  String get resolveLabel => 'सुटले म्हणून नोंदवा';

  @override
  String get resolutionNote => 'काय केले? (ऐच्छिक)';

  @override
  String get kpiOpenComplaints => 'प्रलंबित तक्रारी';

  @override
  String get kpiOverdueComplaints => 'मुदत ओलांडलेल्या तक्रारी';
}
