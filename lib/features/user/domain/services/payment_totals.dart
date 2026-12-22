import 'package:equatable/equatable.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';

/// Aggregated cash-flow totals across subscriptions.
class PaymentTotals extends Equatable {
  final double totalCollected;
  final double totalPending;
  final double totalAdvance;
  final int partialCount;
  final int unpaidCount;

  const PaymentTotals({
    required this.totalCollected,
    required this.totalPending,
    this.totalAdvance = 0.0,
    this.partialCount = 0,
    this.unpaidCount = 0,
  });

  static const PaymentTotals zero = PaymentTotals(
    totalCollected: 0.0,
    totalPending: 0.0,
  );

  /// Aggregates collected, pending receivables, and advance balance.
  factory PaymentTotals.fromSubscriptions(
    Iterable<SubscriptionModel> subscriptions,
  ) {
    var collected = 0.0;
    var pending = 0.0;
    var advance = 0.0;
    var partialCount = 0;
    var unpaidCount = 0;

    for (final s in subscriptions) {
      collected += s.amountPaid;
      pending += s.remainingAmount;
      advance += s.advanceBalance;
      switch (s.paymentStatus) {
        case PaymentStatus.partial:
          partialCount++;
        case PaymentStatus.unpaid:
          unpaidCount++;
        case PaymentStatus.paid:
          break;
      }
    }
    return PaymentTotals(
      totalCollected: collected,
      totalPending: pending,
      totalAdvance: advance,
      partialCount: partialCount,
      unpaidCount: unpaidCount,
    );
  }

  /// Aggregates payment totals across non-deleted users' subscriptions.
  factory PaymentTotals.fromUsers(Iterable<UserModel> users) {
    final subs = <SubscriptionModel>[
      for (final user in users)
        if (!user.isDeleted && user.subscriptions != null)
          ...user.subscriptions!,
    ];
    return PaymentTotals.fromSubscriptions(subs);
  }

  @override
  List<Object?> get props => [
    totalCollected,
    totalPending,
    totalAdvance,
    partialCount,
    unpaidCount,
  ];
}
