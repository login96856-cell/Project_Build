// dart, flutter, lib/widgets/video_options_sheet.dart
import 'package:flutter/material.dart';
import '../models/video.dart';
import '../services/api_service.dart';
import 'app_dialogs.dart';

void showVideoOptionsSheet(
  BuildContext context,
  VideoModel video, {
  VoidCallback? onNotInterested,
}) {
  showModalBottomSheet(
    context: context,
    backgroundColor: Theme.of(context).cardColor,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
    builder: (sheetCtx) {
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Row(
                children: [
                  Expanded(
                    child: Text(video.title, maxLines: 1, overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.not_interested),
              title: const Text('Not interested'),
              onTap: () async {
                Navigator.pop(sheetCtx);
                try {
                  await ApiService.markNotInterested(video.id);
                  onNotInterested?.call();
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('We’ll show you fewer videos like this.')),
                    );
                  }
                } catch (error) {
                  if (context.mounted) {
                    await showAppErrorDialog(
                      context,
                      'Could not update your feed: $error',
                    );
                  }
                }
              },
            ),
          ],
        ),
      );
    },
  );
}
