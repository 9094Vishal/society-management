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
}
