import 'package:weider/core/constants/intervals/intervals.dart';
import 'package:weider/features/user/data/models/subscription_model/subscription_model.dart';
import 'package:weider/features/user/data/models/user_model/user_model.dart';
import 'package:weider/features/user/domain/services/payment_tracking_service.dart';

/// User-selectable payment modes when creating or renewing a membership.
enum PaymentMode { full, partial, deferred }

/// Shared helpers mapping [PaymentMode] selections to [SubscriptionModel]
/// records without altering legacy data contracts.
class PaymentModeHelper {
  const PaymentModeHelper._();

  /// Returns true when the caller explicitly requested non-default payment
  /// tracking metadata (partial/deferred, custom paid amount, or due date).
  static bool needsTrackedSubscription({
    required PaymentMode mode,
    required double price,
    double? initialAmountPaid,
    DateTime? paymentDueDate,
  }) {
    if (mode != PaymentMode.full) return true;
    if (paymentDueDate != null) return true;
    if (initialAmountPaid != null && initialAmountPaid != price) return true;
    return false;
  }

  /// Resolves the initial paid amount for [mode].
  static double resolveInitialPaid({
    required PaymentMode mode,
    required double price,
    double? initialAmountPaid,
  }) => switch (mode) {
    PaymentMode.full => initialAmountPaid ?? price,
    PaymentMode.partial => initialAmountPaid ?? 0.0,
    PaymentMode.deferred => 0.0,
  };

  /// Returns a [SubscriptionModel] initialized for [mode].
  static SubscriptionModel buildSubscription({
    required DateTime startDate,
    required Intervals intervalMonths,
    required double price,
    required PaymentMode mode,
    double? initialAmountPaid,
    DateTime? paymentDueDate,
  }) {
    final resolvedPaid = resolveInitialPaid(
      mode: mode,
      price: price,
      initialAmountPaid: initialAmountPaid,
    );
    return PaymentTrackingService.createSubscription(
      startDate: startDate,
      intervalMonths: intervalMonths,
      price: price,
      paidAmount: resolvedPaid,
      paymentDueDate: paymentDueDate,
    );
  }

  /// Returns true when [sub] represents the same plan window as [user].
  static bool matchesCurrentPlan(UserModel user, SubscriptionModel sub) {
    final userInterval = user.intervalTime ?? Intervals.month;
    return sub.startDate == user.startDate &&
        sub.intervalMonths == userInterval &&
        sub.price == user.price;
  }

  /// Index of the tracked subscription corresponding to [user]'s active plan,
  /// or `null` if the active plan is legacy/untracked.
  static int? activeSubscriptionIndex(UserModel user) {
    final subs = user.subscriptions;
    if (subs == null || subs.isEmpty) return null;
    final lastIndex = subs.length - 1;
    if (matchesCurrentPlan(user, subs[lastIndex])) {
      return lastIndex;
    }
    return null;
  }

  /// Sums remaining balances across all subscriptions for [user].
  static double totalRemainingForUser(UserModel user) {
    final subs = user.subscriptions;
    if (subs == null || subs.isEmpty) return 0.0;
    var total = 0.0;
    for (final s in subs) {
      total += s.remainingAmount;
    }
    return total;
  }

  /// Sums advance credits across all subscriptions for [user].
  static double totalAdvanceForUser(UserModel user) {
    final subs = user.subscriptions;
    if (subs == null || subs.isEmpty) return 0.0;
    var total = 0.0;
    for (final s in subs) {
      total += s.advanceBalance;
    }
    return total;
  }

  /// Attaches an initial tracked subscription when creating a user with
  /// partial, deferred, advance, or due-date metadata.
  static UserModel applyInitialPayment({
    required UserModel user,
    required PaymentMode paymentMode,
    double? initialAmountPaid,
    DateTime? paymentDueDate,
  }) {
    if (!needsTrackedSubscription(
      mode: paymentMode,
      price: user.price,
      initialAmountPaid: initialAmountPaid,
      paymentDueDate: paymentDueDate,
    )) {
      return user;
    }
    final sub = buildSubscription(
      startDate: user.startDate,
      intervalMonths: user.intervalTime ?? Intervals.month,
      price: user.price,
      mode: paymentMode,
      initialAmountPaid: initialAmountPaid,
      paymentDueDate: paymentDueDate,
    );
    return user.addSubscription(sub);
  }

  /// Builds the renewed [UserModel] without losing or duplicating any already
  /// tracked active subscription. Appends a new tracked subscription when
  /// partial, deferred, advance, or due-date metadata is supplied.
  static UserModel buildRenewedUser({
    required UserModel oldUser,
    required Intervals interval,
    required DateTime renewDate,
    PaymentMode paymentMode = PaymentMode.full,
    double? initialAmountPaid,
    DateTime? paymentDueDate,
  }) {
    final newStartDate = oldUser.isActive
        ? oldUser.endDate.add(const Duration(days: 1))
        : renewDate;

    final nextSubs = List<SubscriptionModel>.from(
      oldUser.subscriptions ?? const <SubscriptionModel>[],
    );
    final alreadyTracked =
        nextSubs.isNotEmpty && matchesCurrentPlan(oldUser, nextSubs.last);
    if (!alreadyTracked) {
      nextSubs.add(oldUser.toSubscription);
    }

    if (needsTrackedSubscription(
      mode: paymentMode,
      price: oldUser.price,
      initialAmountPaid: initialAmountPaid,
      paymentDueDate: paymentDueDate,
    )) {
      nextSubs.add(
        buildSubscription(
          startDate: newStartDate,
          intervalMonths: interval,
          price: oldUser.price,
          mode: paymentMode,
          initialAmountPaid: initialAmountPaid,
          paymentDueDate: paymentDueDate,
        ),
      );
    }

    return oldUser.copyWith(
      startDate: newStartDate,
      intervalTime: interval,
      subscriptions: nextSubs,
    );
  }
}
