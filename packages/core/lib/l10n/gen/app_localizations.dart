import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_gu.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_mr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('gu'),
    Locale('hi'),
    Locale('mr'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Aangan'**
  String get appName;

  /// No description provided for @loginTitle.
  ///
  /// In en, this message translates to:
  /// **'Log in with your mobile number'**
  String get loginTitle;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Mobile number'**
  String get phoneLabel;

  /// No description provided for @sendOtp.
  ///
  /// In en, this message translates to:
  /// **'Send OTP'**
  String get sendOtp;

  /// No description provided for @otpLabel.
  ///
  /// In en, this message translates to:
  /// **'6-digit OTP'**
  String get otpLabel;

  /// No description provided for @verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get verify;

  /// No description provided for @demoModeNotice.
  ///
  /// In en, this message translates to:
  /// **'Demo mode: no backend connected. Any 10-digit number and OTP 123456 will work.'**
  String get demoModeNotice;

  /// No description provided for @chooseRole.
  ///
  /// In en, this message translates to:
  /// **'Continue as'**
  String get chooseRole;

  /// No description provided for @roleResident.
  ///
  /// In en, this message translates to:
  /// **'Resident'**
  String get roleResident;

  /// No description provided for @roleGuard.
  ///
  /// In en, this message translates to:
  /// **'Guard'**
  String get roleGuard;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navVisitors.
  ///
  /// In en, this message translates to:
  /// **'Visitors'**
  String get navVisitors;

  /// No description provided for @navDues.
  ///
  /// In en, this message translates to:
  /// **'Dues'**
  String get navDues;

  /// No description provided for @navHelpdesk.
  ///
  /// In en, this message translates to:
  /// **'Helpdesk'**
  String get navHelpdesk;

  /// No description provided for @duesTitle.
  ///
  /// In en, this message translates to:
  /// **'Maintenance dues'**
  String get duesTitle;

  /// No description provided for @payNow.
  ///
  /// In en, this message translates to:
  /// **'Pay now'**
  String get payNow;

  /// No description provided for @preapproveGuest.
  ///
  /// In en, this message translates to:
  /// **'Pre-approve a guest'**
  String get preapproveGuest;

  /// No description provided for @raiseComplaint.
  ///
  /// In en, this message translates to:
  /// **'Raise a complaint'**
  String get raiseComplaint;

  /// No description provided for @sos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get sos;

  /// No description provided for @guardNewVisitor.
  ///
  /// In en, this message translates to:
  /// **'New visitor'**
  String get guardNewVisitor;

  /// No description provided for @guardDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get guardDelivery;

  /// No description provided for @guardDailyHelp.
  ///
  /// In en, this message translates to:
  /// **'Daily help'**
  String get guardDailyHelp;

  /// No description provided for @guardEnterCode.
  ///
  /// In en, this message translates to:
  /// **'Enter guest code'**
  String get guardEnterCode;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// No description provided for @deny.
  ///
  /// In en, this message translates to:
  /// **'Deny'**
  String get deny;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Log out'**
  String get logout;

  /// No description provided for @adminDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get adminDashboard;

  /// No description provided for @adminBilling.
  ///
  /// In en, this message translates to:
  /// **'Billing'**
  String get adminBilling;

  /// No description provided for @adminMembers.
  ///
  /// In en, this message translates to:
  /// **'Members'**
  String get adminMembers;

  /// No description provided for @adminHelpdesk.
  ///
  /// In en, this message translates to:
  /// **'Helpdesk'**
  String get adminHelpdesk;

  /// No description provided for @adminNotices.
  ///
  /// In en, this message translates to:
  /// **'Notices'**
  String get adminNotices;

  /// No description provided for @collectionRate.
  ///
  /// In en, this message translates to:
  /// **'Collection this month'**
  String get collectionRate;

  /// No description provided for @openTickets.
  ///
  /// In en, this message translates to:
  /// **'Open complaints'**
  String get openTickets;

  /// No description provided for @visitorsToday.
  ///
  /// In en, this message translates to:
  /// **'Visitors today'**
  String get visitorsToday;

  /// No description provided for @chooseSociety.
  ///
  /// In en, this message translates to:
  /// **'Choose a society'**
  String get chooseSociety;

  /// No description provided for @noMemberships.
  ///
  /// In en, this message translates to:
  /// **'Your mobile number isn\'t linked to a society yet. Ask your committee to add you.'**
  String get noMemberships;

  /// No description provided for @switchSociety.
  ///
  /// In en, this message translates to:
  /// **'Switch society'**
  String get switchSociety;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @loadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load. Check your connection and try again.'**
  String get loadFailed;

  /// No description provided for @setupTitle.
  ///
  /// In en, this message translates to:
  /// **'Set up your society'**
  String get setupTitle;

  /// No description provided for @setupIntro.
  ///
  /// In en, this message translates to:
  /// **'You\'ll be the admin. You can add committee members later.'**
  String get setupIntro;

  /// No description provided for @societyName.
  ///
  /// In en, this message translates to:
  /// **'Society name'**
  String get societyName;

  /// No description provided for @legalName.
  ///
  /// In en, this message translates to:
  /// **'Registered name (optional)'**
  String get legalName;

  /// No description provided for @registrationNumber.
  ///
  /// In en, this message translates to:
  /// **'Registration number (optional)'**
  String get registrationNumber;

  /// No description provided for @stateLabel.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get stateLabel;

  /// No description provided for @stateMH.
  ///
  /// In en, this message translates to:
  /// **'Maharashtra'**
  String get stateMH;

  /// No description provided for @stateGJ.
  ///
  /// In en, this message translates to:
  /// **'Gujarat'**
  String get stateGJ;

  /// No description provided for @city.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get city;

  /// No description provided for @address.
  ///
  /// In en, this message translates to:
  /// **'Address (optional)'**
  String get address;

  /// No description provided for @createSociety.
  ///
  /// In en, this message translates to:
  /// **'Create society'**
  String get createSociety;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @membersEmpty.
  ///
  /// In en, this message translates to:
  /// **'No flats yet. Import them from Excel to get started.'**
  String get membersEmpty;

  /// No description provided for @downloadTemplate.
  ///
  /// In en, this message translates to:
  /// **'Download template'**
  String get downloadTemplate;

  /// No description provided for @importExcel.
  ///
  /// In en, this message translates to:
  /// **'Import from Excel'**
  String get importExcel;

  /// No description provided for @colFlat.
  ///
  /// In en, this message translates to:
  /// **'Flat'**
  String get colFlat;

  /// No description provided for @colFloor.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get colFloor;

  /// No description provided for @colArea.
  ///
  /// In en, this message translates to:
  /// **'Area (sq ft)'**
  String get colArea;

  /// No description provided for @colType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get colType;

  /// No description provided for @colOwners.
  ///
  /// In en, this message translates to:
  /// **'Owners'**
  String get colOwners;

  /// No description provided for @colTenants.
  ///
  /// In en, this message translates to:
  /// **'Tenants'**
  String get colTenants;

  /// No description provided for @colInvites.
  ///
  /// In en, this message translates to:
  /// **'Invites'**
  String get colInvites;

  /// No description provided for @flatCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 flat} other{{count} flats}}'**
  String flatCount(int count);

  /// No description provided for @importPreviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Check before importing'**
  String get importPreviewTitle;

  /// No description provided for @importOwners.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 owner to invite} other{{count} owners to invite}}'**
  String importOwners(int count);

  /// No description provided for @importTenants.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 tenant to invite} other{{count} tenants to invite}}'**
  String importTenants(int count);

  /// No description provided for @importDues.
  ///
  /// In en, this message translates to:
  /// **'Opening dues {amount}'**
  String importDues(String amount);

  /// No description provided for @importErrorsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 problem to fix} other{{count} problems to fix}}'**
  String importErrorsTitle(int count);

  /// No description provided for @importErrorsHelp.
  ///
  /// In en, this message translates to:
  /// **'Fix these in your sheet and import it again. Nothing has been saved.'**
  String get importErrorsHelp;

  /// No description provided for @importWarningsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 warning} other{{count} warnings}}'**
  String importWarningsTitle(int count);

  /// No description provided for @importConfirm.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Import 1 flat} other{Import {count} flats}}'**
  String importConfirm(int count);

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Imported: {created} new flats, {updated} updated, {invites} invites.'**
  String importDone(int created, int updated, int invites);

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @issueRow.
  ///
  /// In en, this message translates to:
  /// **'Row {row}'**
  String issueRow(int row);

  /// No description provided for @issueNotExcel.
  ///
  /// In en, this message translates to:
  /// **'This isn\'t an Excel .xlsx file. In Excel, use Save As and choose Excel Workbook.'**
  String get issueNotExcel;

  /// No description provided for @issueNoHeader.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t find a Flat number column. Start from the template.'**
  String get issueNoHeader;

  /// No description provided for @issueEmpty.
  ///
  /// In en, this message translates to:
  /// **'The sheet has no flats in it.'**
  String get issueEmpty;

  /// No description provided for @issueTooMany.
  ///
  /// In en, this message translates to:
  /// **'Import at most 5,000 flats at a time.'**
  String get issueTooMany;

  /// No description provided for @issueMissingNumber.
  ///
  /// In en, this message translates to:
  /// **'Flat number is missing.'**
  String get issueMissingNumber;

  /// No description provided for @issueDuplicate.
  ///
  /// In en, this message translates to:
  /// **'{flat} is also on row {other}.'**
  String issueDuplicate(String flat, int other);

  /// No description provided for @issueInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'\"{value}\" isn\'t a valid 10-digit mobile number.'**
  String issueInvalidPhone(String value);

  /// No description provided for @issueInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'\"{value}\" isn\'t a valid number.'**
  String issueInvalidNumber(String value);

  /// No description provided for @issueInvalidAmount.
  ///
  /// In en, this message translates to:
  /// **'\"{value}\" isn\'t a valid amount.'**
  String issueInvalidAmount(String value);

  /// No description provided for @issueSamePhone.
  ///
  /// In en, this message translates to:
  /// **'Owner and tenant have the same mobile number.'**
  String get issueSamePhone;

  /// No description provided for @issueNameWithoutPhone.
  ///
  /// In en, this message translates to:
  /// **'No mobile number, so this person won\'t be invited.'**
  String get issueNameWithoutPhone;

  /// No description provided for @fieldFile.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get fieldFile;

  /// No description provided for @fieldBlock.
  ///
  /// In en, this message translates to:
  /// **'Block'**
  String get fieldBlock;

  /// No description provided for @fieldNumber.
  ///
  /// In en, this message translates to:
  /// **'Flat number'**
  String get fieldNumber;

  /// No description provided for @fieldFloor.
  ///
  /// In en, this message translates to:
  /// **'Floor'**
  String get fieldFloor;

  /// No description provided for @fieldArea.
  ///
  /// In en, this message translates to:
  /// **'Carpet area'**
  String get fieldArea;

  /// No description provided for @fieldType.
  ///
  /// In en, this message translates to:
  /// **'Flat type'**
  String get fieldType;

  /// No description provided for @fieldOwnerName.
  ///
  /// In en, this message translates to:
  /// **'Owner name'**
  String get fieldOwnerName;

  /// No description provided for @fieldOwnerPhone.
  ///
  /// In en, this message translates to:
  /// **'Owner mobile'**
  String get fieldOwnerPhone;

  /// No description provided for @fieldTenantName.
  ///
  /// In en, this message translates to:
  /// **'Tenant name'**
  String get fieldTenantName;

  /// No description provided for @fieldTenantPhone.
  ///
  /// In en, this message translates to:
  /// **'Tenant mobile'**
  String get fieldTenantPhone;

  /// No description provided for @fieldBalance.
  ///
  /// In en, this message translates to:
  /// **'Opening balance'**
  String get fieldBalance;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Import failed: {reason}'**
  String importFailed(String reason);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'gu', 'hi', 'mr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'gu':
      return AppLocalizationsGu();
    case 'hi':
      return AppLocalizationsHi();
    case 'mr':
      return AppLocalizationsMr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
