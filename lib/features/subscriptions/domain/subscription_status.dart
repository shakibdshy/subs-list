enum SubscriptionStatus {
  active,
  paused,
  canceled;

  static SubscriptionStatus fromName(String value) {
    return SubscriptionStatus.values.firstWhere(
      (status) => status.name == value,
    );
  }

  String get label => switch (this) {
    SubscriptionStatus.active => 'Active',
    SubscriptionStatus.paused => 'Paused',
    SubscriptionStatus.canceled => 'Canceled',
  };
}
