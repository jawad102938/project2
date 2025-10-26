import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/equipment_models.dart';
import '../../providers/equipment_provider.dart';

class RequestTrackingScreen extends StatefulWidget {
  const RequestTrackingScreen({super.key});

  @override
  State<RequestTrackingScreen> createState() => _RequestTrackingScreenState();
}

class _RequestTrackingScreenState extends State<RequestTrackingScreen> {
  EquipmentRequestStatus? _filterStatus;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRequests();
    });
  }

  Future<void> _loadRequests() async {
    final equipmentProvider = Provider.of<EquipmentProvider>(context, listen: false);
    await equipmentProvider.loadPatientRequests(status: _filterStatus);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Equipment Requests'),
        elevation: 0,
        actions: [
          PopupMenuButton<EquipmentRequestStatus?>(
            icon: const Icon(Icons.filter_list),
            onSelected: (status) {
              setState(() => _filterStatus = status);
              _loadRequests();
            },
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: null,
                child: Text('All Requests'),
              ),
              ...EquipmentRequestStatus.values.map((status) {
                return PopupMenuItem(
                  value: status,
                  child: Text(formatEquipmentRequestStatus(status)),
                );
              }).toList(),
            ],
          ),
        ],
      ),
      body: Consumer<EquipmentProvider>(
        builder: (context, equipmentProvider, child) {
          if (equipmentProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (equipmentProvider.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Text(equipmentProvider.error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadRequests,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (equipmentProvider.patientRequests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2_outlined, size: 64, color: Colors.grey[400]),
                  const SizedBox(height: 16),
                  Text(
                    _filterStatus == null
                        ? 'No equipment requests found'
                        : 'No ${formatEquipmentRequestStatus(_filterStatus!).toLowerCase()} requests',
                    style: TextStyle(fontSize: 18, color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: _loadRequests,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: equipmentProvider.patientRequests.length,
              itemBuilder: (context, index) {
                final request = equipmentProvider.patientRequests[index];
                return _buildRequestCard(request);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildRequestCard(EquipmentRequest request) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: () => _showRequestDetails(request),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Request Number and Status
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      request.requestNumber,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  _buildStatusBadge(request.status),
                ],
              ),
              const SizedBox(height: 12),

              // Equipment Name
              if (request.equipment != null) ...[
                Row(
                  children: [
                    const Icon(Icons.medical_services, size: 16, color: Colors.grey),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        request.equipment!.name,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
              ],

              // Rental Period
              Row(
                children: [
                  const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${DateFormat('MMM dd, yyyy').format(request.rentalPeriod.startDate)} - ${DateFormat('MMM dd, yyyy').format(request.rentalPeriod.endDate)}',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                  Text(
                    '${request.rentalPeriod.duration} days',
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Quantity and Total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Quantity: ${request.quantity}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  Text(
                    'Total: \$${request.pricing.totalAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Progress Indicator
              if (request.status != EquipmentRequestStatus.cancelled &&
                  request.status != EquipmentRequestStatus.doctorRejected &&
                  request.status != EquipmentRequestStatus.alamgirRejected)
                _buildProgressIndicator(request.status),

              // Action Buttons
              if (_shouldShowActions(request)) ...[
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: _buildActionButtons(request),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatusBadge(EquipmentRequestStatus status) {
    final color = getEquipmentRequestStatusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.2),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        formatEquipmentRequestStatus(status),
        style: TextStyle(
          fontSize: 11,
          color: color.withOpacity(0.9),
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildProgressIndicator(EquipmentRequestStatus status) {
    final steps = [
      EquipmentRequestStatus.pendingDoctorApproval,
      EquipmentRequestStatus.doctorApproved,
      EquipmentRequestStatus.pendingAlamgirApproval,
      EquipmentRequestStatus.alamgirApproved,
      EquipmentRequestStatus.inProcess,
      EquipmentRequestStatus.dispatched,
      EquipmentRequestStatus.delivered,
    ];

    final currentIndex = steps.indexOf(status);
    final progress = currentIndex >= 0 ? (currentIndex + 1) / steps.length : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey[300],
          minHeight: 6,
        ),
        const SizedBox(height: 4),
        Text(
          _getProgressText(status),
          style: TextStyle(fontSize: 11, color: Colors.grey[600]),
        ),
      ],
    );
  }

  String _getProgressText(EquipmentRequestStatus status) {
    switch (status) {
      case EquipmentRequestStatus.pendingDoctorApproval:
        return 'Awaiting doctor approval...';
      case EquipmentRequestStatus.doctorApproved:
        return 'Doctor approved - Awaiting Alamgir review';
      case EquipmentRequestStatus.doctorRejected:
        return 'Doctor rejected';
      case EquipmentRequestStatus.pendingAlamgirApproval:
        return 'Awaiting Alamgir approval...';
      case EquipmentRequestStatus.alamgirApproved:
        return 'Alamgir approved - Preparing equipment';
      case EquipmentRequestStatus.alamgirRejected:
        return 'Alamgir rejected';
      case EquipmentRequestStatus.inProcess:
        return 'Equipment being prepared';
      case EquipmentRequestStatus.dispatched:
        return 'Out for delivery';
      case EquipmentRequestStatus.delivered:
        return 'Delivered successfully';
      case EquipmentRequestStatus.inUse:
        return 'Currently in use';
      case EquipmentRequestStatus.returnRequested:
        return 'Return requested';
      case EquipmentRequestStatus.returned:
        return 'Equipment returned';
      case EquipmentRequestStatus.cancelled:
        return 'Request cancelled';
      default:
        return '';
    }
  }

  bool _shouldShowActions(EquipmentRequest request) {
    return request.status == EquipmentRequestStatus.pendingDoctorApproval ||
        request.status == EquipmentRequestStatus.delivered ||
        request.status == EquipmentRequestStatus.inUse;
  }

  List<Widget> _buildActionButtons(EquipmentRequest request) {
    final buttons = <Widget>[];

    if (request.status == EquipmentRequestStatus.pendingDoctorApproval) {
      buttons.add(
        TextButton(
          onPressed: () => _cancelRequest(request),
          child: const Text('Cancel', style: TextStyle(color: Colors.red)),
        ),
      );
    }

    if (request.status == EquipmentRequestStatus.delivered ||
        request.status == EquipmentRequestStatus.inUse) {
      buttons.add(
        ElevatedButton(
          onPressed: () => _initiateReturn(request),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          ),
          child: const Text('Return Equipment'),
        ),
      );
    }

    return buttons;
  }

  void _showRequestDetails(EquipmentRequest request) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.7,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) => SingleChildScrollView(
          controller: scrollController,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                request.requestNumber,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              _buildStatusBadge(request.status),
              const Divider(height: 32),
              _buildDetailRow('Equipment', request.equipment?.name ?? 'N/A'),
              _buildDetailRow('Quantity', '${request.quantity}'),
              _buildDetailRow(
                'Rental Period',
                '${DateFormat('MMM dd, yyyy').format(request.rentalPeriod.startDate)} - ${DateFormat('MMM dd, yyyy').format(request.rentalPeriod.endDate)}',
              ),
              _buildDetailRow('Duration', '${request.rentalPeriod.duration} days'),
              const Divider(height: 24),
              const Text('Delivery Address',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(request.deliveryAddress.fullAddress),
              Text('Phone: ${request.deliveryAddress.contactPhone}'),
              const Divider(height: 24),
              const Text('Pricing', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              _buildDetailRow('Rental Fee', '\$${request.pricing.rentalFee.toStringAsFixed(2)}'),
              _buildDetailRow('Security Deposit', '\$${request.pricing.securityDeposit.toStringAsFixed(2)}'),
              _buildDetailRow('Delivery Fee', '\$${request.pricing.deliveryFee.toStringAsFixed(2)}'),
              if (request.pricing.setupFee > 0)
                _buildDetailRow('Setup Fee', '\$${request.pricing.setupFee.toStringAsFixed(2)}'),
              if (request.pricing.lateFee > 0)
                _buildDetailRow('Late Fee', '\$${request.pricing.lateFee.toStringAsFixed(2)}'),
              if (request.pricing.damageFee > 0)
                _buildDetailRow('Damage Fee', '\$${request.pricing.damageFee.toStringAsFixed(2)}'),
              const Divider(height: 8),
              _buildDetailRow(
                'Total Amount',
                '\$${request.pricing.totalAmount.toStringAsFixed(2)}',
                isBold: true,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[700],
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _cancelRequest(EquipmentRequest request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel Request'),
        content: const Text('Are you sure you want to cancel this equipment request?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final equipmentProvider = Provider.of<EquipmentProvider>(context, listen: false);
              await equipmentProvider.updateRequestStatus(
                requestId: request.id,
                status: EquipmentRequestStatus.cancelled,
                notes: 'Cancelled by patient',
              );
              _loadRequests();
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Yes, Cancel'),
          ),
        ],
      ),
    );
  }

  void _initiateReturn(EquipmentRequest request) {
    // TODO: Create a dedicated return equipment screen with condition assessment
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Return Equipment'),
        content: const Text('Equipment return feature will be available soon.\n\nPlease contact Alamgir Services to initiate the return process.'),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

