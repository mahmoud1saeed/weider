import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:weider/core/constants/adapter_keys.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/notifications/data/models/notification_log_model.dart';
import 'package:weider/features/user/data/models/payment_entry/payment_entry.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

enum Boxes { users }

class HiveManager {
  static const String notificationsBoxName = 'notifications_box';

  static Future<void> init() async {
    final UserModelAdapter userModelAdapter = UserModelAdapter();
    final SubscriptionModelAdapter subscriptionModelAdapter =
        SubscriptionModelAdapter();
    final PaymentEntryAdapter paymentEntryAdapter = PaymentEntryAdapter();
    final NotificationLogModelAdapter notificationLogModelAdapter =
        NotificationLogModelAdapter();
    final dir = await getApplicationDocumentsDirectory();
    await Hive.initFlutter(dir.path);

    if (!Hive.isAdapterRegistered(AdapterKeys.intervals)) {
      Hive.registerAdapter<Intervals>(IntervalsAdapter());
    }

    if (!Hive.isAdapterRegistered(userModelAdapter.typeId)) {
      Hive.registerAdapter<UserModel>(userModelAdapter);
    }

    if (!Hive.isAdapterRegistered(AdapterKeys.subscription)) {
      Hive.registerAdapter<SubscriptionModel>(subscriptionModelAdapter);
    }

    if (!Hive.isAdapterRegistered(AdapterKeys.paymentEntry)) {
      Hive.registerAdapter<PaymentEntry>(paymentEntryAdapter);
    }

    if (!Hive.isAdapterRegistered(AdapterKeys.notificationLog)) {
      Hive.registerAdapter<NotificationLogModel>(notificationLogModelAdapter);
    }
    await _openBoxes();
  }

  static Future<void> _openBoxes() async {
    if (!Hive.isBoxOpen(Boxes.users.name)) {
      await Hive.openBox<UserModel>(Boxes.users.name);
    }
    if (!Hive.isBoxOpen(notificationsBoxName)) {
      await Hive.openBox<NotificationLogModel>(notificationsBoxName);
    }
  }
}
