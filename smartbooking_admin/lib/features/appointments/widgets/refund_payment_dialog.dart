import 'package:flutter/material.dart';

Future<String?> showRefundPaymentDialog({
  required BuildContext context,
  required String customerName,
  required String serviceName,
  required bool isStripePayment,
}) {
  return showDialog<String>(
    context: context,
    builder: (context) => _RefundPaymentDialog(
      customerName: customerName,
      serviceName: serviceName,
      isStripePayment: isStripePayment,
    ),
  );
}

class _RefundPaymentDialog extends StatefulWidget {
  const _RefundPaymentDialog({
    required this.customerName,
    required this.serviceName,
    required this.isStripePayment,
  });

  final String customerName;
  final String serviceName;
  final bool isStripePayment;

  @override
  State<_RefundPaymentDialog> createState() => _RefundPaymentDialogState();
}

class _RefundPaymentDialogState extends State<_RefundPaymentDialog> {
  final _reasonController = TextEditingController();

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Refund payment'),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Refund the paid amount for ${widget.customerName} (${widget.serviceName})?',
            ),
            if (widget.isStripePayment) ...[
              const SizedBox(height: 12),
              const Text(
                'This payment was made through Stripe. The refund will be processed via Stripe.',
                style: TextStyle(fontSize: 13),
              ),
            ],
            const SizedBox(height: 16),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                hintText: 'Explain why this payment is being refunded...',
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
          child: const Text('Refund'),
        ),
      ],
    );
  }
}
