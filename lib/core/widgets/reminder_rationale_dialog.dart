import 'package:material_ui/material_ui.dart';

Future<bool> showReminderRationaleDialog(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Turn on renewal reminders?'),
      content: const Text(
        'Subs List can send a local notification before a subscription '
        'renews. You can change this anytime in Settings.',
      ),
      actions: [
        TextButton(
          key: const Key('reminder-rationale-not-now'),
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Not now'),
        ),
        FilledButton(
          key: const Key('reminder-rationale-continue'),
          onPressed: () => Navigator.of(dialogContext).pop(true),
          child: const Text('Continue'),
        ),
      ],
    ),
  );
  return confirmed == true;
}

void showReminderDeniedNotice(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Notifications are off. Reminders will appear in-app; you can turn '
        'them on in Settings.',
      ),
    ),
  );
}

void showReminderPermissionFailedNotice(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text(
        'Could not request notification permission. Try again in Settings.',
      ),
    ),
  );
}

void showInAppRemindersNotice(BuildContext context) {
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(
      content: Text('Reminders appear in-app while the app is open.'),
    ),
  );
}
