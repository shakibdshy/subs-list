String reminderLeadTimeLabel(int days) {
  if (days == 0) return 'On the renewal day';
  return days == 1 ? '1 day before renewal' : '$days days before renewal';
}
