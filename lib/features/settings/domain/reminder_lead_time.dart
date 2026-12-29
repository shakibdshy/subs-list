/// Label for a reminder lead time. [compact] drops the trailing "renewal"
/// where the card's own label already says so: "3 days before".
String reminderLeadTimeLabel(int days, {bool compact = false}) {
  if (days == 0) return 'On the renewal day';
  final noun = compact ? '' : ' renewal';
  return days == 1 ? '1 day before$noun' : '$days days before$noun';
}
