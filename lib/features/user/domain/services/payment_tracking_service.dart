import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/user/data/models/payment_entry/payment_entry.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/services/payment_totals.dart';

/// Pure domain helpers for flexible subscription payment tracking.
class PaymentTrackingService {
  const PaymentTrackingService._();

  /// Builds a subscription for full, partial, or deferred payment.
  ///
  /// Defaults to paid in full when [paidAmount] is omitted.
  /// [paymentDueDate] is always strictly optional.
  static SubscriptionModel createSubscription({
    required DateTime startDate,
    required Intervals intervalMonths,
    required double price,
    double? paidAmount,
    DateTime? paymentDueDate,
    DateTime? paidAt,
    String? note,
    String? paymentId,
  }) {
    if (price < 0) {
      throw ArgumentError.value(price, 'price', 'Must not be negative.');
    }
    final initialPaid = paidAmount ?? price;
    if (initialPaid < 0) {
      throw ArgumentError.value(
        paidAmount,
        'paidAmount',
        'Must not be negative.',
      );
    }

    final payments = initialPaid == 0
        ? const <PaymentEntry>[]
        : List<PaymentEntry>.unmodifiable([
            PaymentEntry.create(
              id: paymentId,
              amount: initialPaid,
              paidAt: (paidAt ?? DateTime.now()).toUtc(),
              note: note,
            ),
          ]);

    return SubscriptionModel(
      startDate: startDate,
      intervalMonths: intervalMonths,
      price: price,
      payments: payments,
      paymentDueDate: paymentDueDate?.toUtc(),
    );
  }

  /// Creates a subscription marked as fully paid at [price].
  static SubscriptionModel markFullPayment({
    required DateTime startDate,
    required Intervals intervalMonths,
    required double price,
    DateTime? paidAt,
    String? note,
    String? paymentId,
  }) => createSubscription(
    startDate: startDate,
    intervalMonths: intervalMonths,
    price: price,
    paidAmount: price,
    paidAt: paidAt,
    note: note,
    paymentId: paymentId,
  );

  /// Creates a partially paid subscription with an optional [paymentDueDate].
  static SubscriptionModel markPartialPayment({
    required DateTime startDate,
    required Intervals intervalMonths,
    required double price,
    required double paidAmount,
    DateTime? paymentDueDate,
    DateTime? paidAt,
    String? note,
    String? paymentId,
  }) => createSubscription(
    startDate: startDate,
    intervalMonths: intervalMonths,
    price: price,
    paidAmount: paidAmount,
    paymentDueDate: paymentDueDate,
    paidAt: paidAt,
    note: note,
    paymentId: paymentId,
  );

  /// Creates an unpaid/deferred subscription with an optional [paymentDueDate].
  static SubscriptionModel markDeferredPayment({
    required DateTime startDate,
    required Intervals intervalMonths,
    required double price,
    DateTime? paymentDueDate,
  }) => createSubscription(
    startDate: startDate,
    intervalMonths: intervalMonths,
    price: price,
    paidAmount: 0,
    paymentDueDate: paymentDueDate,
  );

  /// Appends a UTC-stamped installment, preserving legacy `price` if needed.
  static SubscriptionModel addPaymentToSubscription({
    required SubscriptionModel subscription,
    required double amount,
    DateTime? paidAt,
    String? note,
    String? paymentId,
    DateTime? paymentDueDate,
    bool clearDueDateWhenPaid = true,
  }) {
    if (amount <= 0) {
      throw ArgumentError.value(amount, 'amount', 'Must be greater than zero.');
    }

    final existing = subscription.payments;
    final nextEntries = <PaymentEntry>[
      if (existing != null)
        ...existing
      else if (subscription.price > 0)
        PaymentEntry.create(
          id: 'legacy-${subscription.startDate.toUtc().microsecondsSinceEpoch}',
          amount: subscription.price,
          paidAt: subscription.startDate.toUtc(),
          note: 'legacy',
        ),
      PaymentEntry.create(
        id: paymentId,
        amount: amount,
        paidAt: (paidAt ?? DateTime.now()).toUtc(),
        note: note,
      ),
    ];

    final updated = subscription.copyWith(
      payments: nextEntries,
      paymentDueDate: paymentDueDate?.toUtc(),
    );

    if (clearDueDateWhenPaid &&
        paymentDueDate == null &&
        updated.paymentStatus == PaymentStatus.paid) {
      return updated.copyWith(clearPaymentDueDate: true);
    }
    return updated;
  }

  /// Appends a payment to [user.subscriptions] at [subscriptionIndex],
  /// stamping UTC `updatedAt` and incrementing `version` for Nearby Sync.
  static UserModel addPaymentToUser({
    required UserModel user,
    required int subscriptionIndex,
    required double amount,
    DateTime? paidAt,
    String? note,
    String? paymentId,
    DateTime? paymentDueDate,
    DateTime? now,
    bool clearDueDateWhenPaid = true,
  }) {
    final currentSubs = user.subscriptions ?? const <SubscriptionModel>[];
    RangeError.checkValidIndex(
      subscriptionIndex,
      currentSubs,
      'subscriptionIndex',
    );
    final updatedSubs = List<SubscriptionModel>.from(currentSubs);
    updatedSubs[subscriptionIndex] = addPaymentToSubscription(
      subscription: updatedSubs[subscriptionIndex],
      amount: amount,
      paidAt: paidAt,
      note: note,
      paymentId: paymentId,
      paymentDueDate: paymentDueDate,
      clearDueDateWhenPaid: clearDueDateWhenPaid,
    );
    return user.copyWith(
      subscriptions: updatedSubs,
      updatedAt: (now ?? DateTime.now()).toUtc(),
      version: user.version + 1,
    );
  }

  /// Computes total collected, pending receivables, and advance balance.
  static PaymentTotals computeTotals(
    Iterable<SubscriptionModel> subscriptions,
  ) => PaymentTotals.fromSubscriptions(subscriptions);

  /// Aggregates payment totals across non-deleted users' subscriptions.
  static PaymentTotals computeTotalsForUsers(Iterable<UserModel> users) =>
      PaymentTotals.fromUsers(users);
}
