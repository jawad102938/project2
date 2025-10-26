import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/payment_provider.dart';
import '../../models/payment_models.dart';
import '../../models/appointment_model.dart';
import 'payment_proof_upload_screen.dart';

/// Payment Instructions Screen - Display bank details and payment instructions
class PaymentInstructionsScreen extends StatefulWidget {
  final String appointmentId;
  final Appointment? appointment;

  const PaymentInstructionsScreen({
    super.key,
    required this.appointmentId,
    this.appointment,
  });

  @override
  State<PaymentInstructionsScreen> createState() => _PaymentInstructionsScreenState();
}

class _PaymentInstructionsScreenState extends State<PaymentInstructionsScreen> {
  @override
  void initState() {
    super.initState();
    _loadPaymentDetails();
  }

  Future<void> _loadPaymentDetails() async {
    final paymentProvider = context.read<PaymentProvider>();
    await paymentProvider.initiatePayment(widget.appointmentId);
  }

  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied to clipboard'),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = context.watch<PaymentProvider>();
    final payment = paymentProvider.currentPayment;
    final bankAccount = paymentProvider.currentBankAccount;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Instructions'),
        elevation: 0,
      ),
      body: paymentProvider.isLoading && payment == null
          ? const Center(child: CircularProgressIndicator())
          : payment == null
              ? _buildErrorState()
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Security Badge
                      _buildSecurityBadge(),
                      const SizedBox(height: 24),

                      // Amount Card
                      _buildAmountCard(payment),
                      const SizedBox(height: 24),

                      // Bank Account Details
                      if (bankAccount != null) _buildBankDetails(bankAccount, payment),
                      const SizedBox(height: 24),

                      // Payment Instructions
                      _buildInstructions(payment),
                      const SizedBox(height: 24),

                      // Action Buttons
                      _buildActionButtons(payment),
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, size: 64, color: Colors.red),
          const SizedBox(height: 16),
          const Text('Failed to load payment details'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadPaymentDetails,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildSecurityBadge() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.verified_user, color: Colors.green.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Secure Payment • Bank Transfer',
              style: TextStyle(
                color: Colors.green.shade900,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountCard(Payment payment) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Theme.of(context).primaryColor,
              Theme.of(context).primaryColor.withOpacity(0.7),
            ],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            const Text(
              'Total Amount to Pay',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${payment.currency} ${payment.amount.toStringAsFixed(2)}',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Reference: ${payment.referenceNumber}',
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBankDetails(BankAccount bankAccount, Payment payment) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.account_balance, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Bank Account Details',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildDetailRow('Bank Name', bankAccount.bankName, true),
            const SizedBox(height: 12),
            _buildDetailRow('Account Title', bankAccount.accountName, true),
            const SizedBox(height: 12),
            _buildDetailRow('Account Number', bankAccount.accountNumber, true),
            if (bankAccount.branchName != null) ...[
              const SizedBox(height: 12),
              _buildDetailRow('Branch', bankAccount.branchName!, false),
            ],
            if (bankAccount.swiftCode != null) ...[
              const SizedBox(height: 12),
              _buildDetailRow('SWIFT Code', bankAccount.swiftCode!, true),
            ],
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.orange.shade700, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Reference: ${payment.referenceNumber}',
                      style: TextStyle(
                        color: Colors.orange.shade900,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, bool canCopy) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 14,
          ),
        ),
        Row(
          children: [
            Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 16,
              ),
            ),
            if (canCopy) ...[
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.copy, size: 18),
                onPressed: () => _copyToClipboard(value, label),
                tooltip: 'Copy',
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildInstructions(Payment payment) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.list_alt, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Payment Instructions',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(height: 24),
            _buildInstructionStep(
              '1',
              'Make Bank Transfer',
              'Transfer the exact amount to the provided bank account',
            ),
            const SizedBox(height: 16),
            _buildInstructionStep(
              '2',
              'Use Reference Number',
              'Use "${payment.referenceNumber}" as transfer reference/remarks',
            ),
            const SizedBox(height: 16),
            _buildInstructionStep(
              '3',
              'Take Screenshot',
              'Take a clear screenshot of transaction confirmation',
            ),
            const SizedBox(height: 16),
            _buildInstructionStep(
              '4',
              'Upload Proof',
              'Upload the screenshot on the next screen',
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.access_time, color: Colors.blue.shade700, size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Verification usually takes 2-24 hours',
                      style: TextStyle(
                        color: Colors.blue.shade900,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionStep(String number, String title, String description) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Theme.of(context).primaryColor,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              number,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                description,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(Payment payment) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => PaymentProofUploadScreen(
                    payment: payment,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.upload_file),
            label: const Text('I Have Made Payment'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
          ),
        ),
        const SizedBox(height: 12),
        TextButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('Contact Support'),
                content: const Text(
                  'For payment assistance, contact:\n\n'
                  'Email: support@mediconnect.com\n'
                  'Phone: +1 (555) 123-4567\n\n'
                  'Available 24/7',
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Close'),
                  ),
                ],
              ),
            );
          },
          child: const Text('Need Help?'),
        ),
      ],
    );
  }
}

