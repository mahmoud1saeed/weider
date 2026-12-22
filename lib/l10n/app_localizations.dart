import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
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
    Locale('ar'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Weider'**
  String get appTitle;

  /// No description provided for @commandCenter.
  ///
  /// In en, this message translates to:
  /// **'Command Center'**
  String get commandCenter;

  /// No description provided for @aboutApp.
  ///
  /// In en, this message translates to:
  /// **'About the app'**
  String get aboutApp;

  /// No description provided for @aboutAppDescription.
  ///
  /// In en, this message translates to:
  /// **'This app is designed to simplify the management of the gym and track subscriptions for trainees while making their contact details easily accessible.'**
  String get aboutAppDescription;

  /// No description provided for @developerSignature.
  ///
  /// In en, this message translates to:
  /// **'Signature'**
  String get developerSignature;

  /// No description provided for @phoneNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumberLabel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @registerNewAthlete.
  ///
  /// In en, this message translates to:
  /// **'Register New Athlete'**
  String get registerNewAthlete;

  /// No description provided for @remove.
  ///
  /// In en, this message translates to:
  /// **'Delete Member'**
  String get remove;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @removeUser.
  ///
  /// In en, this message translates to:
  /// **'Delete Member Account'**
  String get removeUser;

  /// No description provided for @removeUserConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Do you want to remove {name}?,  This will permanently delete their membership history and data'**
  String removeUserConfirmation(Object name);

  /// No description provided for @allMembers.
  ///
  /// In en, this message translates to:
  /// **'All Members'**
  String get allMembers;

  /// No description provided for @searchByName.
  ///
  /// In en, this message translates to:
  /// **'Search by name'**
  String get searchByName;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'like /\'mahmo/\''**
  String get searchHint;

  /// No description provided for @attentionRequired.
  ///
  /// In en, this message translates to:
  /// **'Attention Required'**
  String get attentionRequired;

  /// No description provided for @expiringToday.
  ///
  /// In en, this message translates to:
  /// **'Expiring Today'**
  String get expiringToday;

  /// No description provided for @expiring3Days.
  ///
  /// In en, this message translates to:
  /// **'Expiring 3 Days'**
  String get expiring3Days;

  /// No description provided for @expiring7Days.
  ///
  /// In en, this message translates to:
  /// **'Expiring 7 Days'**
  String get expiring7Days;

  /// No description provided for @totalMembers.
  ///
  /// In en, this message translates to:
  /// **'TOTAL MEMBERS'**
  String get totalMembers;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'ACTIVE'**
  String get active;

  /// No description provided for @expiredLabel.
  ///
  /// In en, this message translates to:
  /// **'EXPIRED'**
  String get expiredLabel;

  /// No description provided for @attentionRequiredSummary.
  ///
  /// In en, this message translates to:
  /// **'Attention required'**
  String get attentionRequiredSummary;

  /// No description provided for @monthlyRevenue.
  ///
  /// In en, this message translates to:
  /// **'MONTHLY REVENUE'**
  String get monthlyRevenue;

  /// No description provided for @estimatedFor.
  ///
  /// In en, this message translates to:
  /// **'Estimated for {month}'**
  String estimatedFor(Object month);

  /// No description provided for @subscriptionHistory.
  ///
  /// In en, this message translates to:
  /// **'Subscription History'**
  String get subscriptionHistory;

  /// No description provided for @activePlan.
  ///
  /// In en, this message translates to:
  /// **'Active Plan'**
  String get activePlan;

  /// No description provided for @planType.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get planType;

  /// No description provided for @price.
  ///
  /// In en, this message translates to:
  /// **'Price'**
  String get price;

  /// No description provided for @duration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get duration;

  /// No description provided for @contactInfo.
  ///
  /// In en, this message translates to:
  /// **'Contact Info'**
  String get contactInfo;

  /// No description provided for @personalDetails.
  ///
  /// In en, this message translates to:
  /// **'Personal Details'**
  String get personalDetails;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'FULL NAME'**
  String get fullName;

  /// No description provided for @phoneNumberInput.
  ///
  /// In en, this message translates to:
  /// **'PHONE NUMBER'**
  String get phoneNumberInput;

  /// No description provided for @subscriptionPlan.
  ///
  /// In en, this message translates to:
  /// **'Subscription Plan'**
  String get subscriptionPlan;

  /// No description provided for @startDate.
  ///
  /// In en, this message translates to:
  /// **'START DATE'**
  String get startDate;

  /// No description provided for @subscriptionInterval.
  ///
  /// In en, this message translates to:
  /// **'SUBSCRIPTION INTERVAL'**
  String get subscriptionInterval;

  /// No description provided for @internalRemarks.
  ///
  /// In en, this message translates to:
  /// **'INTERNAL REMARKS'**
  String get internalRemarks;

  /// No description provided for @administrativeNotes.
  ///
  /// In en, this message translates to:
  /// **'Administrative Notes'**
  String get administrativeNotes;

  /// No description provided for @addNotes.
  ///
  /// In en, this message translates to:
  /// **'ADD NOTES'**
  String get addNotes;

  /// No description provided for @removeNotes.
  ///
  /// In en, this message translates to:
  /// **'REMOVE NOTES'**
  String get removeNotes;

  /// No description provided for @notes.
  ///
  /// In en, this message translates to:
  /// **'notes'**
  String get notes;

  /// No description provided for @administrativeNotesSection.
  ///
  /// In en, this message translates to:
  /// **'Administrative Notes'**
  String get administrativeNotesSection;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @activeStatus.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get activeStatus;

  /// No description provided for @inactiveStatus.
  ///
  /// In en, this message translates to:
  /// **'In-Active'**
  String get inactiveStatus;

  /// No description provided for @day.
  ///
  /// In en, this message translates to:
  /// **'Day'**
  String get day;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'Days'**
  String get days;

  /// No description provided for @remaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get remaining;

  /// No description provided for @expired.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get expired;

  /// No description provided for @renew.
  ///
  /// In en, this message translates to:
  /// **'Renew'**
  String get renew;

  /// No description provided for @confirmRenewal.
  ///
  /// In en, this message translates to:
  /// **'Confirm Renewal'**
  String get confirmRenewal;

  /// No description provided for @cancelAndReturn.
  ///
  /// In en, this message translates to:
  /// **'CANCEL AND RETURN'**
  String get cancelAndReturn;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found'**
  String get pageNotFound;

  /// No description provided for @chooseZipFile.
  ///
  /// In en, this message translates to:
  /// **'Choose ZIP file'**
  String get chooseZipFile;

  /// No description provided for @usersDataShareTitle.
  ///
  /// In en, this message translates to:
  /// **'Users Data'**
  String get usersDataShareTitle;

  /// No description provided for @subscriptionExpiredTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription Expired'**
  String get subscriptionExpiredTitle;

  /// No description provided for @subscriptionExpiredBody.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s subscription has expired.'**
  String subscriptionExpiredBody(Object name);

  /// No description provided for @subscriptionReminderTitle.
  ///
  /// In en, this message translates to:
  /// **'Subscription Reminder'**
  String get subscriptionReminderTitle;

  /// No description provided for @subscriptionReminderBody.
  ///
  /// In en, this message translates to:
  /// **'{name}\'s subscription will expire in {days} days.'**
  String subscriptionReminderBody(Object days, Object name);

  /// No description provided for @camera.
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get camera;

  /// No description provided for @gallery.
  ///
  /// In en, this message translates to:
  /// **'Gallery'**
  String get gallery;

  /// No description provided for @newExpiryDate.
  ///
  /// In en, this message translates to:
  /// **'New Expiry Date'**
  String get newExpiryDate;

  /// No description provided for @intervalPlan.
  ///
  /// In en, this message translates to:
  /// **'Interval plan'**
  String get intervalPlan;

  /// No description provided for @whatsappMessage.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}, your subscription will expire soon, and I just remembered you.'**
  String whatsappMessage(Object name);

  /// No description provided for @nameRequiredValidation.
  ///
  /// In en, this message translates to:
  /// **'Please enter the user\'s name.'**
  String get nameRequiredValidation;

  /// No description provided for @nameSymbolsValidation.
  ///
  /// In en, this message translates to:
  /// **'Please enter a user name without symbols.'**
  String get nameSymbolsValidation;

  /// No description provided for @phoneNumberValidation.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number.'**
  String get phoneNumberValidation;

  /// No description provided for @startDateRequiredValidation.
  ///
  /// In en, this message translates to:
  /// **'Please enter the subscription start date.'**
  String get startDateRequiredValidation;

  /// No description provided for @subscriptionPlanHint.
  ///
  /// In en, this message translates to:
  /// **'2026-05-22'**
  String get subscriptionPlanHint;

  /// No description provided for @uploadPhoto.
  ///
  /// In en, this message translates to:
  /// **'Upload Photo'**
  String get uploadPhoto;

  /// No description provided for @updateImage.
  ///
  /// In en, this message translates to:
  /// **'Update Image'**
  String get updateImage;

  /// No description provided for @imageSelectionHint.
  ///
  /// In en, this message translates to:
  /// **'Recommended: Square JPG or PNG, max 5MB'**
  String get imageSelectionHint;

  /// No description provided for @oneMonthPlan.
  ///
  /// In en, this message translates to:
  /// **'1 month'**
  String get oneMonthPlan;

  /// No description provided for @threeMonthPlan.
  ///
  /// In en, this message translates to:
  /// **'3 months'**
  String get threeMonthPlan;

  /// No description provided for @sixMonthPlan.
  ///
  /// In en, this message translates to:
  /// **'6 months'**
  String get sixMonthPlan;

  /// No description provided for @twelveMonthPlan.
  ///
  /// In en, this message translates to:
  /// **'12 months'**
  String get twelveMonthPlan;

  /// No description provided for @daysLeft.
  ///
  /// In en, this message translates to:
  /// **'Days Left'**
  String get daysLeft;

  /// No description provided for @exportedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Users Exported Successfully'**
  String get exportedSuccessfully;

  /// No description provided for @importedFailed.
  ///
  /// In en, this message translates to:
  /// **'Failed to import users, please try again'**
  String get importedFailed;

  /// No description provided for @importedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Imported User Successfully'**
  String get importedSuccessfully;

  /// No description provided for @importedCancel.
  ///
  /// In en, this message translates to:
  /// **'No File Selected to import from'**
  String get importedCancel;

  /// No description provided for @exportedCancel.
  ///
  /// In en, this message translates to:
  /// **'Export file operation was cancelled'**
  String get exportedCancel;

  /// No description provided for @importing.
  ///
  /// In en, this message translates to:
  /// **'Importing...'**
  String get importing;

  /// No description provided for @extractBackup.
  ///
  /// In en, this message translates to:
  /// **'Extracting backup...\nPlease wait'**
  String get extractBackup;

  /// No description provided for @noMembersYet.
  ///
  /// In en, this message translates to:
  /// **'No members yet'**
  String get noMembersYet;

  /// No description provided for @noMembersHint.
  ///
  /// In en, this message translates to:
  /// **'Tap + to register your first athlete.'**
  String get noMembersHint;

  /// No description provided for @noMatchingMembers.
  ///
  /// In en, this message translates to:
  /// **'No matching members'**
  String get noMatchingMembers;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear filters'**
  String get clearFilters;

  /// No description provided for @dailySummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Daily Membership Summary'**
  String get dailySummaryTitle;

  /// No description provided for @dailySummaryBody.
  ///
  /// In en, this message translates to:
  /// **'{expiringCount} expiring soon, {expiredCount} expired.'**
  String dailySummaryBody(int expiringCount, int expiredCount);

  /// No description provided for @reminderSettings.
  ///
  /// In en, this message translates to:
  /// **'Reminder Settings'**
  String get reminderSettings;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder Time'**
  String get reminderTime;

  /// No description provided for @dailySummaryReminder.
  ///
  /// In en, this message translates to:
  /// **'Daily Summary Reminder'**
  String get dailySummaryReminder;

  /// No description provided for @dailySummarySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Notify daily when members are expiring soon or expired'**
  String get dailySummarySubtitle;

  /// No description provided for @reminderUpdated.
  ///
  /// In en, this message translates to:
  /// **'Reminder settings updated'**
  String get reminderUpdated;

  /// No description provided for @nearbySync.
  ///
  /// In en, this message translates to:
  /// **'Nearby Sync'**
  String get nearbySync;

  /// No description provided for @nearbySyncSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sync members and photos directly with another nearby Android device offline.'**
  String get nearbySyncSubtitle;

  /// No description provided for @waitForNearbyDevice.
  ///
  /// In en, this message translates to:
  /// **'Wait for Nearby Device'**
  String get waitForNearbyDevice;

  /// No description provided for @waitForNearbyDeviceDesc.
  ///
  /// In en, this message translates to:
  /// **'Make this device visible so another device can connect'**
  String get waitForNearbyDeviceDesc;

  /// No description provided for @searchForNearbyDevice.
  ///
  /// In en, this message translates to:
  /// **'Search for Nearby Device'**
  String get searchForNearbyDevice;

  /// No description provided for @searchForNearbyDeviceDesc.
  ///
  /// In en, this message translates to:
  /// **'Scan for a waiting device nearby to start two-way sync'**
  String get searchForNearbyDeviceDesc;

  /// No description provided for @requestingPermissions.
  ///
  /// In en, this message translates to:
  /// **'Requesting permissions...'**
  String get requestingPermissions;

  /// No description provided for @waitingForConnection.
  ///
  /// In en, this message translates to:
  /// **'Waiting for a nearby device...'**
  String get waitingForConnection;

  /// No description provided for @searchingNearbyDevices.
  ///
  /// In en, this message translates to:
  /// **'Searching for nearby devices...'**
  String get searchingNearbyDevices;

  /// No description provided for @discoveredDevices.
  ///
  /// In en, this message translates to:
  /// **'Discovered Devices'**
  String get discoveredDevices;

  /// No description provided for @noDevicesFoundYet.
  ///
  /// In en, this message translates to:
  /// **'No devices found yet. Keep both devices close with Bluetooth & Wi-Fi enabled.'**
  String get noDevicesFoundYet;

  /// No description provided for @connectingToDevice.
  ///
  /// In en, this message translates to:
  /// **'Connecting to {deviceName}...'**
  String connectingToDevice(String deviceName);

  /// No description provided for @verifyConnectionPin.
  ///
  /// In en, this message translates to:
  /// **'Verify Connection PIN'**
  String get verifyConnectionPin;

  /// No description provided for @verifyConnectionPinDesc.
  ///
  /// In en, this message translates to:
  /// **'Confirm this 4-digit PIN matches the code shown on {deviceName}:'**
  String verifyConnectionPinDesc(String deviceName);

  /// No description provided for @accept.
  ///
  /// In en, this message translates to:
  /// **'Accept'**
  String get accept;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @syncingData.
  ///
  /// In en, this message translates to:
  /// **'Syncing data...'**
  String get syncingData;

  /// No description provided for @syncStepSendingData.
  ///
  /// In en, this message translates to:
  /// **'Sending member records...'**
  String get syncStepSendingData;

  /// No description provided for @syncStepMerging.
  ///
  /// In en, this message translates to:
  /// **'Merging member updates...'**
  String get syncStepMerging;

  /// No description provided for @syncStepTransferringImages.
  ///
  /// In en, this message translates to:
  /// **'Transferring photos ({received}/{total})...'**
  String syncStepTransferringImages(int received, int total);

  /// No description provided for @syncStepCompleting.
  ///
  /// In en, this message translates to:
  /// **'Finalizing sync...'**
  String get syncStepCompleting;

  /// No description provided for @syncCompletedTitle.
  ///
  /// In en, this message translates to:
  /// **'Sync Complete'**
  String get syncCompletedTitle;

  /// No description provided for @syncAddedCount.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get syncAddedCount;

  /// No description provided for @syncUpdatedCount.
  ///
  /// In en, this message translates to:
  /// **'Updated'**
  String get syncUpdatedCount;

  /// No description provided for @syncDeletedCount.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get syncDeletedCount;

  /// No description provided for @syncImagesCount.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get syncImagesCount;

  /// No description provided for @syncRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get syncRetry;

  /// No description provided for @syncDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get syncDone;

  /// No description provided for @stopWaiting.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopWaiting;

  /// No description provided for @syncPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth and nearby Wi-Fi permissions are required for Nearby Sync.'**
  String get syncPermissionDenied;

  /// No description provided for @syncUnsupportedPlatform.
  ///
  /// In en, this message translates to:
  /// **'Nearby Sync is currently supported on Android devices only.'**
  String get syncUnsupportedPlatform;

  /// No description provided for @syncFailedMessage.
  ///
  /// In en, this message translates to:
  /// **'Sync failed: {error}'**
  String syncFailedMessage(String error);

  /// No description provided for @paymentModeLabel.
  ///
  /// In en, this message translates to:
  /// **'PAYMENT MODE'**
  String get paymentModeLabel;

  /// No description provided for @paymentFull.
  ///
  /// In en, this message translates to:
  /// **'Full'**
  String get paymentFull;

  /// No description provided for @paymentPartialAdvance.
  ///
  /// In en, this message translates to:
  /// **'Partial / Advance'**
  String get paymentPartialAdvance;

  /// No description provided for @paymentDeferred.
  ///
  /// In en, this message translates to:
  /// **'Deferred'**
  String get paymentDeferred;

  /// No description provided for @amountPaid.
  ///
  /// In en, this message translates to:
  /// **'Amount Paid'**
  String get amountPaid;

  /// No description provided for @amountPaidHint.
  ///
  /// In en, this message translates to:
  /// **'Enter paid amount'**
  String get amountPaidHint;

  /// No description provided for @amountPaidValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount (0 or more).'**
  String get amountPaidValidation;

  /// No description provided for @dueDateOptional.
  ///
  /// In en, this message translates to:
  /// **'Due Date (Optional)'**
  String get dueDateOptional;

  /// No description provided for @dueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Due: {date}'**
  String dueDateLabel(String date);

  /// No description provided for @remainingBalanceBadge.
  ///
  /// In en, this message translates to:
  /// **'Remaining: {amount}'**
  String remainingBalanceBadge(String amount);

  /// No description provided for @advanceCreditBadge.
  ///
  /// In en, this message translates to:
  /// **'Credit: {amount}'**
  String advanceCreditBadge(String amount);

  /// No description provided for @recordPayment.
  ///
  /// In en, this message translates to:
  /// **'Record Payment'**
  String get recordPayment;

  /// No description provided for @payRemaining.
  ///
  /// In en, this message translates to:
  /// **'Pay Remaining ({amount})'**
  String payRemaining(String amount);

  /// No description provided for @paymentAmount.
  ///
  /// In en, this message translates to:
  /// **'Payment Amount'**
  String get paymentAmount;

  /// No description provided for @paymentAmountValidation.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount greater than 0.'**
  String get paymentAmountValidation;

  /// No description provided for @paymentNoteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (Optional)'**
  String get paymentNoteOptional;

  /// No description provided for @paymentHistory.
  ///
  /// In en, this message translates to:
  /// **'Payment History'**
  String get paymentHistory;

  /// No description provided for @pendingReceivables.
  ///
  /// In en, this message translates to:
  /// **'PENDING RECEIVABLES'**
  String get pendingReceivables;

  /// No description provided for @pendingPaymentFilter.
  ///
  /// In en, this message translates to:
  /// **'Pending Payment'**
  String get pendingPaymentFilter;

  /// No description provided for @pendingMembersCount.
  ///
  /// In en, this message translates to:
  /// **'{count} pending'**
  String pendingMembersCount(int count);

  /// No description provided for @paidLabel.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paidLabel;

  /// No description provided for @paymentRecorded.
  ///
  /// In en, this message translates to:
  /// **'Payment recorded'**
  String get paymentRecorded;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @unread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get unread;

  /// No description provided for @markAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllRead;

  /// No description provided for @clearAll.
  ///
  /// In en, this message translates to:
  /// **'Clear all'**
  String get clearAll;

  /// No description provided for @clearNotificationsTitle.
  ///
  /// In en, this message translates to:
  /// **'Clear notifications?'**
  String get clearNotificationsTitle;

  /// No description provided for @clearNotificationsBody.
  ///
  /// In en, this message translates to:
  /// **'This will remove all notifications from your history.'**
  String get clearNotificationsBody;

  /// No description provided for @noNotificationsYet.
  ///
  /// In en, this message translates to:
  /// **'No notifications yet'**
  String get noNotificationsYet;

  /// No description provided for @noNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Upcoming subscription alerts will appear here when due.'**
  String get noNotificationsHint;

  /// No description provided for @noUnreadNotifications.
  ///
  /// In en, this message translates to:
  /// **'You\'re all caught up'**
  String get noUnreadNotifications;

  /// No description provided for @noUnreadNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'All notifications have been read.'**
  String get noUnreadNotificationsHint;

  /// No description provided for @notificationDismissed.
  ///
  /// In en, this message translates to:
  /// **'Notification dismissed'**
  String get notificationDismissed;

  /// No description provided for @memberNotFound.
  ///
  /// In en, this message translates to:
  /// **'This member is no longer available.'**
  String get memberNotFound;

  /// No description provided for @notificationTypePreExpiry.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get notificationTypePreExpiry;

  /// No description provided for @notificationTypeExpiryDay.
  ///
  /// In en, this message translates to:
  /// **'Expired'**
  String get notificationTypeExpiryDay;

  /// No description provided for @notificationTypeDailySummary.
  ///
  /// In en, this message translates to:
  /// **'Summary'**
  String get notificationTypeDailySummary;

  /// No description provided for @finance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get finance;

  /// No description provided for @totalCollected.
  ///
  /// In en, this message translates to:
  /// **'TOTAL COLLECTED'**
  String get totalCollected;

  /// No description provided for @advanceCredit.
  ///
  /// In en, this message translates to:
  /// **'ADVANCE CREDIT'**
  String get advanceCredit;

  /// No description provided for @hideAmounts.
  ///
  /// In en, this message translates to:
  /// **'Hide amounts'**
  String get hideAmounts;

  /// No description provided for @showAmounts.
  ///
  /// In en, this message translates to:
  /// **'Show amounts'**
  String get showAmounts;

  /// No description provided for @pendingBalances.
  ///
  /// In en, this message translates to:
  /// **'Pending Balances'**
  String get pendingBalances;

  /// No description provided for @noPendingBalances.
  ///
  /// In en, this message translates to:
  /// **'All settled up'**
  String get noPendingBalances;

  /// No description provided for @noPendingBalancesHint.
  ///
  /// In en, this message translates to:
  /// **'No members have remaining balances right now.'**
  String get noPendingBalancesHint;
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
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
