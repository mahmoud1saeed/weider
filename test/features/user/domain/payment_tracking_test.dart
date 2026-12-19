import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:weider/core/constants/adapter_keys.dart';
import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/sync/domain/models/sync_payload.dart';
import 'package:weider/features/user/data/models/payment_entry/payment_entry.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/services/payment_totals.dart';
import 'package:weider/features/user/domain/services/payment_tracking_service.dart';

UserModel _makeUser({
  required String id,
  required List<SubscriptionModel> subscriptions,
  DateTime? updatedAt,
  int version = 0,
  bool isDeleted = false,
}) {
  final start = DateTime.utc(2026, 1, 1);
  return UserModel(
    id: id,
    name: 'Member $id',
    startDate: start,
    phone: '01000000000',
    intervalTime: Intervals.month,
    price: 300,
    subscriptions: subscriptions,
    createdAt: start,
    updatedAt: updatedAt ?? start,
    version: version,
    isDeleted: isDeleted,
  );
}

void main() {
  final startDate = DateTime.utc(2026, 1, 1);

  group('SubscriptionModel computed payment state', () {
    test('legacy subscription with null payments counts as fully paid', () {
      final legacy = SubscriptionModel(
        startDate: startDate,
        intervalMonths: Intervals.month,
        price: 300,
      );

      expect(legacy.payments, isNull);
      expect(legacy.paymentDueDate, isNull);
      expect(legacy.amountPaid, 300);
      expect(legacy.remainingAmount, 0);
      expect(legacy.advanceBalance, 0);
      expect(legacy.paymentStatus, PaymentStatus.paid);
    });

    test('handles full, partial, unpaid, zero-price, and overpaid states', () {
      final full = PaymentTrackingService.markFullPayment(
        startDate: startDate,
        intervalMonths: Intervals.month,
        price: 300,
        paidAt: DateTime(2026, 1, 2, 10),
        paymentId: 'p-full',
      );
      expect(full.paymentStatus, PaymentStatus.paid);
      expect(full.amountPaid, 300);
      expect(full.remainingAmount, 0);
      expect(full.advanceBalance, 0);
      expect(full.payments!.single.paidAt.isUtc, isTrue);

      final partial = PaymentTrackingService.markPartialPayment(
        startDate: startDate,
        intervalMonths: Intervals.threeMonth,
        price: 900,
        paidAmount: 400,
        paymentId: 'p-part',
      );
      expect(partial.paymentDueDate, isNull);
      expect(partial.paymentStatus, PaymentStatus.partial);
      expect(partial.amountPaid, 400);
      expect(partial.remainingAmount, 500);
      expect(partial.advanceBalance, 0);

      final unpaid = PaymentTrackingService.markDeferredPayment(
        startDate: startDate,
        intervalMonths: Intervals.month,
        price: 300,
      );
      expect(unpaid.paymentDueDate, isNull);
      expect(unpaid.payments, isEmpty);
      expect(unpaid.paymentStatus, PaymentStatus.unpaid);
      expect(unpaid.amountPaid, 0);
      expect(unpaid.remainingAmount, 300);
      expect(unpaid.advanceBalance, 0);

      final free = PaymentTrackingService.markDeferredPayment(
        startDate: startDate,
        intervalMonths: Intervals.month,
        price: 0,
      );
      expect(free.paymentStatus, PaymentStatus.paid);
      expect(free.remainingAmount, 0);

      final overpaid = PaymentTrackingService.createSubscription(
        startDate: startDate,
        intervalMonths: Intervals.month,
        price: 300,
        paidAmount: 450,
        paymentId: 'p-over',
      );
      expect(overpaid.paymentStatus, PaymentStatus.paid);
      expect(overpaid.amountPaid, 450);
      expect(overpaid.remainingAmount, 0);
      expect(overpaid.advanceBalance, 150);
    });
  });

  group('PaymentTrackingService installments & user updates', () {
    test('adds multiple installments and clears due date once settled', () {
      final dueDate = DateTime.utc(2026, 1, 15);
      var sub = PaymentTrackingService.markDeferredPayment(
        startDate: startDate,
        intervalMonths: Intervals.month,
        price: 500,
        paymentDueDate: dueDate,
      );

      sub = PaymentTrackingService.addPaymentToSubscription(
        subscription: sub,
        amount: 200,
        paidAt: DateTime(2026, 1, 3, 12),
        note: 'First installment',
        paymentId: 'inst-1',
      );
      expect(sub.paymentStatus, PaymentStatus.partial);
      expect(sub.amountPaid, 200);
      expect(sub.remainingAmount, 300);
      expect(sub.paymentDueDate, dueDate);
      expect(sub.payments!.single.paidAt.isUtc, isTrue);

      sub = PaymentTrackingService.addPaymentToSubscription(
        subscription: sub,
        amount: 300,
        paidAt: DateTime.utc(2026, 1, 10, 9),
        note: 'Final settlement',
        paymentId: 'inst-2',
      );
      expect(sub.paymentStatus, PaymentStatus.paid);
      expect(sub.amountPaid, 500);
      expect(sub.remainingAmount, 0);
      expect(sub.paymentDueDate, isNull);
      expect(sub.payments, hasLength(2));

      sub = PaymentTrackingService.addPaymentToSubscription(
        subscription: sub,
        amount: 100,
        paidAt: DateTime.utc(2026, 1, 12, 9),
        note: 'Advance credit',
        paymentId: 'inst-3',
      );
      expect(sub.paymentStatus, PaymentStatus.paid);
      expect(sub.amountPaid, 600);
      expect(sub.advanceBalance, 100);
    });

    test('adding installment to legacy subscription preserves prior price', () {
      final legacy = SubscriptionModel(
        startDate: startDate,
        intervalMonths: Intervals.month,
        price: 300,
      );
      final updated = PaymentTrackingService.addPaymentToSubscription(
        subscription: legacy,
        amount: 75,
        paidAt: DateTime.utc(2026, 1, 20),
        paymentId: 'adv-1',
      );

      expect(updated.paymentStatus, PaymentStatus.paid);
      expect(updated.amountPaid, 375);
      expect(updated.advanceBalance, 75);
      expect(updated.payments, hasLength(2));
    });

    test('addPaymentToUser stamps UTC updatedAt and increments version', () {
      final initialSub = PaymentTrackingService.markPartialPayment(
        startDate: startDate,
        intervalMonths: Intervals.month,
        price: 300,
        paidAmount: 100,
        paymentId: 'p1',
      );
      final user = _makeUser(
        id: 'u1',
        subscriptions: [initialSub],
        updatedAt: DateTime.utc(2026, 1, 1),
        version: 2,
      );
      final stamp = DateTime(2026, 1, 5, 14, 30);

      final updated = PaymentTrackingService.addPaymentToUser(
        user: user,
        subscriptionIndex: 0,
        amount: 200,
        paidAt: stamp,
        now: stamp,
        paymentId: 'p2',
      );

      expect(updated.version, 3);
      expect(updated.updatedAt, stamp.toUtc());
      expect(updated.updatedAt!.isUtc, isTrue);
      expect(updated.subscriptions!.single.paymentStatus, PaymentStatus.paid);
      expect(updated.subscriptions!.single.amountPaid, 300);
    });

    test('validates amounts while keeping paymentDueDate optional', () {
      expect(
        () => PaymentTrackingService.createSubscription(
          startDate: startDate,
          intervalMonths: Intervals.month,
          price: -10,
        ),
        throwsArgumentError,
      );
      expect(
        () => PaymentTrackingService.createSubscription(
          startDate: startDate,
          intervalMonths: Intervals.month,
          price: 100,
          paidAmount: -5,
        ),
        throwsArgumentError,
      );
      final unpaid = PaymentTrackingService.markDeferredPayment(
        startDate: startDate,
        intervalMonths: Intervals.month,
        price: 100,
      );
      expect(
        () => PaymentTrackingService.addPaymentToSubscription(
          subscription: unpaid,
          amount: 0,
        ),
        throwsArgumentError,
      );
    });
  });

  group('Sync JSON round-trip', () {
    test(
      'preserves legacy null, deferred empty list, installments, due date',
      () {
        final legacyJson = <String, dynamic>{
          'startDate': startDate.toIso8601String(),
          'intervalMonths': 1,
          'price': 250,
        };
        final legacyFromJson = SubscriptionModel.fromJson(legacyJson);
        expect(legacyFromJson.payments, isNull);
        expect(legacyFromJson.paymentDueDate, isNull);
        expect(legacyFromJson.paymentStatus, PaymentStatus.paid);
        expect(legacyFromJson.amountPaid, 250);

        final subWithInstallments = SubscriptionModel(
          startDate: startDate,
          intervalMonths: Intervals.threeMonth,
          price: 900,
          payments: [
            PaymentEntry(
              id: 'e1',
              amount: 300,
              paidAt: DateTime(2026, 1, 2, 8, 15),
              note: 'Deposit',
            ),
            PaymentEntry(
              id: 'e2',
              amount: 200,
              paidAt: DateTime.utc(2026, 1, 10, 12, 0),
            ),
          ],
          paymentDueDate: DateTime(2026, 2, 1, 18),
        );
        final deferredSub = PaymentTrackingService.markDeferredPayment(
          startDate: DateTime.utc(2026, 2, 1),
          intervalMonths: Intervals.month,
          price: 300,
        );
        final user = _makeUser(
          id: 'sync-1',
          subscriptions: [legacyFromJson, subWithInstallments, deferredSub],
        );

        final payload = SyncPayload.fromUsers(
          deviceId: 'device-a',
          users: [user],
          exportedAt: DateTime.utc(2026, 2, 2),
        );
        final decoded = SyncPayload.fromJsonString(payload.toJsonString());
        final syncedSubs = decoded.users.single.subscriptions!;

        expect(syncedSubs[0].payments, isNull);
        expect(syncedSubs[0].paymentStatus, PaymentStatus.paid);

        expect(syncedSubs[1].payments, hasLength(2));
        expect(syncedSubs[1].payments![0].note, 'Deposit');
        expect(syncedSubs[1].payments![0].paidAt.isUtc, isTrue);
        expect(syncedSubs[1].paymentDueDate!.isUtc, isTrue);
        expect(syncedSubs[1].amountPaid, 500);
        expect(syncedSubs[1].remainingAmount, 400);
        expect(syncedSubs[1].paymentStatus, PaymentStatus.partial);

        expect(syncedSubs[2].payments, isEmpty);
        expect(syncedSubs[2].paymentDueDate, isNull);
        expect(syncedSubs[2].paymentStatus, PaymentStatus.unpaid);
      },
    );
  });

  group('PaymentTotals aggregation', () {
    test(
      'computes collected, pending, advance and skips soft-deleted users',
      () {
        final legacyPaid = SubscriptionModel(
          startDate: startDate,
          intervalMonths: Intervals.month,
          price: 300,
        );
        final partial = PaymentTrackingService.markPartialPayment(
          startDate: startDate,
          intervalMonths: Intervals.month,
          price: 400,
          paidAmount: 150,
          paymentId: 't1',
        );
        final unpaid = PaymentTrackingService.markDeferredPayment(
          startDate: startDate,
          intervalMonths: Intervals.month,
          price: 250,
        );
        final overpaid = PaymentTrackingService.createSubscription(
          startDate: startDate,
          intervalMonths: Intervals.month,
          price: 200,
          paidAmount: 260,
          paymentId: 't2',
        );
        final deletedUserUnpaid = PaymentTrackingService.markDeferredPayment(
          startDate: startDate,
          intervalMonths: Intervals.month,
          price: 1000,
        );

        final totals = PaymentTrackingService.computeTotalsForUsers([
          _makeUser(id: 'a', subscriptions: [legacyPaid, partial]),
          _makeUser(id: 'b', subscriptions: [unpaid, overpaid]),
          _makeUser(
            id: 'c',
            subscriptions: [deletedUserUnpaid],
            isDeleted: true,
          ),
        ]);

        expect(
          totals,
          const PaymentTotals(
            totalCollected: 710,
            totalPending: 500,
            totalAdvance: 60,
            partialCount: 1,
            unpaidCount: 1,
          ),
        );
      },
    );
  });

  group('Hive adapter round-trip', () {
    late Directory tempDir;

    setUp(() {
      tempDir = Directory.systemTemp.createTempSync('weider_payment_hive_');
      Hive.init(tempDir.path);
      if (!Hive.isAdapterRegistered(AdapterKeys.intervals)) {
        Hive.registerAdapter<Intervals>(IntervalsAdapter());
      }
      if (!Hive.isAdapterRegistered(AdapterKeys.subscription)) {
        Hive.registerAdapter<SubscriptionModel>(SubscriptionModelAdapter());
      }
      if (!Hive.isAdapterRegistered(AdapterKeys.paymentEntry)) {
        Hive.registerAdapter<PaymentEntry>(PaymentEntryAdapter());
      }
    });

    tearDown(() async {
      await Hive.close();
      if (tempDir.existsSync()) {
        tempDir.deleteSync(recursive: true);
      }
    });

    test(
      'persists and reads SubscriptionModel with PaymentEntry list',
      () async {
        final box = await Hive.openBox<SubscriptionModel>('subs_test');
        final sub = SubscriptionModel(
          startDate: startDate,
          intervalMonths: Intervals.month,
          price: 300,
          payments: [
            PaymentEntry.create(
              id: 'hive-p1',
              amount: 120,
              paidAt: DateTime.utc(2026, 1, 4),
              note: 'Cash',
            ),
          ],
          paymentDueDate: DateTime.utc(2026, 1, 20),
        );

        await box.put('s1', sub);
        await box.close();

        final reopened = await Hive.openBox<SubscriptionModel>('subs_test');
        final loaded = reopened.get('s1')!;
        expect(loaded.amountPaid, 120);
        expect(loaded.remainingAmount, 180);
        expect(loaded.paymentStatus, PaymentStatus.partial);
        expect(loaded.paymentDueDate, DateTime.utc(2026, 1, 20));
        expect(loaded.payments!.single.note, 'Cash');
      },
    );

    test(
      'reads legacy 3-field SubscriptionModel binary record as paid',
      () async {
        Hive.registerAdapter<_LegacySubscription>(
          _LegacySubscriptionAdapter(),
          override: true,
        );
        final writeBox = await Hive.openBox<_LegacySubscription>('legacy_box');
        await writeBox.put(
          'old',
          _LegacySubscription(
            startDate: startDate,
            intervalMonths: Intervals.month,
            price: 350,
          ),
        );
        await writeBox.close();

        Hive.registerAdapter<SubscriptionModel>(
          SubscriptionModelAdapter(),
          override: true,
        );
        final readBox = await Hive.openBox<SubscriptionModel>('legacy_box');
        final loaded = readBox.get('old')!;
        expect(loaded.startDate, startDate);
        expect(loaded.intervalMonths, Intervals.month);
        expect(loaded.price, 350);
        expect(loaded.payments, isNull);
        expect(loaded.paymentDueDate, isNull);
        expect(loaded.amountPaid, 350);
        expect(loaded.paymentStatus, PaymentStatus.paid);
      },
    );
  });
}

class _LegacySubscription {
  final DateTime startDate;
  final Intervals intervalMonths;
  final double price;

  _LegacySubscription({
    required this.startDate,
    required this.intervalMonths,
    required this.price,
  });
}

class _LegacySubscriptionAdapter extends TypeAdapter<_LegacySubscription> {
  @override
  final int typeId = AdapterKeys.subscription;

  @override
  _LegacySubscription read(BinaryReader reader) => throw UnimplementedError();

  @override
  void write(BinaryWriter writer, _LegacySubscription obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.startDate)
      ..writeByte(1)
      ..write(obj.intervalMonths)
      ..writeByte(2)
      ..write(obj.price);
  }
}
