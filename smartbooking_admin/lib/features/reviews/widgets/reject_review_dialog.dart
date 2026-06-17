import 'package:flutter/material.dart';

Future<String?> showRejectReviewDialog({
  required BuildContext context,
  required String userName,
  required String serviceName,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _RejectReviewDialog(
      userName: userName,
      serviceName: serviceName,
    ),
  );
}

class _RejectReviewDialog extends StatefulWidget {
  const _RejectReviewDialog({
    required this.userName,
    required this.serviceName,
  });

  final String userName;
  final String serviceName;

  @override
  State<_RejectReviewDialog> createState() => _RejectReviewDialogState();
}

class _RejectReviewDialogState extends State<_RejectReviewDialog> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reject review'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Reject review from ${widget.userName} for ${widget.serviceName}?',
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                hintText: 'Explain why this review was rejected...',
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_reasonController.text),
          style: FilledButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
          child: const Text('Reject'),
        ),
      ],
    );
  }
}
