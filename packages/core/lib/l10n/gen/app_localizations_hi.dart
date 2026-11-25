// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'आँगन';

  @override
  String get loginTitle => 'अपने मोबाइल नंबर से लॉग इन करें';

  @override
  String get phoneLabel => 'मोबाइल नंबर';

  @override
  String get sendOtp => 'OTP भेजें';

  @override
  String get otpLabel => '6 अंकों का OTP';

  @override
  String get verify => 'सत्यापित करें';

  @override
  String get demoModeNotice =>
      'डेमो मोड: कोई सर्वर जुड़ा नहीं है। कोई भी 10 अंकों का नंबर और OTP 123456 काम करेगा।';

  @override
  String get chooseRole => 'इस रूप में जारी रखें';

  @override
  String get roleResident => 'निवासी';

  @override
  String get roleGuard => 'गार्ड';

  @override
  String get navHome => 'होम';

  @override
  String get navVisitors => 'मेहमान';

  @override
  String get navDues => 'बकाया';

  @override
  String get navHelpdesk => 'शिकायतें';

  @override
  String get duesTitle => 'मेंटेनेंस बकाया';

  @override
  String get payNow => 'अभी भुगतान करें';

  @override
  String get preapproveGuest => 'मेहमान को पहले से मंज़ूरी दें';

  @override
  String get raiseComplaint => 'शिकायत दर्ज करें';

  @override
  String get sos => 'SOS';

  @override
  String get guardNewVisitor => 'नया मेहमान';

  @override
  String get guardDelivery => 'डिलीवरी';

  @override
  String get guardDailyHelp => 'रोज़ाना स्टाफ़';

  @override
  String get guardEnterCode => 'मेहमान कोड डालें';

  @override
  String get approve => 'मंज़ूर करें';

  @override
  String get deny => 'मना करें';

  @override
  String get logout => 'लॉग आउट';

  @override
  String get adminDashboard => 'डैशबोर्ड';

  @override
  String get adminBilling => 'बिलिंग';

  @override
  String get adminMembers => 'सदस्य';

  @override
  String get adminHelpdesk => 'शिकायतें';

  @override
  String get adminNotices => 'सूचनाएँ';

  @override
  String get collectionRate => 'इस महीने की वसूली';

  @override
  String get openTickets => 'खुली शिकायतें';

  @override
  String get visitorsToday => 'आज के मेहमान';

  @override
  String get chooseSociety => 'सोसाइटी चुनें';

  @override
  String get noMemberships =>
      'आपका मोबाइल नंबर अभी किसी सोसाइटी से नहीं जुड़ा है। अपनी कमेटी से जोड़ने को कहें।';

  @override
  String get switchSociety => 'सोसाइटी बदलें';

  @override
  String get retry => 'फिर से कोशिश करें';

  @override
  String get loadFailed => 'लोड नहीं हो सका। कनेक्शन जाँचकर फिर कोशिश करें।';

  @override
  String get setupTitle => 'अपनी सोसाइटी सेट करें';

  @override
  String get setupIntro =>
      'आप एडमिन होंगे। कमेटी सदस्यों को बाद में जोड़ सकते हैं।';

  @override
  String get societyName => 'सोसाइटी का नाम';

  @override
  String get legalName => 'पंजीकृत नाम (वैकल्पिक)';

  @override
  String get registrationNumber => 'पंजीकरण संख्या (वैकल्पिक)';

  @override
  String get stateLabel => 'राज्य';

  @override
  String get stateMH => 'महाराष्ट्र';

  @override
  String get stateGJ => 'गुजरात';

  @override
  String get city => 'शहर';

  @override
  String get address => 'पता (वैकल्पिक)';

  @override
  String get createSociety => 'सोसाइटी बनाएँ';

  @override
  String get requiredField => 'ज़रूरी है';

  @override
  String get membersEmpty =>
      'अभी कोई फ़्लैट नहीं है। शुरू करने के लिए Excel से इम्पोर्ट करें।';

  @override
  String get downloadTemplate => 'टेम्पलेट डाउनलोड करें';

  @override
  String get importExcel => 'Excel से इम्पोर्ट करें';

  @override
  String get colFlat => 'फ़्लैट';

  @override
  String get colFloor => 'मंज़िल';

  @override
  String get colArea => 'क्षेत्रफल (वर्ग फ़ुट)';

  @override
  String get colType => 'प्रकार';

  @override
  String get colOwners => 'मालिक';

  @override
  String get colTenants => 'किरायेदार';

  @override
  String get colInvites => 'आमंत्रण';

  @override
  String flatCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़्लैट',
      one: '1 फ़्लैट',
    );
    return '$_temp0';
  }

  @override
  String get importPreviewTitle => 'इम्पोर्ट से पहले जाँचें';

  @override
  String importOwners(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count मालिकों को आमंत्रण',
      one: '1 मालिक को आमंत्रण',
    );
    return '$_temp0';
  }

  @override
  String importTenants(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count किरायेदारों को आमंत्रण',
      one: '1 किरायेदार को आमंत्रण',
    );
    return '$_temp0';
  }

  @override
  String importDues(String amount) {
    return 'शुरुआती बकाया $amount';
  }

  @override
  String importErrorsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count गलतियाँ ठीक करें',
      one: '1 गलती ठीक करें',
    );
    return '$_temp0';
  }

  @override
  String get importErrorsHelp =>
      'इन्हें अपनी शीट में ठीक करके फिर से इम्पोर्ट करें। अभी कुछ भी सेव नहीं हुआ है।';

  @override
  String importWarningsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count चेतावनियाँ',
      one: '1 चेतावनी',
    );
    return '$_temp0';
  }

  @override
  String importConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़्लैट इम्पोर्ट करें',
      one: '1 फ़्लैट इम्पोर्ट करें',
    );
    return '$_temp0';
  }

  @override
  String importDone(int created, int updated, int invites) {
    return 'इम्पोर्ट हुआ: $created नए फ़्लैट, $updated अपडेट, $invites आमंत्रण।';
  }

  @override
  String get cancel => 'रद्द करें';

  @override
  String issueRow(int row) {
    return 'पंक्ति $row';
  }

  @override
  String get issueNotExcel =>
      'यह Excel .xlsx फ़ाइल नहीं है। Excel में Save As चुनकर Excel Workbook में सेव करें।';

  @override
  String get issueNoHeader =>
      'Flat number कॉलम नहीं मिला। टेम्पलेट से शुरू करें।';

  @override
  String get issueEmpty => 'शीट में कोई फ़्लैट नहीं है।';

  @override
  String get issueTooMany =>
      'एक बार में ज़्यादा से ज़्यादा 5,000 फ़्लैट इम्पोर्ट करें।';

  @override
  String get issueMissingNumber => 'फ़्लैट नंबर नहीं है।';

  @override
  String issueDuplicate(String flat, int other) {
    return '$flat पंक्ति $other में भी है।';
  }

  @override
  String issueInvalidPhone(String value) {
    return '\"$value\" सही 10 अंकों का मोबाइल नंबर नहीं है।';
  }

  @override
  String issueInvalidNumber(String value) {
    return '\"$value\" सही संख्या नहीं है।';
  }

  @override
  String issueInvalidAmount(String value) {
    return '\"$value\" सही रकम नहीं है।';
  }

  @override
  String get issueSamePhone => 'मालिक और किरायेदार का मोबाइल नंबर एक ही है।';

  @override
  String get issueNameWithoutPhone =>
      'मोबाइल नंबर नहीं है, इसलिए इन्हें आमंत्रण नहीं जाएगा।';

  @override
  String get fieldFile => 'फ़ाइल';

  @override
  String get fieldBlock => 'ब्लॉक';

  @override
  String get fieldNumber => 'फ़्लैट नंबर';

  @override
  String get fieldFloor => 'मंज़िल';

  @override
  String get fieldArea => 'कार्पेट एरिया';

  @override
  String get fieldType => 'फ़्लैट का प्रकार';

  @override
  String get fieldOwnerName => 'मालिक का नाम';

  @override
  String get fieldOwnerPhone => 'मालिक का मोबाइल';

  @override
  String get fieldTenantName => 'किरायेदार का नाम';

  @override
  String get fieldTenantPhone => 'किरायेदार का मोबाइल';

  @override
  String get fieldBalance => 'शुरुआती बकाया';

  @override
  String importFailed(String reason) {
    return 'इम्पोर्ट नहीं हुआ: $reason';
  }
}
