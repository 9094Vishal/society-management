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

  /// No description provided for @myFlat.
  ///
  /// In en, this message translates to:
  /// **'My flat'**
  String get myFlat;

  /// No description provided for @sectionPeople.
  ///
  /// In en, this message translates to:
  /// **'People'**
  String get sectionPeople;

  /// No description provided for @sectionVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles'**
  String get sectionVehicles;

  /// No description provided for @sectionPets.
  ///
  /// In en, this message translates to:
  /// **'Pets'**
  String get sectionPets;

  /// No description provided for @sectionPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Directory privacy'**
  String get sectionPrivacy;

  /// No description provided for @addPerson.
  ///
  /// In en, this message translates to:
  /// **'Add person'**
  String get addPerson;

  /// No description provided for @addVehicle.
  ///
  /// In en, this message translates to:
  /// **'Add vehicle'**
  String get addVehicle;

  /// No description provided for @addPet.
  ///
  /// In en, this message translates to:
  /// **'Add pet'**
  String get addPet;

  /// No description provided for @roleOwner.
  ///
  /// In en, this message translates to:
  /// **'Owner'**
  String get roleOwner;

  /// No description provided for @roleTenant.
  ///
  /// In en, this message translates to:
  /// **'Tenant'**
  String get roleTenant;

  /// No description provided for @roleFamily.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get roleFamily;

  /// No description provided for @you.
  ///
  /// In en, this message translates to:
  /// **'You'**
  String get you;

  /// No description provided for @statusInvited.
  ///
  /// In en, this message translates to:
  /// **'Invited. Joins when they log in.'**
  String get statusInvited;

  /// No description provided for @statusAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for committee approval'**
  String get statusAwaiting;

  /// No description provided for @nameLabel.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get nameLabel;

  /// No description provided for @nameOptional.
  ///
  /// In en, this message translates to:
  /// **'Name (optional)'**
  String get nameOptional;

  /// No description provided for @addingAs.
  ///
  /// In en, this message translates to:
  /// **'Adding as'**
  String get addingAs;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get remove;

  /// No description provided for @removePersonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Remove {name} from this flat?'**
  String removePersonConfirm(String name);

  /// No description provided for @personAdded.
  ///
  /// In en, this message translates to:
  /// **'Invited. They join when they log in with this number.'**
  String get personAdded;

  /// No description provided for @personAwaiting.
  ///
  /// In en, this message translates to:
  /// **'Sent to the committee for approval.'**
  String get personAwaiting;

  /// No description provided for @vehicleNumber.
  ///
  /// In en, this message translates to:
  /// **'Registration number'**
  String get vehicleNumber;

  /// No description provided for @vehicleInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a registration number like MH 12 AB 1234'**
  String get vehicleInvalid;

  /// No description provided for @vehicleKindCar.
  ///
  /// In en, this message translates to:
  /// **'Car'**
  String get vehicleKindCar;

  /// No description provided for @vehicleKindTwoWheeler.
  ///
  /// In en, this message translates to:
  /// **'Two-wheeler'**
  String get vehicleKindTwoWheeler;

  /// No description provided for @vehicleKindOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get vehicleKindOther;

  /// No description provided for @makeModel.
  ///
  /// In en, this message translates to:
  /// **'Make and model (optional)'**
  String get makeModel;

  /// No description provided for @colour.
  ///
  /// In en, this message translates to:
  /// **'Colour (optional)'**
  String get colour;

  /// No description provided for @parkingSlot.
  ///
  /// In en, this message translates to:
  /// **'Parking slot (optional)'**
  String get parkingSlot;

  /// No description provided for @petName.
  ///
  /// In en, this message translates to:
  /// **'Pet\'s name'**
  String get petName;

  /// No description provided for @species.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get species;

  /// No description provided for @speciesDog.
  ///
  /// In en, this message translates to:
  /// **'Dog'**
  String get speciesDog;

  /// No description provided for @speciesCat.
  ///
  /// In en, this message translates to:
  /// **'Cat'**
  String get speciesCat;

  /// No description provided for @speciesOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get speciesOther;

  /// No description provided for @breed.
  ///
  /// In en, this message translates to:
  /// **'Breed (optional)'**
  String get breed;

  /// No description provided for @noVehicles.
  ///
  /// In en, this message translates to:
  /// **'No vehicles added.'**
  String get noVehicles;

  /// No description provided for @noPets.
  ///
  /// In en, this message translates to:
  /// **'No pets added.'**
  String get noPets;

  /// No description provided for @directoryListMe.
  ///
  /// In en, this message translates to:
  /// **'Show me in the society directory'**
  String get directoryListMe;

  /// No description provided for @directoryListMeHelp.
  ///
  /// In en, this message translates to:
  /// **'Neighbours see your name and flat number.'**
  String get directoryListMeHelp;

  /// No description provided for @directoryShowPhone.
  ///
  /// In en, this message translates to:
  /// **'Also show my mobile number'**
  String get directoryShowPhone;

  /// No description provided for @societyDirectory.
  ///
  /// In en, this message translates to:
  /// **'Society directory'**
  String get societyDirectory;

  /// No description provided for @directoryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No one has chosen to be listed yet.'**
  String get directoryEmpty;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid 10-digit mobile number'**
  String get invalidPhone;

  /// No description provided for @actionFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t do that: {reason}'**
  String actionFailed(String reason);

  /// No description provided for @sendInvites.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Send 1 invite} other{Send {count} invites}}'**
  String sendInvites(int count);

  /// No description provided for @invitesSent.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 invite sent.} other{{count} invites sent.}}'**
  String invitesSent(int count);

  /// No description provided for @invitesFailed.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 could not be sent. Try again later.} other{{count} could not be sent. Try again later.}}'**
  String invitesFailed(int count);

  /// No description provided for @colStatus.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get colStatus;

  /// No description provided for @statusJoined.
  ///
  /// In en, this message translates to:
  /// **'{count} joined'**
  String statusJoined(int count);

  /// No description provided for @statusNotSent.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get statusNotSent;

  /// No description provided for @statusSent.
  ///
  /// In en, this message translates to:
  /// **'Invited'**
  String get statusSent;

  /// No description provided for @requireApproval.
  ///
  /// In en, this message translates to:
  /// **'Committee approves people residents add'**
  String get requireApproval;

  /// No description provided for @requireApprovalHelp.
  ///
  /// In en, this message translates to:
  /// **'When on, tenants and family added by residents can join only after you approve them.'**
  String get requireApprovalHelp;

  /// No description provided for @approvalsTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 person waiting for approval} other{{count} people waiting for approval}}'**
  String approvalsTitle(int count);

  /// No description provided for @approvalAddedBy.
  ///
  /// In en, this message translates to:
  /// **'Added by {name}'**
  String approvalAddedBy(String name);

  /// No description provided for @decline.
  ///
  /// In en, this message translates to:
  /// **'Decline'**
  String get decline;

  /// No description provided for @atTheGate.
  ///
  /// In en, this message translates to:
  /// **'At the gate'**
  String get atTheGate;

  /// No description provided for @noVisitorsToday.
  ///
  /// In en, this message translates to:
  /// **'No visitors yet today.'**
  String get noVisitorsToday;

  /// No description provided for @visitorName.
  ///
  /// In en, this message translates to:
  /// **'Visitor\'s name'**
  String get visitorName;

  /// No description provided for @visitorPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Visitor\'s mobile (optional)'**
  String get visitorPhoneOptional;

  /// No description provided for @purposeLabel.
  ///
  /// In en, this message translates to:
  /// **'Purpose'**
  String get purposeLabel;

  /// No description provided for @kindGuest.
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get kindGuest;

  /// No description provided for @kindDelivery.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get kindDelivery;

  /// No description provided for @kindCab.
  ///
  /// In en, this message translates to:
  /// **'Cab'**
  String get kindCab;

  /// No description provided for @kindService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get kindService;

  /// No description provided for @kindDailyHelp.
  ///
  /// In en, this message translates to:
  /// **'Daily help'**
  String get kindDailyHelp;

  /// No description provided for @whichFlat.
  ///
  /// In en, this message translates to:
  /// **'Which flat?'**
  String get whichFlat;

  /// No description provided for @searchFlat.
  ///
  /// In en, this message translates to:
  /// **'Search flat'**
  String get searchFlat;

  /// No description provided for @takePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get takePhoto;

  /// No description provided for @retakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Retake'**
  String get retakePhoto;

  /// No description provided for @vehicleOptional.
  ///
  /// In en, this message translates to:
  /// **'Vehicle number (optional)'**
  String get vehicleOptional;

  /// No description provided for @sendForApproval.
  ///
  /// In en, this message translates to:
  /// **'Send for approval'**
  String get sendForApproval;

  /// No description provided for @requestSent.
  ///
  /// In en, this message translates to:
  /// **'Sent to {flat}. Waiting for an answer.'**
  String requestSent(String flat);

  /// No description provided for @statusWaiting.
  ///
  /// In en, this message translates to:
  /// **'Waiting for flat'**
  String get statusWaiting;

  /// No description provided for @statusApproved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get statusApproved;

  /// No description provided for @statusDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied'**
  String get statusDenied;

  /// No description provided for @statusLeftAtGate.
  ///
  /// In en, this message translates to:
  /// **'Leave at gate'**
  String get statusLeftAtGate;

  /// No description provided for @statusInside.
  ///
  /// In en, this message translates to:
  /// **'Inside'**
  String get statusInside;

  /// No description provided for @statusExited.
  ///
  /// In en, this message translates to:
  /// **'Left'**
  String get statusExited;

  /// No description provided for @statusExpired.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get statusExpired;

  /// No description provided for @actionApprovedByCall.
  ///
  /// In en, this message translates to:
  /// **'Approved on call'**
  String get actionApprovedByCall;

  /// No description provided for @actionDeniedByCall.
  ///
  /// In en, this message translates to:
  /// **'Denied on call'**
  String get actionDeniedByCall;

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Visitor left'**
  String get actionCancel;

  /// No description provided for @actionLetIn.
  ///
  /// In en, this message translates to:
  /// **'Let in'**
  String get actionLetIn;

  /// No description provided for @actionExit.
  ///
  /// In en, this message translates to:
  /// **'Mark exit'**
  String get actionExit;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming in the next update'**
  String get comingSoon;

  /// No description provided for @chooseFlatFirst.
  ///
  /// In en, this message translates to:
  /// **'Choose a flat'**
  String get chooseFlatFirst;

  /// No description provided for @visitorAtGate.
  ///
  /// In en, this message translates to:
  /// **'{name} is at the gate'**
  String visitorAtGate(String name);

  /// No description provided for @leaveAtGate.
  ///
  /// In en, this message translates to:
  /// **'Leave at gate'**
  String get leaveAtGate;

  /// No description provided for @decidedOnCall.
  ///
  /// In en, this message translates to:
  /// **'Decided on a call with the guard'**
  String get decidedOnCall;

  /// No description provided for @noVisits.
  ///
  /// In en, this message translates to:
  /// **'No visitors yet.'**
  String get noVisits;

  /// No description provided for @moreActions.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreActions;

  /// No description provided for @actionParcelCollected.
  ///
  /// In en, this message translates to:
  /// **'Handed over'**
  String get actionParcelCollected;

  /// No description provided for @enterCodeTitle.
  ///
  /// In en, this message translates to:
  /// **'Enter code'**
  String get enterCodeTitle;

  /// No description provided for @codeHint.
  ///
  /// In en, this message translates to:
  /// **'6-digit code from the guest or staff'**
  String get codeHint;

  /// No description provided for @codeInvalid.
  ///
  /// In en, this message translates to:
  /// **'This code is not valid now.'**
  String get codeInvalid;

  /// No description provided for @codeUsedUp.
  ///
  /// In en, this message translates to:
  /// **'This code has already been used.'**
  String get codeUsedUp;

  /// No description provided for @passFor.
  ///
  /// In en, this message translates to:
  /// **'Guest for {flat}'**
  String passFor(String flat);

  /// No description provided for @validUntil.
  ///
  /// In en, this message translates to:
  /// **'Valid until {time}'**
  String validUntil(String time);

  /// No description provided for @guestLetIn.
  ///
  /// In en, this message translates to:
  /// **'{name} let in to {flat}.'**
  String guestLetIn(String name, String flat);

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check in'**
  String get checkIn;

  /// No description provided for @checkOut.
  ///
  /// In en, this message translates to:
  /// **'Check out'**
  String get checkOut;

  /// No description provided for @staffCheckedIn.
  ///
  /// In en, this message translates to:
  /// **'{name} checked in.'**
  String staffCheckedIn(String name);

  /// No description provided for @staffCheckedOut.
  ///
  /// In en, this message translates to:
  /// **'{name} checked out.'**
  String staffCheckedOut(String name);

  /// No description provided for @worksFor.
  ///
  /// In en, this message translates to:
  /// **'Works for {flats}'**
  String worksFor(String flats);

  /// No description provided for @policeVerification.
  ///
  /// In en, this message translates to:
  /// **'Police verification: {status}'**
  String policeVerification(String status);

  /// No description provided for @verificationNotSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Not submitted'**
  String get verificationNotSubmitted;

  /// No description provided for @verificationSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Submitted'**
  String get verificationSubmitted;

  /// No description provided for @verificationVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verificationVerified;

  /// No description provided for @verificationRejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get verificationRejected;

  /// No description provided for @offlineBanner.
  ///
  /// In en, this message translates to:
  /// **'No network. Codes still work; {count, plural, =0{nothing is waiting to sync.} =1{1 entry will sync when the network is back.} other{{count} entries will sync when the network is back.}}'**
  String offlineBanner(int count);

  /// No description provided for @syncingBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry waiting to sync.} other{{count} entries waiting to sync.}}'**
  String syncingBanner(int count);

  /// No description provided for @refusedBanner.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 entry was refused:} other{{count} entries were refused:}}'**
  String refusedBanner(int count);

  /// No description provided for @dismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get dismiss;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @guestName.
  ///
  /// In en, this message translates to:
  /// **'Guest\'s name'**
  String get guestName;

  /// No description provided for @guestPhoneOptional.
  ///
  /// In en, this message translates to:
  /// **'Guest\'s mobile (optional)'**
  String get guestPhoneOptional;

  /// No description provided for @passOnce.
  ///
  /// In en, this message translates to:
  /// **'One visit today'**
  String get passOnce;

  /// No description provided for @passDays.
  ///
  /// In en, this message translates to:
  /// **'Several days'**
  String get passDays;

  /// No description provided for @passDaysCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 day} other{{count} days}}'**
  String passDaysCount(int count);

  /// No description provided for @createPass.
  ///
  /// In en, this message translates to:
  /// **'Create code'**
  String get createPass;

  /// No description provided for @passCreatedTitle.
  ///
  /// In en, this message translates to:
  /// **'Code for {name}'**
  String passCreatedTitle(String name);

  /// No description provided for @passShareHelp.
  ///
  /// In en, this message translates to:
  /// **'Share this code with your guest. The guard will ask for it at the gate.'**
  String get passShareHelp;

  /// No description provided for @copyMessage.
  ///
  /// In en, this message translates to:
  /// **'Copy message'**
  String get copyMessage;

  /// No description provided for @copied.
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copied;

  /// No description provided for @passShareMessage.
  ///
  /// In en, this message translates to:
  /// **'{society}: your entry code is {code}. Valid until {time}. Show it to the guard.'**
  String passShareMessage(String society, String code, String time);

  /// No description provided for @activePasses.
  ///
  /// In en, this message translates to:
  /// **'Pre-approved guests'**
  String get activePasses;

  /// No description provided for @passOneVisit.
  ///
  /// In en, this message translates to:
  /// **'One visit'**
  String get passOneVisit;

  /// No description provided for @passAnyVisits.
  ///
  /// In en, this message translates to:
  /// **'Any number of visits'**
  String get passAnyVisits;

  /// No description provided for @cancelPass.
  ///
  /// In en, this message translates to:
  /// **'Cancel code'**
  String get cancelPass;

  /// No description provided for @deliveriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Deliveries'**
  String get deliveriesTitle;

  /// No description provided for @ruleAsk.
  ///
  /// In en, this message translates to:
  /// **'Ask me each time'**
  String get ruleAsk;

  /// No description provided for @ruleLeaveAtGate.
  ///
  /// In en, this message translates to:
  /// **'Leave at the gate'**
  String get ruleLeaveAtGate;

  /// No description provided for @ruleAllowIn.
  ///
  /// In en, this message translates to:
  /// **'Let them in'**
  String get ruleAllowIn;

  /// No description provided for @dailyHelpTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily help'**
  String get dailyHelpTitle;

  /// No description provided for @addDailyHelp.
  ///
  /// In en, this message translates to:
  /// **'Add daily help'**
  String get addDailyHelp;

  /// No description provided for @noDailyHelp.
  ///
  /// In en, this message translates to:
  /// **'No daily help added.'**
  String get noDailyHelp;

  /// No description provided for @serviceMaid.
  ///
  /// In en, this message translates to:
  /// **'Maid'**
  String get serviceMaid;

  /// No description provided for @serviceCook.
  ///
  /// In en, this message translates to:
  /// **'Cook'**
  String get serviceCook;

  /// No description provided for @serviceDriver.
  ///
  /// In en, this message translates to:
  /// **'Driver'**
  String get serviceDriver;

  /// No description provided for @serviceNanny.
  ///
  /// In en, this message translates to:
  /// **'Nanny'**
  String get serviceNanny;

  /// No description provided for @serviceCarCleaner.
  ///
  /// In en, this message translates to:
  /// **'Car cleaner'**
  String get serviceCarCleaner;

  /// No description provided for @serviceOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get serviceOther;

  /// No description provided for @staffCode.
  ///
  /// In en, this message translates to:
  /// **'Entry code {code}'**
  String staffCode(String code);

  /// No description provided for @staffAddedHelp.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s entry code is {code}. They tell the guard this code every day.'**
  String staffAddedHelp(String name, String code);

  /// No description provided for @attendanceTitle.
  ///
  /// In en, this message translates to:
  /// **'Attendance'**
  String get attendanceTitle;

  /// No description provided for @noAttendance.
  ///
  /// In en, this message translates to:
  /// **'No entries yet.'**
  String get noAttendance;

  /// No description provided for @inAt.
  ///
  /// In en, this message translates to:
  /// **'In {time}'**
  String inAt(String time);

  /// No description provided for @outAt.
  ///
  /// In en, this message translates to:
  /// **'Out {time}'**
  String outAt(String time);

  /// No description provided for @parcelCollectedAt.
  ///
  /// In en, this message translates to:
  /// **'Collected {time}'**
  String parcelCollectedAt(String time);

  /// No description provided for @adminDailyHelp.
  ///
  /// In en, this message translates to:
  /// **'Daily help'**
  String get adminDailyHelp;

  /// No description provided for @colName.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get colName;

  /// No description provided for @colService.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get colService;

  /// No description provided for @colPhone.
  ///
  /// In en, this message translates to:
  /// **'Mobile'**
  String get colPhone;

  /// No description provided for @colVerification.
  ///
  /// In en, this message translates to:
  /// **'Police verification'**
  String get colVerification;

  /// No description provided for @noStaff.
  ///
  /// In en, this message translates to:
  /// **'No daily help registered yet.'**
  String get noStaff;

  /// No description provided for @guardVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get guardVehicle;

  /// No description provided for @raiseAlarm.
  ///
  /// In en, this message translates to:
  /// **'Raise alarm'**
  String get raiseAlarm;

  /// No description provided for @alertKindSos.
  ///
  /// In en, this message translates to:
  /// **'SOS'**
  String get alertKindSos;

  /// No description provided for @alertKindMedical.
  ///
  /// In en, this message translates to:
  /// **'Medical'**
  String get alertKindMedical;

  /// No description provided for @alertKindFire.
  ///
  /// In en, this message translates to:
  /// **'Fire'**
  String get alertKindFire;

  /// No description provided for @alertKindSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get alertKindSecurity;

  /// No description provided for @alarmNote.
  ///
  /// In en, this message translates to:
  /// **'What is happening? (optional)'**
  String get alarmNote;

  /// No description provided for @sendAlarm.
  ///
  /// In en, this message translates to:
  /// **'Send alarm'**
  String get sendAlarm;

  /// No description provided for @alertFrom.
  ///
  /// In en, this message translates to:
  /// **'{kind} from {flat}'**
  String alertFrom(String kind, String flat);

  /// No description provided for @alertSocietyWide.
  ///
  /// In en, this message translates to:
  /// **'{kind} alarm for the whole society'**
  String alertSocietyWide(String kind);

  /// No description provided for @acknowledge.
  ///
  /// In en, this message translates to:
  /// **'On my way'**
  String get acknowledge;

  /// No description provided for @resolve.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get resolve;

  /// No description provided for @alertAcknowledged.
  ///
  /// In en, this message translates to:
  /// **'A guard is on the way.'**
  String get alertAcknowledged;

  /// No description provided for @alertSent.
  ///
  /// In en, this message translates to:
  /// **'Guards and the committee have been alerted.'**
  String get alertSent;

  /// No description provided for @cancelAlert.
  ///
  /// In en, this message translates to:
  /// **'Cancel (false alarm)'**
  String get cancelAlert;

  /// No description provided for @chooseGate.
  ///
  /// In en, this message translates to:
  /// **'Choose gate'**
  String get chooseGate;

  /// No description provided for @gateRefusedClosed.
  ///
  /// In en, this message translates to:
  /// **'{gate} is closed.'**
  String gateRefusedClosed(String gate);

  /// No description provided for @gateRefusedKind.
  ///
  /// In en, this message translates to:
  /// **'{gate} does not take {kind}. Send them to another gate.'**
  String gateRefusedKind(String gate, String kind);

  /// No description provided for @gateRefusedVehicles.
  ///
  /// In en, this message translates to:
  /// **'{gate} does not take vehicles.'**
  String gateRefusedVehicles(String gate);

  /// No description provided for @vehicleResident.
  ///
  /// In en, this message translates to:
  /// **'Resident vehicle · {flat}'**
  String vehicleResident(String flat);

  /// No description provided for @vehicleUnknown.
  ///
  /// In en, this message translates to:
  /// **'Not a registered resident vehicle'**
  String get vehicleUnknown;

  /// No description provided for @vehicleIn.
  ///
  /// In en, this message translates to:
  /// **'In'**
  String get vehicleIn;

  /// No description provided for @vehicleOut.
  ///
  /// In en, this message translates to:
  /// **'Out'**
  String get vehicleOut;

  /// No description provided for @vehicleLoggedIn.
  ///
  /// In en, this message translates to:
  /// **'{number} logged in.'**
  String vehicleLoggedIn(String number);

  /// No description provided for @vehicleLoggedOut.
  ///
  /// In en, this message translates to:
  /// **'{number} logged out.'**
  String vehicleLoggedOut(String number);

  /// No description provided for @logAsVisitor.
  ///
  /// In en, this message translates to:
  /// **'Log as visitor'**
  String get logAsVisitor;

  /// No description provided for @sosTitle.
  ///
  /// In en, this message translates to:
  /// **'Send an alert'**
  String get sosTitle;

  /// No description provided for @sosHelp.
  ///
  /// In en, this message translates to:
  /// **'Guards and the committee are alerted at once. Your emergency contacts get an SMS.'**
  String get sosHelp;

  /// No description provided for @emergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency contacts'**
  String get emergencyContacts;

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Add contact'**
  String get addContact;

  /// No description provided for @noContacts.
  ///
  /// In en, this message translates to:
  /// **'No emergency contacts. They get an SMS when you send an SOS.'**
  String get noContacts;

  /// No description provided for @adminGates.
  ///
  /// In en, this message translates to:
  /// **'Gates'**
  String get adminGates;

  /// No description provided for @addGate.
  ///
  /// In en, this message translates to:
  /// **'Add gate'**
  String get addGate;

  /// No description provided for @gateName.
  ///
  /// In en, this message translates to:
  /// **'Gate name'**
  String get gateName;

  /// No description provided for @gateTakes.
  ///
  /// In en, this message translates to:
  /// **'Lets in'**
  String get gateTakes;

  /// No description provided for @gateVehicles.
  ///
  /// In en, this message translates to:
  /// **'Vehicles allowed'**
  String get gateVehicles;

  /// No description provided for @gateOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get gateOpen;

  /// No description provided for @retentionTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy and retention'**
  String get retentionTitle;

  /// No description provided for @retentionVisits.
  ///
  /// In en, this message translates to:
  /// **'Keep visitor records for'**
  String get retentionVisits;

  /// No description provided for @retentionPhotos.
  ///
  /// In en, this message translates to:
  /// **'Keep visitor photos for'**
  String get retentionPhotos;

  /// No description provided for @daysCount.
  ///
  /// In en, this message translates to:
  /// **'{count} days'**
  String daysCount(int count);

  /// No description provided for @retentionHelp.
  ///
  /// In en, this message translates to:
  /// **'Older records and photos are deleted automatically every night.'**
  String get retentionHelp;

  /// No description provided for @gateKindMain.
  ///
  /// In en, this message translates to:
  /// **'Main'**
  String get gateKindMain;

  /// No description provided for @gateKindPedestrian.
  ///
  /// In en, this message translates to:
  /// **'Pedestrian'**
  String get gateKindPedestrian;

  /// No description provided for @gateKindService.
  ///
  /// In en, this message translates to:
  /// **'Service'**
  String get gateKindService;

  /// No description provided for @gateKindVehicle.
  ///
  /// In en, this message translates to:
  /// **'Vehicle'**
  String get gateKindVehicle;

  /// No description provided for @billingHeads.
  ///
  /// In en, this message translates to:
  /// **'Billing heads'**
  String get billingHeads;

  /// No description provided for @addHead.
  ///
  /// In en, this message translates to:
  /// **'Add billing head'**
  String get addHead;

  /// No description provided for @headMethod.
  ///
  /// In en, this message translates to:
  /// **'How it is charged'**
  String get headMethod;

  /// No description provided for @methodFixed.
  ///
  /// In en, this message translates to:
  /// **'Fixed per flat'**
  String get methodFixed;

  /// No description provided for @methodPerSqft.
  ///
  /// In en, this message translates to:
  /// **'Per sq ft of carpet area'**
  String get methodPerSqft;

  /// No description provided for @methodNonOccupancy.
  ///
  /// In en, this message translates to:
  /// **'Non-occupancy (% of service charges, flats with tenants)'**
  String get methodNonOccupancy;

  /// No description provided for @rateRupees.
  ///
  /// In en, this message translates to:
  /// **'Amount per month (₹)'**
  String get rateRupees;

  /// No description provided for @ratePerSqft.
  ///
  /// In en, this message translates to:
  /// **'Rate per sq ft per month (₹)'**
  String get ratePerSqft;

  /// No description provided for @ratePercent.
  ///
  /// In en, this message translates to:
  /// **'Percent of service charges'**
  String get ratePercent;

  /// No description provided for @creditTo.
  ///
  /// In en, this message translates to:
  /// **'Credited to'**
  String get creditTo;

  /// No description provided for @noHeads.
  ///
  /// In en, this message translates to:
  /// **'No billing heads yet. Add maintenance, sinking fund and the rest.'**
  String get noHeads;

  /// No description provided for @headRateFixed.
  ///
  /// In en, this message translates to:
  /// **'{amount} a month'**
  String headRateFixed(String amount);

  /// No description provided for @headRatePerSqft.
  ///
  /// In en, this message translates to:
  /// **'{amount} per sq ft a month'**
  String headRatePerSqft(String amount);

  /// No description provided for @headRatePercent.
  ///
  /// In en, this message translates to:
  /// **'{percent}% of service charges'**
  String headRatePercent(String percent);

  /// No description provided for @billsTitle.
  ///
  /// In en, this message translates to:
  /// **'Bills'**
  String get billsTitle;

  /// No description provided for @newBill.
  ///
  /// In en, this message translates to:
  /// **'New bill'**
  String get newBill;

  /// No description provided for @firstMonth.
  ///
  /// In en, this message translates to:
  /// **'First month'**
  String get firstMonth;

  /// No description provided for @periodLabel.
  ///
  /// In en, this message translates to:
  /// **'Period'**
  String get periodLabel;

  /// No description provided for @monthsCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 month} other{{count} months}}'**
  String monthsCount(int count);

  /// No description provided for @dueDate.
  ///
  /// In en, this message translates to:
  /// **'Due date'**
  String get dueDate;

  /// No description provided for @previewBill.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewBill;

  /// No description provided for @previewTitle.
  ///
  /// In en, this message translates to:
  /// **'Bill preview'**
  String get previewTitle;

  /// No description provided for @missingArea.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 flat has no carpet area, so per-sq-ft charges are left out for it.} other{{count} flats have no carpet area, so per-sq-ft charges are left out for them.}}'**
  String missingArea(int count);

  /// No description provided for @colTotal.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get colTotal;

  /// No description provided for @createDraft.
  ///
  /// In en, this message translates to:
  /// **'Save as draft'**
  String get createDraft;

  /// No description provided for @issueBills.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get issueBills;

  /// No description provided for @issueConfirm.
  ///
  /// In en, this message translates to:
  /// **'Issue {count} bills totalling {amount}? Issued bills are posted to the accounts and cannot be cancelled.'**
  String issueConfirm(int count, String amount);

  /// No description provided for @runDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get runDraft;

  /// No description provided for @runIssued.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get runIssued;

  /// No description provided for @runSummary.
  ///
  /// In en, this message translates to:
  /// **'{count} bills · {amount}'**
  String runSummary(int count, String amount);

  /// No description provided for @noBills.
  ///
  /// In en, this message translates to:
  /// **'No bills yet.'**
  String get noBills;

  /// No description provided for @adminDues.
  ///
  /// In en, this message translates to:
  /// **'Dues'**
  String get adminDues;

  /// No description provided for @oneOffCharge.
  ///
  /// In en, this message translates to:
  /// **'One-off charge'**
  String get oneOffCharge;

  /// No description provided for @chargeDescription.
  ///
  /// In en, this message translates to:
  /// **'What is it for?'**
  String get chargeDescription;

  /// No description provided for @amountRupees.
  ///
  /// In en, this message translates to:
  /// **'Amount (₹)'**
  String get amountRupees;

  /// No description provided for @colBalance.
  ///
  /// In en, this message translates to:
  /// **'Balance'**
  String get colBalance;

  /// No description provided for @advanceAmount.
  ///
  /// In en, this message translates to:
  /// **'{amount} advance'**
  String advanceAmount(String amount);

  /// No description provided for @youOwe.
  ///
  /// In en, this message translates to:
  /// **'You owe'**
  String get youOwe;

  /// No description provided for @nothingDue.
  ///
  /// In en, this message translates to:
  /// **'Nothing due'**
  String get nothingDue;

  /// No description provided for @paidAhead.
  ///
  /// In en, this message translates to:
  /// **'Paid in advance: {amount}'**
  String paidAhead(String amount);

  /// No description provided for @invoiceDue.
  ///
  /// In en, this message translates to:
  /// **'Due {date}'**
  String invoiceDue(String date);

  /// No description provided for @payComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Online payment is coming soon. Pay the society office for now.'**
  String get payComingSoon;

  /// No description provided for @payTitle.
  ///
  /// In en, this message translates to:
  /// **'Pay dues'**
  String get payTitle;

  /// No description provided for @payAmount.
  ///
  /// In en, this message translates to:
  /// **'Amount to pay (₹)'**
  String get payAmount;

  /// No description provided for @payAmountHelp.
  ///
  /// In en, this message translates to:
  /// **'You can pay part, or more as an advance.'**
  String get payAmountHelp;

  /// No description provided for @methodUpi.
  ///
  /// In en, this message translates to:
  /// **'UPI'**
  String get methodUpi;

  /// No description provided for @methodCard.
  ///
  /// In en, this message translates to:
  /// **'Card'**
  String get methodCard;

  /// No description provided for @methodNetbanking.
  ///
  /// In en, this message translates to:
  /// **'Net banking'**
  String get methodNetbanking;

  /// No description provided for @methodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get methodCash;

  /// No description provided for @methodCheque.
  ///
  /// In en, this message translates to:
  /// **'Cheque'**
  String get methodCheque;

  /// No description provided for @methodBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get methodBankTransfer;

  /// No description provided for @feeLine.
  ///
  /// In en, this message translates to:
  /// **'Fee {amount}'**
  String feeLine(String amount);

  /// No description provided for @noFee.
  ///
  /// In en, this message translates to:
  /// **'No fee'**
  String get noFee;

  /// No description provided for @payTotal.
  ///
  /// In en, this message translates to:
  /// **'Pay {amount}'**
  String payTotal(String amount);

  /// No description provided for @paymentWaiting.
  ///
  /// In en, this message translates to:
  /// **'Complete the payment on the page that opened. This screen updates by itself.'**
  String get paymentWaiting;

  /// No description provided for @paymentDone.
  ///
  /// In en, this message translates to:
  /// **'Payment received'**
  String get paymentDone;

  /// No description provided for @receiptNumber.
  ///
  /// In en, this message translates to:
  /// **'Receipt {number}'**
  String receiptNumber(String number);

  /// No description provided for @paymentFailed.
  ///
  /// In en, this message translates to:
  /// **'The payment did not go through: {reason}'**
  String paymentFailed(String reason);

  /// No description provided for @demoConfirmPayment.
  ///
  /// In en, this message translates to:
  /// **'Demo: mark as paid'**
  String get demoConfirmPayment;

  /// No description provided for @onlineNotReady.
  ///
  /// In en, this message translates to:
  /// **'Online payment is not set up for this society yet. Pay the society office.'**
  String get onlineNotReady;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @paymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get paymentsTitle;

  /// No description provided for @noPayments.
  ///
  /// In en, this message translates to:
  /// **'No payments yet.'**
  String get noPayments;

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record payment'**
  String get recordPayment;

  /// No description provided for @referenceLabel.
  ///
  /// In en, this message translates to:
  /// **'Cheque number or reference'**
  String get referenceLabel;

  /// No description provided for @receivedOn.
  ///
  /// In en, this message translates to:
  /// **'Received on'**
  String get receivedOn;

  /// No description provided for @paymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Receipt {number} recorded.'**
  String paymentRecorded(String number);

  /// No description provided for @feeSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Online payment fees'**
  String get feeSettingsTitle;

  /// No description provided for @feeSettingsHelp.
  ///
  /// In en, this message translates to:
  /// **'Fees residents pay on top. UPI is always free.'**
  String get feeSettingsHelp;

  /// No description provided for @cardFee.
  ///
  /// In en, this message translates to:
  /// **'Card fee'**
  String get cardFee;

  /// No description provided for @netbankingFee.
  ///
  /// In en, this message translates to:
  /// **'Net banking fee'**
  String get netbankingFee;

  /// No description provided for @feeNone.
  ///
  /// In en, this message translates to:
  /// **'None (society pays)'**
  String get feeNone;

  /// No description provided for @percentValue.
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percentValue(String value);

  /// No description provided for @onlineStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Online payment is set up.'**
  String get onlineStatusReady;

  /// No description provided for @onlineStatusNotReady.
  ///
  /// In en, this message translates to:
  /// **'Online payment is not set up yet. Each society\'s own merchant account is connected during onboarding.'**
  String get onlineStatusNotReady;

  /// No description provided for @payStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get payStatusPending;

  /// No description provided for @payStatusCaptured.
  ///
  /// In en, this message translates to:
  /// **'Received'**
  String get payStatusCaptured;

  /// No description provided for @payStatusFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get payStatusFailed;

  /// No description provided for @interestTitle.
  ///
  /// In en, this message translates to:
  /// **'Interest and late fees'**
  String get interestTitle;

  /// No description provided for @interestRate.
  ///
  /// In en, this message translates to:
  /// **'Interest a year (simple)'**
  String get interestRate;

  /// No description provided for @graceDays.
  ///
  /// In en, this message translates to:
  /// **'Grace period'**
  String get graceDays;

  /// No description provided for @lateFee.
  ///
  /// In en, this message translates to:
  /// **'Late fee per overdue bill (₹)'**
  String get lateFee;

  /// No description provided for @interestHelp.
  ///
  /// In en, this message translates to:
  /// **'Charged on the next bill, only on unpaid charges (never on interest). Maharashtra allows at most 12% a year.'**
  String get interestHelp;

  /// No description provided for @defaultersTitle.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get defaultersTitle;

  /// No description provided for @noDefaulters.
  ///
  /// In en, this message translates to:
  /// **'No overdue bills.'**
  String get noDefaulters;

  /// No description provided for @colOverdue.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get colOverdue;

  /// No description provided for @colOldestDue.
  ///
  /// In en, this message translates to:
  /// **'Due since'**
  String get colOldestDue;

  /// No description provided for @colDays.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get colDays;

  /// No description provided for @colReminded.
  ///
  /// In en, this message translates to:
  /// **'Last reminder'**
  String get colReminded;

  /// No description provided for @remind.
  ///
  /// In en, this message translates to:
  /// **'Remind'**
  String get remind;

  /// No description provided for @reminderQueued.
  ///
  /// In en, this message translates to:
  /// **'Reminder queued. It is sent between 9 am and 8 pm.'**
  String get reminderQueued;

  /// No description provided for @kpiCollection.
  ///
  /// In en, this message translates to:
  /// **'Collected, last bill'**
  String get kpiCollection;

  /// No description provided for @kpiOutstanding.
  ///
  /// In en, this message translates to:
  /// **'Overdue dues'**
  String get kpiOutstanding;

  /// No description provided for @kpiDefaulters.
  ///
  /// In en, this message translates to:
  /// **'Flats overdue'**
  String get kpiDefaulters;

  /// No description provided for @overdueSince.
  ///
  /// In en, this message translates to:
  /// **'Overdue since {date}'**
  String overdueSince(String date);

  /// No description provided for @noticesTitle.
  ///
  /// In en, this message translates to:
  /// **'Notices'**
  String get noticesTitle;

  /// No description provided for @noNotices.
  ///
  /// In en, this message translates to:
  /// **'No notices.'**
  String get noNotices;

  /// No description provided for @newNotice.
  ///
  /// In en, this message translates to:
  /// **'New notice'**
  String get newNotice;

  /// No description provided for @noticeTitleLabel.
  ///
  /// In en, this message translates to:
  /// **'Title'**
  String get noticeTitleLabel;

  /// No description provided for @noticeBodyLabel.
  ///
  /// In en, this message translates to:
  /// **'Message'**
  String get noticeBodyLabel;

  /// No description provided for @audienceLabel.
  ///
  /// In en, this message translates to:
  /// **'Send to'**
  String get audienceLabel;

  /// No description provided for @audienceEveryone.
  ///
  /// In en, this message translates to:
  /// **'Everyone'**
  String get audienceEveryone;

  /// No description provided for @audienceBlocks.
  ///
  /// In en, this message translates to:
  /// **'Chosen blocks'**
  String get audienceBlocks;

  /// No description provided for @audienceRoles.
  ///
  /// In en, this message translates to:
  /// **'Chosen people'**
  String get audienceRoles;

  /// No description provided for @pinNotice.
  ///
  /// In en, this message translates to:
  /// **'Pin to the top'**
  String get pinNotice;

  /// No description provided for @publish.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get publish;

  /// No description provided for @emergencyBroadcast.
  ///
  /// In en, this message translates to:
  /// **'Emergency broadcast'**
  String get emergencyBroadcast;

  /// No description provided for @emergencyHelp.
  ///
  /// In en, this message translates to:
  /// **'Goes to everyone at once, by push and SMS, even at night.'**
  String get emergencyHelp;

  /// No description provided for @emergencyConfirm.
  ///
  /// In en, this message translates to:
  /// **'Send this emergency message to everyone now?'**
  String get emergencyConfirm;

  /// No description provided for @emergencyLabel.
  ///
  /// In en, this message translates to:
  /// **'EMERGENCY'**
  String get emergencyLabel;

  /// No description provided for @pinnedLabel.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get pinnedLabel;

  /// No description provided for @readCount.
  ///
  /// In en, this message translates to:
  /// **'Read by {read} of {audience}'**
  String readCount(int read, int audience);

  /// No description provided for @noticeSent.
  ///
  /// In en, this message translates to:
  /// **'Notice sent.'**
  String get noticeSent;

  /// No description provided for @roleCommittee.
  ///
  /// In en, this message translates to:
  /// **'Committee'**
  String get roleCommittee;

  /// No description provided for @categoryLabel.
  ///
  /// In en, this message translates to:
  /// **'What is it about?'**
  String get categoryLabel;

  /// No description provided for @whereLabel.
  ///
  /// In en, this message translates to:
  /// **'Where?'**
  String get whereLabel;

  /// No description provided for @whereMyFlat.
  ///
  /// In en, this message translates to:
  /// **'My flat'**
  String get whereMyFlat;

  /// No description provided for @whereCommon.
  ///
  /// In en, this message translates to:
  /// **'Common area'**
  String get whereCommon;

  /// No description provided for @locationLabel.
  ///
  /// In en, this message translates to:
  /// **'Which place? (lift, lobby, parking…)'**
  String get locationLabel;

  /// No description provided for @describeProblem.
  ///
  /// In en, this message translates to:
  /// **'Describe the problem'**
  String get describeProblem;

  /// No description provided for @addPhoto.
  ///
  /// In en, this message translates to:
  /// **'Add photo'**
  String get addPhoto;

  /// No description provided for @photosCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 photo} other{{count} photos}}'**
  String photosCount(int count);

  /// No description provided for @submitComplaint.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submitComplaint;

  /// No description provided for @complaintRaised.
  ///
  /// In en, this message translates to:
  /// **'Complaint #{number} raised.'**
  String complaintRaised(int number);

  /// No description provided for @noComplaints.
  ///
  /// In en, this message translates to:
  /// **'No complaints.'**
  String get noComplaints;

  /// No description provided for @tStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get tStatusOpen;

  /// No description provided for @tStatusAssigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get tStatusAssigned;

  /// No description provided for @tStatusInProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get tStatusInProgress;

  /// No description provided for @tStatusResolved.
  ///
  /// In en, this message translates to:
  /// **'Resolved'**
  String get tStatusResolved;

  /// No description provided for @tStatusClosed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get tStatusClosed;

  /// No description provided for @tStatusReopened.
  ///
  /// In en, this message translates to:
  /// **'Reopened'**
  String get tStatusReopened;

  /// No description provided for @dueBy.
  ///
  /// In en, this message translates to:
  /// **'Due {time}'**
  String dueBy(String time);

  /// No description provided for @overdueLabel.
  ///
  /// In en, this message translates to:
  /// **'Overdue'**
  String get overdueLabel;

  /// No description provided for @commentHint.
  ///
  /// In en, this message translates to:
  /// **'Write a comment'**
  String get commentHint;

  /// No description provided for @fixedButton.
  ///
  /// In en, this message translates to:
  /// **'It\'s fixed'**
  String get fixedButton;

  /// No description provided for @notFixedButton.
  ///
  /// In en, this message translates to:
  /// **'Still not fixed'**
  String get notFixedButton;

  /// No description provided for @whatIsWrong.
  ///
  /// In en, this message translates to:
  /// **'What is still wrong?'**
  String get whatIsWrong;

  /// No description provided for @rateService.
  ///
  /// In en, this message translates to:
  /// **'How was it handled?'**
  String get rateService;

  /// No description provided for @societyOffice.
  ///
  /// In en, this message translates to:
  /// **'Society office'**
  String get societyOffice;

  /// No description provided for @assignTo.
  ///
  /// In en, this message translates to:
  /// **'Assign to'**
  String get assignTo;

  /// No description provided for @startWork.
  ///
  /// In en, this message translates to:
  /// **'Start work'**
  String get startWork;

  /// No description provided for @resolveLabel.
  ///
  /// In en, this message translates to:
  /// **'Mark resolved'**
  String get resolveLabel;

  /// No description provided for @resolutionNote.
  ///
  /// In en, this message translates to:
  /// **'What was done? (optional)'**
  String get resolutionNote;

  /// No description provided for @kpiOpenComplaints.
  ///
  /// In en, this message translates to:
  /// **'Open complaints'**
  String get kpiOpenComplaints;

  /// No description provided for @kpiOverdueComplaints.
  ///
  /// In en, this message translates to:
  /// **'Complaints overdue'**
  String get kpiOverdueComplaints;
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
