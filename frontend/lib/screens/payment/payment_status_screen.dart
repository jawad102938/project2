import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/payment_provider.dart';
import '../../models/payment_models.dart';
import 'payment_proof_upload_screen.dart';
import 'payment_history_screen.dart';

/// Payment Status Screen - Track payment verification status
class PaymentStatusScreen extends StatefulWidget {
  final String appointmentId;

  const PaymentStatusScreen({
    super.key,
    required this.appointmentId,
  });

  @override
  State<PaymentStatusScreen> createState() => _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends State<PaymentStatusScreen> {
  @override
  void initState() {
    super.initState();
    _loadPaymentStatus();
  }

  Future<void> _loadPaymentStatus() async {
    final paymentProvider = context.read<PaymentProvider>();
    await paymentProvider.loadPaymentStatus(widget.appointmentId);
  }

  @override
  Widget build(BuildContext context) {
    final paymentProvider = context.watch<PaymentProvider>();
    final payment = paymentProvider.currentPayment;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Status'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadPaymentStatus,
          ),
        ],
      ),
      body: paymentProvider.isLoading && payment == null
          ? const Center(child: CircularProgressIndicator())
          : payment == null
              ? _buildErrorState()
              : RefreshIndicator(
                  onRefresh: _loadPaymentStatus,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Status Card
                        _buildStatusCard(payment),
                        const SizedBox(height: 24),

                        // Timeline
                        _buildTimeline(payment),
                        const SizedBox(height: 24),

                        // Payment Details
                        _buildPaymentDetails(payment),
                        const SizedBox(height: 24),

                        // Actions
                        _buildActions(payment),
                      ],
                    ),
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
          const Text('Failed to load payment status'),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadPaymentStatus,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusCard(Payment payment) {
    Color statusColor;
    IconData statusIcon;
    String statusMessage;

    switch (payment.status) {
      case 'pending':
        statusColor = Colors.orange;
        statusIcon = Icons.pending;
        statusMessage = 'Waiting for payment';
        break;
      case 'proof_uploaded':
        statusColor = Colors.blue;
        statusIcon = Icons.schedule;
        statusMessage = 'Under verification';
        break;
      case 'verified':
        statusColor = Colors.green;
        statusIcon = Icons.check_circle;
        statusMessage = 'Payment verified';
        break;
      case 'rejected':
        statusColor = Colors.red;
        statusIcon = Icons.cancel;
        statusMessage = 'Payment rejected';
        break;
      default:
        statusColor = Colors.grey;
        statusIcon = Icons.info;
        statusMessage = payment.statusDisplay;
    }

    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [statusColor, statusColor.withOpacity(0.7)],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          children: [
            Icon(statusIcon, size: 64, color: Colors.white),
            const SizedBox(height: 16),
            Text(
              statusMessage,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            if (payment.status == 'proof_uploaded') ...[
              const SizedBox(height: 8),
              const Text(
                'Usually takes 2-24 hours',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTimeline(Payment payment) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment Timeline',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),
            _buildTimelineItem(
              'Payment Initiated',
              DateFormat('MMM dd, yyyy hh:mm a').format(payment.createdAt),
              true,
              Colors.green,
            ),
            if (payment.proofOfPayment != null)
              _buildTimelineItem(
                'Proof Uploaded',
                DateFormat('MMM dd, yyyy hh:mm a').format(payment.proofOfPayment!.uploadedAt),
                true,
                Colors.blue,
              ),
            if (payment.status == 'proof_uploaded')
              _buildTimelineItem(
                'Under Verification',
                'In progress...',
                true,
                Colors.orange,
              ),
            if (payment.status == 'verified' && payment.verificationStatus != null)
              _buildTimelineItem(
                'Payment Verified',
                DateFormat('MMM dd, yyyy hh:mm a').format(payment.verificationStatus!.verifiedAt!),
                true,
                Colors.green,
              ),
            if (payment.status == 'rejected' && payment.verificationStatus != null)
              _buildTimelineItem(
                'Payment Rejected',
                DateFormat('MMM dd, yyyy hh:mm a').format(payment.verificationStatus!.verifiedAt!),
                true,
                Colors.red,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimelineItem(String title, String time, bool isCompleted, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isCompleted ? color : Colors.grey[300],
                  shape: BoxShape.circle,
                ),
                child: isCompleted
                    ? const Icon(Icons.check, size: 16, color: Colors.white)
                    : null,
              ),
              Container(
                width: 2,
                height: 40,
                color: Colors.grey[300],
              ),
            ],
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                    color: isCompleted ? Colors.black : Colors.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentDetails(Payment payment) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Payment Details',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 24),
            _buildDetailRow('Amount', '${payment.currency} ${payment.amount.toStringAsFixed(2)}'),
            const SizedBox(height: 12),
            _buildDetailRow('Reference', payment.referenceNumber ?? 'N/A'),
            const SizedBox(height: 12),
            _buildDetailRow('Status', payment.statusDisplay),
            if (payment.transactionDetails != null) ...[
              const SizedBox(height: 12),
              _buildDetailRow('Transaction ID', payment.transactionDetails!.transactionId ?? 'N/A'),
            ],
            if (payment.verificationStatus?.rejectionReason != null) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.red.shade700, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Rejection Reason',
                          style: TextStyle(
                            color: Colors.red.shade900,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      payment.verificationStatus!.rejectionReason!,
                      style: TextStyle(color: Colors.red.shade900),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }

  Widget _buildActions(Payment payment) {
    return Column(
      children: [
        if (payment.status == 'rejected')
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PaymentProofUploadScreen(payment: payment),
                  ),
                );
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Re-upload Payment Proof'),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
          ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PaymentHistoryScreen(),
                ),
              );
            },
            icon: const Icon(Icons.history),
            label: const Text('View Payment History'),
            style: OutlinedButton.styleFrom(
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
          child: const Text('Contact Support'),
        ),
      ],
    );
  }
}

