// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Weider';

  @override
  String get commandCenter => 'Command Center';

  @override
  String get aboutApp => 'About the app';

  @override
  String get aboutAppDescription =>
      'This app is designed to simplify the management of the gym and track subscriptions for trainees while making their contact details easily accessible.';

  @override
  String get developerSignature => 'Signature';

  @override
  String get phoneNumberLabel => 'Phone Number';

  @override
  String get save => 'Save';

  @override
  String get registerNewAthlete => 'Register New Athlete';

  @override
  String get remove => 'Delete Member';

  @override
  String get cancel => 'Cancel';

  @override
  String get removeUser => 'Delete Member Account';

  @override
  String removeUserConfirmation(Object name) {
    return 'Do you want to remove $name?,  This will permanently delete their membership history and data';
  }

  @override
  String get allMembers => 'All Members';

  @override
  String get searchByName => 'Search by name';

  @override
  String get searchHint => 'like /\'mahmo/\'';

  @override
  String get attentionRequired => 'Attention Required';

  @override
  String get expiringToday => 'Expiring Today';

  @override
  String get expiring3Days => 'Expiring 3 Days';

  @override
  String get expiring7Days => 'Expiring 7 Days';

  @override
  String get totalMembers => 'TOTAL MEMBERS';

  @override
  String get active => 'ACTIVE';

  @override
  String get expiredLabel => 'EXPIRED';

  @override
  String get attentionRequiredSummary => 'Attention required';

  @override
  String get monthlyRevenue => 'MONTHLY REVENUE';

  @override
  String estimatedFor(Object month) {
    return 'Estimated for $month';
  }

  @override
  String get subscriptionHistory => 'Subscription History';

  @override
  String get activePlan => 'Active Plan';

  @override
  String get planType => 'Type';

  @override
  String get price => 'Price';

  @override
  String get duration => 'Duration';

  @override
  String get contactInfo => 'Contact Info';

  @override
  String get personalDetails => 'Personal Details';

  @override
  String get fullName => 'FULL NAME';

  @override
  String get phoneNumberInput => 'PHONE NUMBER';

  @override
  String get subscriptionPlan => 'Subscription Plan';

  @override
  String get startDate => 'START DATE';

  @override
  String get subscriptionInterval => 'SUBSCRIPTION INTERVAL';

  @override
  String get internalRemarks => 'INTERNAL REMARKS';

  @override
  String get administrativeNotes => 'Administrative Notes';

  @override
  String get addNotes => 'ADD NOTES';

  @override
  String get removeNotes => 'REMOVE NOTES';

  @override
  String get notes => 'notes';

  @override
  String get administrativeNotesSection => 'Administrative Notes';

  @override
  String get all => 'All';

  @override
  String get activeStatus => 'Active';

  @override
  String get inactiveStatus => 'In-Active';

  @override
  String get day => 'Day';

  @override
  String get days => 'Days';

  @override
  String get remaining => 'Remaining';

  @override
  String get expired => 'Expired';

  @override
  String get renew => 'Renew';

  @override
  String get confirmRenewal => 'Confirm Renewal';

  @override
  String get cancelAndReturn => 'CANCEL AND RETURN';

  @override
  String get pageNotFound => 'Page not found';

  @override
  String get chooseZipFile => 'Choose ZIP file';

  @override
  String get usersDataShareTitle => 'Users Data';

  @override
  String get subscriptionExpiredTitle => 'Subscription Expired';

  @override
  String subscriptionExpiredBody(Object name) {
    return '$name\'s subscription has expired.';
  }

  @override
  String get subscriptionReminderTitle => 'Subscription Reminder';

  @override
  String subscriptionReminderBody(Object days, Object name) {
    return '$name\'s subscription will expire in $days days.';
  }

  @override
  String get camera => 'Camera';

  @override
  String get gallery => 'Gallery';

  @override
  String get newExpiryDate => 'New Expiry Date';

  @override
  String get intervalPlan => 'Interval plan';

  @override
  String whatsappMessage(Object name) {
    return 'Hi $name, your subscription will expire soon, and I just remembered you.';
  }

  @override
  String get nameRequiredValidation => 'Please enter the user\'s name.';

  @override
  String get nameSymbolsValidation =>
      'Please enter a user name without symbols.';

  @override
  String get phoneNumberValidation => 'Please enter a valid phone number.';

  @override
  String get startDateRequiredValidation =>
      'Please enter the subscription start date.';

  @override
  String get subscriptionPlanHint => '2026-05-22';

  @override
  String get uploadPhoto => 'Upload Photo';

  @override
  String get updateImage => 'Update Image';

  @override
  String get imageSelectionHint => 'Recommended: Square JPG or PNG, max 5MB';

  @override
  String get oneMonthPlan => '1 month';

  @override
  String get threeMonthPlan => '3 months';

  @override
  String get sixMonthPlan => '6 months';

  @override
  String get twelveMonthPlan => '12 months';

  @override
  String get daysLeft => 'Days Left';

  @override
  String get exportedSuccessfully => 'Users Exported Successfully';

  @override
  String get importedFailed => 'Failed to import users, please try again';

  @override
  String get importedSuccessfully => 'Imported User Successfully';

  @override
  String get importedCancel => 'No File Selected to import from';

  @override
  String get exportedCancel => 'Export file operation was cancelled';

  @override
  String get importing => 'Importing...';

  @override
  String get extractBackup => 'Extracting backup...\nPlease wait';

  @override
  String get noMembersYet => 'No members yet';

  @override
  String get noMembersHint => 'Tap + to register your first athlete.';

  @override
  String get noMatchingMembers => 'No matching members';

  @override
  String get clearFilters => 'Clear filters';

  @override
  String get dailySummaryTitle => 'Daily Membership Summary';

  @override
  String dailySummaryBody(int expiringCount, int expiredCount) {
    return '$expiringCount expiring soon, $expiredCount expired.';
  }

  @override
  String get reminderSettings => 'Reminder Settings';

  @override
  String get reminderTime => 'Reminder Time';

  @override
  String get dailySummaryReminder => 'Daily Summary Reminder';

  @override
  String get dailySummarySubtitle =>
      'Notify daily when members are expiring soon or expired';

  @override
  String get reminderUpdated => 'Reminder settings updated';

  @override
  String get nearbySync => 'Nearby Sync';

  @override
  String get nearbySyncSubtitle =>
      'Sync members and photos directly with another nearby Android device offline.';

  @override
  String get waitForNearbyDevice => 'Wait for Nearby Device';

  @override
  String get waitForNearbyDeviceDesc =>
      'Make this device visible so another device can connect';

  @override
  String get searchForNearbyDevice => 'Search for Nearby Device';

  @override
  String get searchForNearbyDeviceDesc =>
      'Scan for a waiting device nearby to start two-way sync';

  @override
  String get requestingPermissions => 'Requesting permissions...';

  @override
  String get waitingForConnection => 'Waiting for a nearby device...';

  @override
  String get searchingNearbyDevices => 'Searching for nearby devices...';

  @override
  String get discoveredDevices => 'Discovered Devices';

  @override
  String get noDevicesFoundYet =>
      'No devices found yet. Keep both devices close with Bluetooth & Wi-Fi enabled.';

  @override
  String connectingToDevice(String deviceName) {
    return 'Connecting to $deviceName...';
  }

  @override
  String get verifyConnectionPin => 'Verify Connection PIN';

  @override
  String verifyConnectionPinDesc(String deviceName) {
    return 'Confirm this 4-digit PIN matches the code shown on $deviceName:';
  }

  @override
  String get accept => 'Accept';

  @override
  String get reject => 'Reject';

  @override
  String get syncingData => 'Syncing data...';

  @override
  String get syncStepSendingData => 'Sending member records...';

  @override
  String get syncStepMerging => 'Merging member updates...';

  @override
  String syncStepTransferringImages(int received, int total) {
    return 'Transferring photos ($received/$total)...';
  }

  @override
  String get syncStepCompleting => 'Finalizing sync...';

  @override
  String get syncCompletedTitle => 'Sync Complete';

  @override
  String get syncAddedCount => 'Added';

  @override
  String get syncUpdatedCount => 'Updated';

  @override
  String get syncDeletedCount => 'Deleted';

  @override
  String get syncImagesCount => 'Photos';

  @override
  String get syncRetry => 'Retry';

  @override
  String get syncDone => 'Done';

  @override
  String get stopWaiting => 'Stop';

  @override
  String get syncPermissionDenied =>
      'Bluetooth and nearby Wi-Fi permissions are required for Nearby Sync.';

  @override
  String get syncUnsupportedPlatform =>
      'Nearby Sync is currently supported on Android devices only.';

  @override
  String syncFailedMessage(String error) {
    return 'Sync failed: $error';
  }

  @override
  String get paymentModeLabel => 'PAYMENT MODE';

  @override
  String get paymentFull => 'Full';

  @override
  String get paymentPartialAdvance => 'Partial / Advance';

  @override
  String get paymentDeferred => 'Deferred';

  @override
  String get amountPaid => 'Amount Paid';

  @override
  String get amountPaidHint => 'Enter paid amount';

  @override
  String get amountPaidValidation => 'Enter a valid amount (0 or more).';

  @override
  String get dueDateOptional => 'Due Date (Optional)';

  @override
  String dueDateLabel(String date) {
    return 'Due: $date';
  }

  @override
  String remainingBalanceBadge(String amount) {
    return 'Remaining: $amount';
  }

  @override
  String advanceCreditBadge(String amount) {
    return 'Credit: $amount';
  }

  @override
  String get recordPayment => 'Record Payment';

  @override
  String payRemaining(String amount) {
    return 'Pay Remaining ($amount)';
  }

  @override
  String get paymentAmount => 'Payment Amount';

  @override
  String get paymentAmountValidation => 'Enter an amount greater than 0.';

  @override
  String get paymentNoteOptional => 'Note (Optional)';

  @override
  String get paymentHistory => 'Payment History';

  @override
  String get pendingReceivables => 'PENDING RECEIVABLES';

  @override
  String get pendingPaymentFilter => 'Pending Payment';

  @override
  String pendingMembersCount(int count) {
    return '$count pending';
  }

  @override
  String get paidLabel => 'Paid';

  @override
  String get paymentRecorded => 'Payment recorded';

  @override
  String get notifications => 'Notifications';

  @override
  String get unread => 'Unread';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get clearAll => 'Clear all';

  @override
  String get clearNotificationsTitle => 'Clear notifications?';

  @override
  String get clearNotificationsBody =>
      'This will remove all notifications from your history.';

  @override
  String get noNotificationsYet => 'No notifications yet';

  @override
  String get noNotificationsHint =>
      'Upcoming subscription alerts will appear here when due.';

  @override
  String get noUnreadNotifications => 'You\'re all caught up';

  @override
  String get noUnreadNotificationsHint => 'All notifications have been read.';

  @override
  String get notificationDismissed => 'Notification dismissed';

  @override
  String get memberNotFound => 'This member is no longer available.';

  @override
  String get notificationTypePreExpiry => 'Reminder';

  @override
  String get notificationTypeExpiryDay => 'Expired';

  @override
  String get notificationTypeDailySummary => 'Summary';

  @override
  String get finance => 'Finance';

  @override
  String get totalCollected => 'TOTAL COLLECTED';

  @override
  String get advanceCredit => 'ADVANCE CREDIT';

  @override
  String get hideAmounts => 'Hide amounts';

  @override
  String get showAmounts => 'Show amounts';

  @override
  String get pendingBalances => 'Pending Balances';

  @override
  String get noPendingBalances => 'All settled up';

  @override
  String get noPendingBalancesHint =>
      'No members have remaining balances right now.';
}
