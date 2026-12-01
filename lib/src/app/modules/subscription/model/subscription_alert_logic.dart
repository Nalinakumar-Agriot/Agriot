import 'package:argiot/src/app/modules/profile/model/subscription.dart';

List<String> reachedSubscriptionLimits(Subscription? subscription) {
  if (subscription == null) return const [];

  final reached = <String>[];
  if (subscriptionLimitReached(
    subscription.maxAcreSupport,
    subscription.balanceAcreLimit,
  )) {
    reached.add('land area');
  }
  if (subscriptionLimitReached(
    subscription.myLand,
    subscription.balanceLandLimit,
  )) {
    reached.add('farms');
  }
  if (subscriptionLimitReached(
    subscription.myCrop,
    subscription.balanceCropLimit,
  )) {
    reached.add('crops');
  }
  if (subscriptionLimitReached(
    subscription.myUsers,
    subscription.balanceUserLimit,
  )) {
    reached.add('staff');
  }
  return reached;
}

bool subscriptionLimitReached(String maximum, String remaining) {
  final maxText = maximum.trim().toLowerCase();
  final remainingText = remaining.trim().toLowerCase();
  if (maxText.isEmpty ||
      remainingText.isEmpty ||
      maxText == 'unlimited' ||
      remainingText == 'unlimited') {
    return false;
  }

  final limit = double.tryParse(maxText);
  final balance = double.tryParse(remainingText);
  return limit != null && limit > 0 && balance != null && balance <= 0;
}

bool expiresWithinFinalWeek(int? daysRemaining) =>
    daysRemaining != null && daysRemaining >= 0 && daysRemaining <= 7;

double finalWeekExpiryProgress(int daysRemaining) =>
    ((7 - daysRemaining) / 7).clamp(0, 1).toDouble();
