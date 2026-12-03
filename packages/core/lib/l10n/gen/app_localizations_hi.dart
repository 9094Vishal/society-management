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

  @override
  String get myFlat => 'मेरा फ़्लैट';

  @override
  String get sectionPeople => 'लोग';

  @override
  String get sectionVehicles => 'वाहन';

  @override
  String get sectionPets => 'पालतू जानवर';

  @override
  String get sectionPrivacy => 'डायरेक्टरी में गोपनीयता';

  @override
  String get addPerson => 'व्यक्ति जोड़ें';

  @override
  String get addVehicle => 'वाहन जोड़ें';

  @override
  String get addPet => 'पालतू जोड़ें';

  @override
  String get roleOwner => 'मालिक';

  @override
  String get roleTenant => 'किरायेदार';

  @override
  String get roleFamily => 'परिवार';

  @override
  String get you => 'आप';

  @override
  String get statusInvited => 'आमंत्रित। लॉग इन करते ही जुड़ जाएँगे।';

  @override
  String get statusAwaiting => 'कमेटी की मंज़ूरी का इंतज़ार';

  @override
  String get nameLabel => 'नाम';

  @override
  String get nameOptional => 'नाम (वैकल्पिक)';

  @override
  String get addingAs => 'किस रूप में जोड़ रहे हैं';

  @override
  String get save => 'सेव करें';

  @override
  String get remove => 'हटाएँ';

  @override
  String removePersonConfirm(String name) {
    return '$name को इस फ़्लैट से हटाएँ?';
  }

  @override
  String get personAdded =>
      'आमंत्रण भेजा गया। इस नंबर से लॉग इन करते ही वे जुड़ जाएँगे।';

  @override
  String get personAwaiting => 'मंज़ूरी के लिए कमेटी को भेजा गया।';

  @override
  String get vehicleNumber => 'रजिस्ट्रेशन नंबर';

  @override
  String get vehicleInvalid => 'MH 12 AB 1234 जैसा रजिस्ट्रेशन नंबर डालें';

  @override
  String get vehicleKindCar => 'कार';

  @override
  String get vehicleKindTwoWheeler => 'दोपहिया';

  @override
  String get vehicleKindOther => 'अन्य';

  @override
  String get makeModel => 'कंपनी और मॉडल (वैकल्पिक)';

  @override
  String get colour => 'रंग (वैकल्पिक)';

  @override
  String get parkingSlot => 'पार्किंग स्लॉट (वैकल्पिक)';

  @override
  String get petName => 'पालतू का नाम';

  @override
  String get species => 'प्रकार';

  @override
  String get speciesDog => 'कुत्ता';

  @override
  String get speciesCat => 'बिल्ली';

  @override
  String get speciesOther => 'अन्य';

  @override
  String get breed => 'नस्ल (वैकल्पिक)';

  @override
  String get noVehicles => 'कोई वाहन नहीं जोड़ा गया।';

  @override
  String get noPets => 'कोई पालतू नहीं जोड़ा गया।';

  @override
  String get directoryListMe => 'सोसाइटी डायरेक्टरी में मुझे दिखाएँ';

  @override
  String get directoryListMeHelp =>
      'पड़ोसी आपका नाम और फ़्लैट नंबर देख सकेंगे।';

  @override
  String get directoryShowPhone => 'मेरा मोबाइल नंबर भी दिखाएँ';

  @override
  String get societyDirectory => 'सोसाइटी डायरेक्टरी';

  @override
  String get directoryEmpty =>
      'अभी तक किसी ने डायरेक्टरी में दिखना नहीं चुना है।';

  @override
  String get invalidPhone => 'सही 10 अंकों का मोबाइल नंबर डालें';

  @override
  String actionFailed(String reason) {
    return 'यह नहीं हो सका: $reason';
  }

  @override
  String sendInvites(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आमंत्रण भेजें',
      one: '1 आमंत्रण भेजें',
    );
    return '$_temp0';
  }

  @override
  String invitesSent(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count आमंत्रण भेजे गए।',
      one: '1 आमंत्रण भेजा गया।',
    );
    return '$_temp0';
  }

  @override
  String invitesFailed(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count नहीं भेजे जा सके। बाद में फिर कोशिश करें।',
      one: '1 नहीं भेजा जा सका। बाद में फिर कोशिश करें।',
    );
    return '$_temp0';
  }

  @override
  String get colStatus => 'स्थिति';

  @override
  String statusJoined(int count) {
    return '$count जुड़े';
  }

  @override
  String get statusNotSent => 'नहीं भेजा';

  @override
  String get statusSent => 'आमंत्रित';

  @override
  String get requireApproval =>
      'निवासियों द्वारा जोड़े गए लोगों को कमेटी मंज़ूर करे';

  @override
  String get requireApprovalHelp =>
      'चालू होने पर, निवासियों द्वारा जोड़े गए किरायेदार और परिवार आपकी मंज़ूरी के बाद ही जुड़ पाएँगे।';

  @override
  String approvalsTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count लोग मंज़ूरी के इंतज़ार में',
      one: '1 व्यक्ति मंज़ूरी के इंतज़ार में',
    );
    return '$_temp0';
  }

  @override
  String approvalAddedBy(String name) {
    return '$name ने जोड़ा';
  }

  @override
  String get decline => 'अस्वीकार करें';

  @override
  String get atTheGate => 'गेट पर';

  @override
  String get noVisitorsToday => 'आज अभी तक कोई मेहमान नहीं।';

  @override
  String get visitorName => 'मेहमान का नाम';

  @override
  String get visitorPhoneOptional => 'मेहमान का मोबाइल (वैकल्पिक)';

  @override
  String get purposeLabel => 'आने का कारण';

  @override
  String get kindGuest => 'मेहमान';

  @override
  String get kindDelivery => 'डिलीवरी';

  @override
  String get kindCab => 'कैब';

  @override
  String get kindService => 'सर्विस';

  @override
  String get kindDailyHelp => 'रोज़ाना स्टाफ़';

  @override
  String get whichFlat => 'कौन सा फ़्लैट?';

  @override
  String get searchFlat => 'फ़्लैट खोजें';

  @override
  String get takePhoto => 'फ़ोटो लें';

  @override
  String get retakePhoto => 'फिर से लें';

  @override
  String get vehicleOptional => 'वाहन नंबर (वैकल्पिक)';

  @override
  String get sendForApproval => 'मंज़ूरी के लिए भेजें';

  @override
  String requestSent(String flat) {
    return '$flat को भेजा गया। जवाब का इंतज़ार है।';
  }

  @override
  String get statusWaiting => 'फ़्लैट के जवाब का इंतज़ार';

  @override
  String get statusApproved => 'मंज़ूर';

  @override
  String get statusDenied => 'मना';

  @override
  String get statusLeftAtGate => 'गेट पर छोड़ें';

  @override
  String get statusInside => 'अंदर';

  @override
  String get statusExited => 'चले गए';

  @override
  String get statusExpired => 'रद्द';

  @override
  String get actionApprovedByCall => 'फ़ोन पर मंज़ूर';

  @override
  String get actionDeniedByCall => 'फ़ोन पर मना';

  @override
  String get actionCancel => 'मेहमान चले गए';

  @override
  String get actionLetIn => 'अंदर जाने दें';

  @override
  String get actionExit => 'बाहर गए';

  @override
  String get comingSoon => 'अगले अपडेट में आएगा';

  @override
  String get chooseFlatFirst => 'फ़्लैट चुनें';

  @override
  String visitorAtGate(String name) {
    return '$name गेट पर हैं';
  }

  @override
  String get leaveAtGate => 'गेट पर छोड़ें';

  @override
  String get decidedOnCall => 'गार्ड से फ़ोन पर तय हुआ';

  @override
  String get noVisits => 'अभी तक कोई मेहमान नहीं।';

  @override
  String get moreActions => 'और';

  @override
  String get actionParcelCollected => 'सौंप दिया';

  @override
  String get enterCodeTitle => 'कोड डालें';

  @override
  String get codeHint => 'मेहमान या स्टाफ़ का 6 अंकों का कोड';

  @override
  String get codeInvalid => 'यह कोड अभी मान्य नहीं है।';

  @override
  String get codeUsedUp => 'यह कोड पहले ही इस्तेमाल हो चुका है।';

  @override
  String passFor(String flat) {
    return '$flat के मेहमान';
  }

  @override
  String validUntil(String time) {
    return '$time तक मान्य';
  }

  @override
  String guestLetIn(String name, String flat) {
    return '$name को $flat के लिए अंदर जाने दिया।';
  }

  @override
  String get checkIn => 'अंदर दर्ज करें';

  @override
  String get checkOut => 'बाहर दर्ज करें';

  @override
  String staffCheckedIn(String name) {
    return '$name अंदर आए।';
  }

  @override
  String staffCheckedOut(String name) {
    return '$name बाहर गए।';
  }

  @override
  String worksFor(String flats) {
    return '$flats में काम करते हैं';
  }

  @override
  String policeVerification(String status) {
    return 'पुलिस सत्यापन: $status';
  }

  @override
  String get verificationNotSubmitted => 'जमा नहीं';

  @override
  String get verificationSubmitted => 'जमा किया';

  @override
  String get verificationVerified => 'सत्यापित';

  @override
  String get verificationRejected => 'अस्वीकृत';

  @override
  String offlineBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एंट्री नेटवर्क आने पर सिंक होंगी।',
      one: '1 एंट्री नेटवर्क आने पर सिंक होगी।',
      zero: 'कुछ भी सिंक के लिए बाकी नहीं।',
    );
    return 'नेटवर्क नहीं है। कोड फिर भी काम करेंगे; $_temp0';
  }

  @override
  String syncingBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एंट्री सिंक होने बाकी।',
      one: '1 एंट्री सिंक होने बाकी।',
    );
    return '$_temp0';
  }

  @override
  String refusedBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count एंट्री अस्वीकार हुईं:',
      one: '1 एंट्री अस्वीकार हुई:',
    );
    return '$_temp0';
  }

  @override
  String get dismiss => 'बंद करें';

  @override
  String get clear => 'मिटाएँ';

  @override
  String get guestName => 'मेहमान का नाम';

  @override
  String get guestPhoneOptional => 'मेहमान का मोबाइल (वैकल्पिक)';

  @override
  String get passOnce => 'आज एक बार';

  @override
  String get passDays => 'कई दिन';

  @override
  String passDaysCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count दिन',
      one: '1 दिन',
    );
    return '$_temp0';
  }

  @override
  String get createPass => 'कोड बनाएँ';

  @override
  String passCreatedTitle(String name) {
    return '$name के लिए कोड';
  }

  @override
  String get passShareHelp =>
      'यह कोड अपने मेहमान को भेजें। गेट पर गार्ड यह कोड पूछेंगे।';

  @override
  String get copyMessage => 'संदेश कॉपी करें';

  @override
  String get copied => 'कॉपी हो गया';

  @override
  String passShareMessage(String society, String code, String time) {
    return '$society: आपका एंट्री कोड $code है। $time तक मान्य। गार्ड को दिखाएँ।';
  }

  @override
  String get activePasses => 'पहले से मंज़ूर मेहमान';

  @override
  String get passOneVisit => 'एक बार';

  @override
  String get passAnyVisits => 'कितनी भी बार';

  @override
  String get cancelPass => 'कोड रद्द करें';

  @override
  String get deliveriesTitle => 'डिलीवरी';

  @override
  String get ruleAsk => 'हर बार मुझसे पूछें';

  @override
  String get ruleLeaveAtGate => 'गेट पर छोड़ दें';

  @override
  String get ruleAllowIn => 'अंदर आने दें';

  @override
  String get dailyHelpTitle => 'रोज़ाना स्टाफ़';

  @override
  String get addDailyHelp => 'स्टाफ़ जोड़ें';

  @override
  String get noDailyHelp => 'कोई स्टाफ़ नहीं जोड़ा गया।';

  @override
  String get serviceMaid => 'बाई';

  @override
  String get serviceCook => 'रसोइया';

  @override
  String get serviceDriver => 'ड्राइवर';

  @override
  String get serviceNanny => 'आया';

  @override
  String get serviceCarCleaner => 'गाड़ी साफ़ करने वाले';

  @override
  String get serviceOther => 'अन्य';

  @override
  String staffCode(String code) {
    return 'एंट्री कोड $code';
  }

  @override
  String staffAddedHelp(String name, String code) {
    return '$name का एंट्री कोड $code है। वे रोज़ गार्ड को यह कोड बताएँगे।';
  }

  @override
  String get attendanceTitle => 'हाज़िरी';

  @override
  String get noAttendance => 'अभी तक कोई एंट्री नहीं।';

  @override
  String inAt(String time) {
    return 'अंदर $time';
  }

  @override
  String outAt(String time) {
    return 'बाहर $time';
  }

  @override
  String parcelCollectedAt(String time) {
    return '$time को लिया';
  }

  @override
  String get adminDailyHelp => 'रोज़ाना स्टाफ़';

  @override
  String get colName => 'नाम';

  @override
  String get colService => 'काम';

  @override
  String get colPhone => 'मोबाइल';

  @override
  String get colVerification => 'पुलिस सत्यापन';

  @override
  String get noStaff => 'अभी कोई स्टाफ़ दर्ज नहीं है।';

  @override
  String get guardVehicle => 'वाहन';

  @override
  String get raiseAlarm => 'अलार्म बजाएँ';

  @override
  String get alertKindSos => 'SOS';

  @override
  String get alertKindMedical => 'मेडिकल';

  @override
  String get alertKindFire => 'आग';

  @override
  String get alertKindSecurity => 'सुरक्षा';

  @override
  String get alarmNote => 'क्या हो रहा है? (वैकल्पिक)';

  @override
  String get sendAlarm => 'अलार्म भेजें';

  @override
  String alertFrom(String kind, String flat) {
    return '$flat से $kind';
  }

  @override
  String alertSocietyWide(String kind) {
    return 'पूरी सोसाइटी के लिए $kind अलार्म';
  }

  @override
  String get acknowledge => 'मैं आ रहा हूँ';

  @override
  String get resolve => 'हल हो गया';

  @override
  String get alertAcknowledged => 'गार्ड आ रहे हैं।';

  @override
  String get alertSent => 'गार्ड और कमेटी को सूचना दे दी गई है।';

  @override
  String get cancelAlert => 'रद्द करें (गलती से)';

  @override
  String get chooseGate => 'गेट चुनें';

  @override
  String gateRefusedClosed(String gate) {
    return '$gate बंद है।';
  }

  @override
  String gateRefusedKind(String gate, String kind) {
    return '$gate पर $kind नहीं आते। उन्हें दूसरे गेट पर भेजें।';
  }

  @override
  String gateRefusedVehicles(String gate) {
    return '$gate पर वाहन नहीं आते।';
  }

  @override
  String vehicleResident(String flat) {
    return 'निवासी वाहन · $flat';
  }

  @override
  String get vehicleUnknown => 'यह दर्ज निवासी वाहन नहीं है';

  @override
  String get vehicleIn => 'अंदर';

  @override
  String get vehicleOut => 'बाहर';

  @override
  String vehicleLoggedIn(String number) {
    return '$number अंदर दर्ज हुआ।';
  }

  @override
  String vehicleLoggedOut(String number) {
    return '$number बाहर दर्ज हुआ।';
  }

  @override
  String get logAsVisitor => 'मेहमान के रूप में दर्ज करें';

  @override
  String get sosTitle => 'अलर्ट भेजें';

  @override
  String get sosHelp =>
      'गार्ड और कमेटी को तुरंत सूचना मिलेगी। आपके आपातकालीन संपर्कों को SMS जाएगा।';

  @override
  String get emergencyContacts => 'आपातकालीन संपर्क';

  @override
  String get addContact => 'संपर्क जोड़ें';

  @override
  String get noContacts =>
      'कोई आपातकालीन संपर्क नहीं। SOS भेजने पर उन्हें SMS जाता है।';

  @override
  String get adminGates => 'गेट';

  @override
  String get addGate => 'गेट जोड़ें';

  @override
  String get gateName => 'गेट का नाम';

  @override
  String get gateTakes => 'किसे आने देता है';

  @override
  String get gateVehicles => 'वाहन आ सकते हैं';

  @override
  String get gateOpen => 'खुला';

  @override
  String get retentionTitle => 'गोपनीयता और रिकॉर्ड रखने की अवधि';

  @override
  String get retentionVisits => 'मेहमानों के रिकॉर्ड कितने दिन रखें';

  @override
  String get retentionPhotos => 'मेहमानों की फ़ोटो कितने दिन रखें';

  @override
  String daysCount(int count) {
    return '$count दिन';
  }

  @override
  String get retentionHelp =>
      'पुराने रिकॉर्ड और फ़ोटो हर रात अपने आप मिट जाते हैं।';

  @override
  String get gateKindMain => 'मुख्य';

  @override
  String get gateKindPedestrian => 'पैदल';

  @override
  String get gateKindService => 'सर्विस';

  @override
  String get gateKindVehicle => 'वाहन';

  @override
  String get billingHeads => 'बिलिंग मद';

  @override
  String get addHead => 'मद जोड़ें';

  @override
  String get headMethod => 'कैसे लगेगा';

  @override
  String get methodFixed => 'हर फ़्लैट पर तय रकम';

  @override
  String get methodPerSqft => 'कार्पेट एरिया के प्रति वर्ग फ़ुट';

  @override
  String get methodNonOccupancy =>
      'नॉन-ऑक्यूपेंसी (सर्विस चार्ज का %, किरायेदार वाले फ़्लैट)';

  @override
  String get rateRupees => 'प्रति माह रकम (₹)';

  @override
  String get ratePerSqft => 'प्रति वर्ग फ़ुट प्रति माह दर (₹)';

  @override
  String get ratePercent => 'सर्विस चार्ज का प्रतिशत';

  @override
  String get creditTo => 'किस खाते में';

  @override
  String get noHeads => 'अभी कोई मद नहीं। मेंटेनेंस, सिंकिंग फ़ंड आदि जोड़ें।';

  @override
  String headRateFixed(String amount) {
    return '$amount प्रति माह';
  }

  @override
  String headRatePerSqft(String amount) {
    return '$amount प्रति वर्ग फ़ुट प्रति माह';
  }

  @override
  String headRatePercent(String percent) {
    return 'सर्विस चार्ज का $percent%';
  }

  @override
  String get billsTitle => 'बिल';

  @override
  String get newBill => 'नया बिल';

  @override
  String get firstMonth => 'पहला महीना';

  @override
  String get periodLabel => 'अवधि';

  @override
  String monthsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count महीने',
      one: '1 महीना',
    );
    return '$_temp0';
  }

  @override
  String get dueDate => 'देय तिथि';

  @override
  String get previewBill => 'पहले देखें';

  @override
  String get previewTitle => 'बिल का पूर्वावलोकन';

  @override
  String missingArea(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count फ़्लैटों का कार्पेट एरिया नहीं है, इसलिए उन पर प्रति वर्ग फ़ुट शुल्क नहीं लगा।',
      one:
          '1 फ़्लैट का कार्पेट एरिया नहीं है, इसलिए उस पर प्रति वर्ग फ़ुट शुल्क नहीं लगा।',
    );
    return '$_temp0';
  }

  @override
  String get colTotal => 'कुल';

  @override
  String get createDraft => 'ड्राफ़्ट सेव करें';

  @override
  String get issueBills => 'जारी करें';

  @override
  String issueConfirm(int count, String amount) {
    return 'कुल $amount के $count बिल जारी करें? जारी बिल खातों में दर्ज हो जाते हैं और रद्द नहीं हो सकते।';
  }

  @override
  String get runDraft => 'ड्राफ़्ट';

  @override
  String get runIssued => 'जारी';

  @override
  String runSummary(int count, String amount) {
    return '$count बिल · $amount';
  }

  @override
  String get noBills => 'अभी कोई बिल नहीं।';

  @override
  String get adminDues => 'बकाया';

  @override
  String get oneOffCharge => 'एक बार का शुल्क';

  @override
  String get chargeDescription => 'किस लिए?';

  @override
  String get amountRupees => 'रकम (₹)';

  @override
  String get colBalance => 'बाकी';

  @override
  String advanceAmount(String amount) {
    return '$amount अग्रिम';
  }

  @override
  String get youOwe => 'आपका बकाया';

  @override
  String get nothingDue => 'कुछ बकाया नहीं';

  @override
  String paidAhead(String amount) {
    return 'अग्रिम भुगतान: $amount';
  }

  @override
  String invoiceDue(String date) {
    return 'देय $date';
  }

  @override
  String get payComingSoon =>
      'ऑनलाइन भुगतान जल्द आ रहा है। अभी सोसाइटी ऑफ़िस में भुगतान करें।';

  @override
  String get payTitle => 'बकाया चुकाएँ';

  @override
  String get payAmount => 'चुकाने की रकम (₹)';

  @override
  String get payAmountHelp =>
      'आप कुछ हिस्सा, या अग्रिम के रूप में ज़्यादा भी चुका सकते हैं।';

  @override
  String get methodUpi => 'UPI';

  @override
  String get methodCard => 'कार्ड';

  @override
  String get methodNetbanking => 'नेट बैंकिंग';

  @override
  String get methodCash => 'नकद';

  @override
  String get methodCheque => 'चेक';

  @override
  String get methodBankTransfer => 'बैंक ट्रांसफ़र';

  @override
  String feeLine(String amount) {
    return 'शुल्क $amount';
  }

  @override
  String get noFee => 'कोई शुल्क नहीं';

  @override
  String payTotal(String amount) {
    return '$amount चुकाएँ';
  }

  @override
  String get paymentWaiting =>
      'खुले हुए पेज पर भुगतान पूरा करें। यह स्क्रीन अपने आप अपडेट होगी।';

  @override
  String get paymentDone => 'भुगतान मिल गया';

  @override
  String receiptNumber(String number) {
    return 'रसीद $number';
  }

  @override
  String paymentFailed(String reason) {
    return 'भुगतान नहीं हो सका: $reason';
  }

  @override
  String get demoConfirmPayment => 'डेमो: भुगतान हुआ मानें';

  @override
  String get onlineNotReady =>
      'इस सोसाइटी में अभी ऑनलाइन भुगतान शुरू नहीं हुआ है। सोसाइटी ऑफ़िस में भुगतान करें।';

  @override
  String get done => 'हो गया';

  @override
  String get paymentsTitle => 'भुगतान';

  @override
  String get noPayments => 'अभी कोई भुगतान नहीं।';

  @override
  String get recordPayment => 'भुगतान दर्ज करें';

  @override
  String get referenceLabel => 'चेक नंबर या संदर्भ';

  @override
  String get receivedOn => 'प्राप्ति की तारीख';

  @override
  String paymentRecorded(String number) {
    return 'रसीद $number दर्ज हुई।';
  }

  @override
  String get feeSettingsTitle => 'ऑनलाइन भुगतान शुल्क';

  @override
  String get feeSettingsHelp =>
      'निवासी ऊपर से जो शुल्क देंगे। UPI हमेशा मुफ़्त है।';

  @override
  String get cardFee => 'कार्ड शुल्क';

  @override
  String get netbankingFee => 'नेट बैंकिंग शुल्क';

  @override
  String get feeNone => 'नहीं (सोसाइटी देगी)';

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String get onlineStatusReady => 'ऑनलाइन भुगतान शुरू है।';

  @override
  String get onlineStatusNotReady =>
      'ऑनलाइन भुगतान अभी शुरू नहीं है। हर सोसाइटी का अपना मर्चेंट खाता शुरुआत में जोड़ा जाता है।';

  @override
  String get payStatusPending => 'बाकी';

  @override
  String get payStatusCaptured => 'प्राप्त';

  @override
  String get payStatusFailed => 'असफल';

  @override
  String get interestTitle => 'ब्याज और विलंब शुल्क';

  @override
  String get interestRate => 'सालाना ब्याज (साधारण)';

  @override
  String get graceDays => 'छूट अवधि';

  @override
  String get lateFee => 'हर बकाया बिल पर विलंब शुल्क (₹)';

  @override
  String get interestHelp =>
      'अगले बिल में जुड़ता है, सिर्फ़ बकाया शुल्क पर (ब्याज पर कभी नहीं)। महाराष्ट्र में अधिकतम 12% सालाना।';

  @override
  String get defaultersTitle => 'बकाया';

  @override
  String get noDefaulters => 'कोई बकाया बिल नहीं।';

  @override
  String get colOverdue => 'बकाया';

  @override
  String get colOldestDue => 'कब से देय';

  @override
  String get colDays => 'दिन';

  @override
  String get colReminded => 'पिछला रिमाइंडर';

  @override
  String get remind => 'याद दिलाएँ';

  @override
  String get reminderQueued =>
      'रिमाइंडर कतार में है। यह सुबह 9 से रात 8 बजे के बीच भेजा जाता है।';

  @override
  String get kpiCollection => 'पिछले बिल की वसूली';

  @override
  String get kpiOutstanding => 'बकाया रकम';

  @override
  String get kpiDefaulters => 'बकाया वाले फ़्लैट';

  @override
  String overdueSince(String date) {
    return '$date से बकाया';
  }

  @override
  String get noticesTitle => 'सूचनाएँ';

  @override
  String get noNotices => 'कोई सूचना नहीं।';

  @override
  String get newNotice => 'नई सूचना';

  @override
  String get noticeTitleLabel => 'शीर्षक';

  @override
  String get noticeBodyLabel => 'संदेश';

  @override
  String get audienceLabel => 'किसे भेजें';

  @override
  String get audienceEveryone => 'सभी';

  @override
  String get audienceBlocks => 'चुने हुए ब्लॉक';

  @override
  String get audienceRoles => 'चुने हुए लोग';

  @override
  String get pinNotice => 'ऊपर पिन करें';

  @override
  String get publish => 'भेजें';

  @override
  String get emergencyBroadcast => 'आपातकालीन संदेश';

  @override
  String get emergencyHelp =>
      'सभी को तुरंत जाता है, पुश और SMS से, रात में भी।';

  @override
  String get emergencyConfirm => 'यह आपातकालीन संदेश अभी सभी को भेजें?';

  @override
  String get emergencyLabel => 'आपातकाल';

  @override
  String get pinnedLabel => 'पिन किया हुआ';

  @override
  String readCount(int read, int audience) {
    return '$audience में से $read ने पढ़ा';
  }

  @override
  String get noticeSent => 'सूचना भेज दी गई।';

  @override
  String get roleCommittee => 'कमेटी';

  @override
  String get categoryLabel => 'किस बारे में है?';

  @override
  String get whereLabel => 'कहाँ?';

  @override
  String get whereMyFlat => 'मेरा फ़्लैट';

  @override
  String get whereCommon => 'सामान्य क्षेत्र';

  @override
  String get locationLabel => 'कौन सी जगह? (लिफ़्ट, लॉबी, पार्किंग…)';

  @override
  String get describeProblem => 'समस्या बताएँ';

  @override
  String get addPhoto => 'फ़ोटो जोड़ें';

  @override
  String photosCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count फ़ोटो',
      one: '1 फ़ोटो',
    );
    return '$_temp0';
  }

  @override
  String get submitComplaint => 'जमा करें';

  @override
  String complaintRaised(int number) {
    return 'शिकायत #$number दर्ज हुई।';
  }

  @override
  String get noComplaints => 'कोई शिकायत नहीं।';

  @override
  String get tStatusOpen => 'खुली';

  @override
  String get tStatusAssigned => 'सौंपी गई';

  @override
  String get tStatusInProgress => 'काम चल रहा है';

  @override
  String get tStatusResolved => 'हल हुई';

  @override
  String get tStatusClosed => 'बंद';

  @override
  String get tStatusReopened => 'फिर से खुली';

  @override
  String dueBy(String time) {
    return '$time तक';
  }

  @override
  String get overdueLabel => 'समय निकल गया';

  @override
  String get commentHint => 'टिप्पणी लिखें';

  @override
  String get fixedButton => 'ठीक हो गया';

  @override
  String get notFixedButton => 'अभी भी ठीक नहीं';

  @override
  String get whatIsWrong => 'अभी क्या गड़बड़ है?';

  @override
  String get rateService => 'काम कैसा रहा?';

  @override
  String get societyOffice => 'सोसाइटी ऑफ़िस';

  @override
  String get assignTo => 'किसे सौंपें';

  @override
  String get startWork => 'काम शुरू करें';

  @override
  String get resolveLabel => 'हल हुआ मानें';

  @override
  String get resolutionNote => 'क्या किया गया? (वैकल्पिक)';

  @override
  String get kpiOpenComplaints => 'खुली शिकायतें';

  @override
  String get kpiOverdueComplaints => 'समय से पीछे शिकायतें';
}
