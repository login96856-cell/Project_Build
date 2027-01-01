import 'package:flutter/material.dart';

Future<void> showAppMessageDialog(
  BuildContext context, {
  required String title,
  required String message,
}) async {
  if (!context.mounted) return;
  await showDialog<void>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(),
          child: const Text('OK'),
        ),
      ],
    ),
  );
}

Future<void> showAppErrorDialog(BuildContext context, String message) =>
    showAppMessageDialog(context, title: 'Error', message: message);

Future<void> showAppUnavailableDialog(BuildContext context, String message) =>
    showAppMessageDialog(context, title: 'Unavailable', message: message);
