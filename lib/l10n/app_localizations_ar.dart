// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'Weider';

  @override
  String get commandCenter => 'مركز التحكم';

  @override
  String get aboutApp => 'عن التطبيق';

  @override
  String get aboutAppDescription =>
      'هذا التطبيق صُمم لتسهيل إدارة الجيم ومتابعة اشتراكات المتدربين وتسهيل الوصول إلى معلوماتهم.';

  @override
  String get developerSignature => 'التوقيع';

  @override
  String get phoneNumberLabel => 'رقم الهاتف';

  @override
  String get save => 'حفظ';

  @override
  String get registerNewAthlete => 'تسجيل لاعب جديد';

  @override
  String get remove => 'حذف العضو';

  @override
  String get cancel => 'إلغاء';

  @override
  String get removeUser => 'حذف حساب المشترك';

  @override
  String removeUserConfirmation(Object name) {
    return 'هل تريد إزالة $name؟ سيؤدي هذا إلي حذف  تاريخ اشتراكاتهم وبياناتهم بشكل دائم';
  }

  @override
  String get allMembers => 'جميع الأعضاء';

  @override
  String get searchByName => 'البحث بالاسم';

  @override
  String get searchHint => 'مثل /\'محم/\'';

  @override
  String get attentionRequired => 'يتطلب انتباهًا';

  @override
  String get expiringToday => 'ينتهي اليوم';

  @override
  String get expiring3Days => 'ينتهي خلال 3 أيام';

  @override
  String get expiring7Days => 'ينتهي خلال 7 أيام';

  @override
  String get totalMembers => 'إجمالي الأعضاء';

  @override
  String get active => 'نشط';

  @override
  String get expiredLabel => 'منتهي';

  @override
  String get attentionRequiredSummary => 'يتطلب انتباهًا';

  @override
  String get monthlyRevenue => 'الإيرادات الشهرية';

  @override
  String estimatedFor(Object month) {
    return 'تقدير لشهر $month';
  }

  @override
  String get subscriptionHistory => 'تاريخ الاشتراكات';

  @override
  String get activePlan => 'الخطة النشطة';

  @override
  String get planType => 'النوع';

  @override
  String get price => 'السعر';

  @override
  String get duration => 'المدة';

  @override
  String get contactInfo => 'معلومات التواصل';

  @override
  String get personalDetails => 'البيانات الشخصية';

  @override
  String get fullName => 'الاسم الكامل';

  @override
  String get phoneNumberInput => 'رقم الهاتف';

  @override
  String get subscriptionPlan => 'خطة الاشتراك';

  @override
  String get startDate => 'تاريخ البدء';

  @override
  String get subscriptionInterval => 'فترة الاشتراك';

  @override
  String get internalRemarks => 'ملاحظات داخلية';

  @override
  String get administrativeNotes => 'ملاحظات إدارية';

  @override
  String get addNotes => 'إضافة ملاحظات';

  @override
  String get removeNotes => 'إزالة الملاحظات';

  @override
  String get notes => 'ملاحظات';

  @override
  String get administrativeNotesSection => 'ملاحظات إدارية';

  @override
  String get all => 'الكل';

  @override
  String get activeStatus => 'نشط';

  @override
  String get inactiveStatus => 'غير نشط';

  @override
  String get day => 'يوم';

  @override
  String get days => 'يوم';

  @override
  String get remaining => 'متبقي';

  @override
  String get expired => 'منتهي';

  @override
  String get renew => 'تجديد';

  @override
  String get confirmRenewal => 'تأكيد التجديد';

  @override
  String get cancelAndReturn => 'إلغاء والعودة';

  @override
  String get pageNotFound => 'الصفحة غير موجودة';

  @override
  String get chooseZipFile => 'اختر ملف ZIP';

  @override
  String get usersDataShareTitle => 'بيانات المستخدمين';

  @override
  String get subscriptionExpiredTitle => 'انتهت الاشتراكات';

  @override
  String subscriptionExpiredBody(Object name) {
    return 'انتهت اشتراك $name.';
  }

  @override
  String get subscriptionReminderTitle => 'تذكير بالاشتراك';

  @override
  String subscriptionReminderBody(Object days, Object name) {
    return 'ستنتهي اشتراك $name خلال $days أيام.';
  }

  @override
  String get camera => 'الكاميرا';

  @override
  String get gallery => 'المعرض';

  @override
  String get newExpiryDate => 'تاريخ الانتهاء الجديد';

  @override
  String get intervalPlan => 'خطة الفترة';

  @override
  String whatsappMessage(Object name) {
    return 'مرحبًا $name، اشتراكك على وشك الانتهاء، وتذكرتك الآن.';
  }

  @override
  String get nameRequiredValidation => 'يرجى إدخال اسم المستخدم.';

  @override
  String get nameSymbolsValidation => 'يرجى إدخال اسم مستخدم بدون رموز.';

  @override
  String get phoneNumberValidation => 'يرجى إدخال رقم هاتف صالح.';

  @override
  String get startDateRequiredValidation => 'يرجى إدخال تاريخ بداية الاشتراك.';

  @override
  String get subscriptionPlanHint => '2026-05-22';

  @override
  String get uploadPhoto => 'رفع صورة';

  @override
  String get updateImage => 'تحديث الصورة';

  @override
  String get imageSelectionHint =>
      'مُستحسن: صورة مربعة JPG أو PNG، بحد أقصى 5 ميجابايت';

  @override
  String get oneMonthPlan => 'شهر واحد';

  @override
  String get threeMonthPlan => '3 أشهر';

  @override
  String get sixMonthPlan => '6 أشهر';

  @override
  String get twelveMonthPlan => '12 شهرًا';

  @override
  String get daysLeft => 'يوم متبقي';

  @override
  String get exportedSuccessfully => 'تم تصدير بيانات العملاء بنجاح';

  @override
  String get importedFailed =>
      'فشلت عملية استيراد العملاء ، يرجي المحاولة مرة اخري';

  @override
  String get importedSuccessfully => 'تم استيراد بيانات العملاء بنجاح';

  @override
  String get importedCancel => 'لم يتم اختيار الملف للاستيراد';

  @override
  String get exportedCancel => 'لم يتم استكمال عملية التصدير';

  @override
  String get importing => 'تصدير';

  @override
  String get extractBackup => 'استخراج الملفات...\nلحظات من فضلك';

  @override
  String get noMembersYet => 'لا يوجد أعضاء بعد';

  @override
  String get noMembersHint => 'اضغط على + لتسجيل أول متدرب.';

  @override
  String get noMatchingMembers => 'لا يوجد أعضاء مطابقون';

  @override
  String get clearFilters => 'مسح الفلاتر';

  @override
  String get dailySummaryTitle => 'ملخص الاشتراكات اليومي';

  @override
  String dailySummaryBody(int expiringCount, int expiredCount) {
    return '$expiringCount اشتراك على وشك الانتهاء، و$expiredCount منتهي.';
  }

  @override
  String get reminderSettings => 'إعدادات التذكير';

  @override
  String get reminderTime => 'وقت التذكير';

  @override
  String get dailySummaryReminder => 'تذكير الملخص اليومي';

  @override
  String get dailySummarySubtitle =>
      'إشعار يومي عند وجود اشتراكات منتهية أو قاربت على الانتهاء';

  @override
  String get reminderUpdated => 'تم تحديث إعدادات التذكير';

  @override
  String get nearbySync => 'المزامنة القريبة';

  @override
  String get nearbySyncSubtitle =>
      'مزامنة الأعضاء والصور مباشرة مع جهاز أندرويد قريب بدون إنترنت.';

  @override
  String get waitForNearbyDevice => 'انتظار جهاز قريب';

  @override
  String get waitForNearbyDeviceDesc =>
      'اجعل هذا الجهاز مرئياً ليتمكن جهاز آخر من الاتصال';

  @override
  String get searchForNearbyDevice => 'البحث عن جهاز قريب';

  @override
  String get searchForNearbyDeviceDesc =>
      'ابحث عن جهاز منتظر قريب لبدء المزامنة الثنائية';

  @override
  String get requestingPermissions => 'جاري طلب الأذونات...';

  @override
  String get waitingForConnection => 'في انتظار اتصال جهاز قريب...';

  @override
  String get searchingNearbyDevices => 'جاري البحث عن أجهزة قريبة...';

  @override
  String get discoveredDevices => 'الأجهزة المكتشفة';

  @override
  String get noDevicesFoundYet =>
      'لم يتم العثور على أجهزة بعد. أبقِ الجهازين متقاربين مع تفعيل البلوتوث والواي فاي.';

  @override
  String connectingToDevice(String deviceName) {
    return 'جاري الاتصال بـ $deviceName...';
  }

  @override
  String get verifyConnectionPin => 'تأكيد رمز الاتصال';

  @override
  String verifyConnectionPinDesc(String deviceName) {
    return 'تأكد أن الرمز المكوّن من 4 أرقام يطابق الظاهر على $deviceName:';
  }

  @override
  String get accept => 'قبول';

  @override
  String get reject => 'رفض';

  @override
  String get syncingData => 'جاري مزامنة البيانات...';

  @override
  String get syncStepSendingData => 'جاري إرسال بيانات الأعضاء...';

  @override
  String get syncStepMerging => 'جاري دمج التحديثات...';

  @override
  String syncStepTransferringImages(int received, int total) {
    return 'جاري نقل الصور ($received/$total)...';
  }

  @override
  String get syncStepCompleting => 'جاري إنهاء المزامنة...';

  @override
  String get syncCompletedTitle => 'اكتملت المزامنة';

  @override
  String get syncAddedCount => 'مضاف';

  @override
  String get syncUpdatedCount => 'محدث';

  @override
  String get syncDeletedCount => 'محذوف';

  @override
  String get syncImagesCount => 'الصور';

  @override
  String get syncRetry => 'إعادة المحاولة';

  @override
  String get syncDone => 'تم';

  @override
  String get stopWaiting => 'إيقاف';

  @override
  String get syncPermissionDenied =>
      'أذونات البلوتوث والأجهزة القريبة مطلوبة للمزامنة.';

  @override
  String get syncUnsupportedPlatform =>
      'المزامنة القريبة مدعومة حالياً على أجهزة أندرويد فقط.';

  @override
  String syncFailedMessage(String error) {
    return 'فشلت المزامنة: $error';
  }

  @override
  String get paymentModeLabel => 'طريقة الدفع';

  @override
  String get paymentFull => 'كامل';

  @override
  String get paymentPartialAdvance => 'جزئي / مقدم';

  @override
  String get paymentDeferred => 'آجل';

  @override
  String get amountPaid => 'المبلغ المدفوع';

  @override
  String get amountPaidHint => 'أدخل المبلغ المدفوع';

  @override
  String get amountPaidValidation => 'أدخل مبلغاً صحيحاً (0 أو أكثر).';

  @override
  String get dueDateOptional => 'تاريخ الاستحقاق (اختياري)';

  @override
  String dueDateLabel(String date) {
    return 'الاستحقاق: $date';
  }

  @override
  String remainingBalanceBadge(String amount) {
    return 'متبقي: $amount';
  }

  @override
  String advanceCreditBadge(String amount) {
    return 'رصيد: $amount';
  }

  @override
  String get recordPayment => 'تسجيل دفعة';

  @override
  String payRemaining(String amount) {
    return 'دفع المتبقي ($amount)';
  }

  @override
  String get paymentAmount => 'مبلغ الدفعة';

  @override
  String get paymentAmountValidation => 'أدخل مبلغاً أكبر من صفر.';

  @override
  String get paymentNoteOptional => 'ملاحظة (اختياري)';

  @override
  String get paymentHistory => 'سجل المدفوعات';

  @override
  String get pendingReceivables => 'مستحقات معلقة';

  @override
  String get pendingPaymentFilter => 'دفع معلق';

  @override
  String pendingMembersCount(int count) {
    return '$count معلق';
  }

  @override
  String get paidLabel => 'المدفوع';

  @override
  String get paymentRecorded => 'تم تسجيل الدفعة';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get unread => 'غير مقروءة';

  @override
  String get markAllRead => 'تحديد الكل كمقروء';

  @override
  String get clearAll => 'مسح الكل';

  @override
  String get clearNotificationsTitle => 'مسح الإشعارات؟';

  @override
  String get clearNotificationsBody =>
      'سيؤدي هذا إلى إزالة جميع الإشعارات من السجل.';

  @override
  String get noNotificationsYet => 'لا توجد إشعارات بعد';

  @override
  String get noNotificationsHint =>
      'ستظهر تنبيهات الاشتراكات هنا عند حلول موعدها.';

  @override
  String get noUnreadNotifications => 'لا توجد إشعارات غير مقروءة';

  @override
  String get noUnreadNotificationsHint => 'تمت قراءة جميع الإشعارات.';

  @override
  String get notificationDismissed => 'تم إزالة الإشعار';

  @override
  String get memberNotFound => 'هذا العضو لم يعد موجوداً.';

  @override
  String get notificationTypePreExpiry => 'تذكير';

  @override
  String get notificationTypeExpiryDay => 'منتهي';

  @override
  String get notificationTypeDailySummary => 'ملخص';

  @override
  String get finance => 'المالية';

  @override
  String get totalCollected => 'إجمالي المحصّل';

  @override
  String get advanceCredit => 'رصيد مقدم';

  @override
  String get hideAmounts => 'إخفاء المبالغ';

  @override
  String get showAmounts => 'إظهار المبالغ';

  @override
  String get pendingBalances => 'الأرصدة المعلقة';

  @override
  String get noPendingBalances => 'لا توجد مستحقات معلقة';

  @override
  String get noPendingBalancesHint =>
      'لا يوجد أعضاء عليهم مبالغ متبقية حالياً.';
}
