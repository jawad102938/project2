import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/equipment_models.dart';
import '../../providers/equipment_provider.dart';
import '../../providers/auth_provider.dart';

class DoctorEquipmentApprovalScreen extends StatefulWidget {
  const DoctorEquipmentApprovalScreen({super.key});

  @override
  State<DoctorEquipmentApprovalScreen> createState() => _DoctorEquipmentApprovalScreenState();
}

class _DoctorEquipmentApprovalScreenState extends State<DoctorEquipmentApprovalScreen> {
  EquipmentRequestStatus? _filterStatus = EquipmentRequestStatus.pendingDoctorApproval;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadPendingRequests();
    });
  }

  Future<void> _loadPendingRequests() async {
    final equipmentProvider = Provider.of<EquipmentProvider>(context, listen: false);
    await equipmentProvider.loadDoctorPendingRequests();
  }

  Future<void> _handleApproval(EquipmentRequest request, bool approve) async {
    if (approve) {
      _showApprovalDialog(request);
    } else {
      _showRejectionDialog(request);
    }
  }

  void _showApprovalDialog(EquipmentRequest request) {
    final TextEditingController notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Approve Equipment Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Patient: ${request.patientName}'),
            Text('Equipment: ${request.equipmentName}'),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Approval Notes',
                border: OutlineInputBorder(),
                hintText: 'Add any notes for this approval',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              final equipmentProvider = Provider.of<EquipmentProvider>(context, listen: false);
              final success = await equipmentProvider.doctorApproveRequest(
                requestId: request.id,
                notes: notesController.text,
                approved: true,
              );

              if (mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Request approved successfully'),
                      backgroundColor: Colors.green,
                    ),
                  );
                  _loadPendingRequests();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(equipmentProvider.error ?? 'Failed to approve request'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            child: const Text('Approve'),
          ),
        ],
      ),
    );
  }

  void _showRejectionDialog(EquipmentRequest request) {
    final TextEditingController reasonController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reject Equipment Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Patient: ${request.patientName}'),
            Text('Equipment: ${request.equipmentName}'),
            const SizedBox(height: 16),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Rejection Reason',
                border: OutlineInputBorder(),
                hintText: 'Please provide reason for rejection',
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (reasonController.text.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please provide rejection reason'),
                    backgroundColor: Colors.orange,
                  ),
                );
                return;
              }

              final equipmentProvider = Provider.of<EquipmentProvider>(context, listen: false);
              final success = await equipmentProvider.doctorApproveRequest(
                requestId: request.id,
                notes: reasonController.text,
                approved: false,
              );

              if (mounted) {
                Navigator.pop(context);
                if (success) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Request rejected'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  _loadPendingRequests();
                } else {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(equipmentProvider.error ?? 'Failed to reject request'),
                      backgroundColor: Colors.red,
                    ),
                  );
                }
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Reject'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Equipment Approval'),
        elevation: 0,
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
                  Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
                  const SizedBox(height: 16),
                  Text(
                    equipmentProvider.error!,
                    style: const TextStyle(color: Colors.red),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => _loadPendingRequests(),
                    child: const Text('Retry'),
                  ),
                ],
              );
          }

          final requests = equipmentProvider.doctorPendingRequests;
          if (requests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle_outline, size: 64, color: Colors.green[300]),
                  const SizedBox(height: 16),
                  const Text(
                    'No pending equipment requests',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'All equipment requests have been reviewed',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: requests.length,
            itemBuilder: (context, index) {
              final request = requests[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              request.equipmentName,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.orange.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Text(
                              'Pending Approval',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _buildInfoRow(Icons.person, 'Patient', request.patientName),
                      const SizedBox(height: 4),
                      _buildInfoRow(Icons.numbers, 'Quantity', '${request.quantity}'),
                      const SizedBox(height: 4),
                      _buildInfoRow(
                        Icons.calendar_today,
                        'Period',
                        '${DateFormat('MMM dd, yyyy').format(request.startDate)} - ${DateFormat('MMM dd, yyyy').format(request.endDate)}',
                      ),
                      const SizedBox(height: 16),
                      const Text(
                        'Patient Address:',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatAddress(request.deliveryAddress),
                        style: const TextStyle(fontSize: 14),
                      ),
                      if (request.notes != null && request.notes!.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        const Text(
                          'Patient Notes:',
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          request.notes!,
                          style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: () => _handleApproval(request, false),
                              icon: const Icon(Icons.close),
                              label: const Text('Reject'),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: Colors.red,
                                side: const BorderSide(color: Colors.red),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _handleApproval(request, true),
                              icon: const Icon(Icons.check),
                              label: const Text('Approve'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.green,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Icon(icon, size: 16, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  String _formatAddress(Map<String, dynamic> address) {
    final street = address['street'] ?? '';
    final city = address['city'] ?? '';
    final state = address['state'] ?? '';
    final zipCode = address['zipCode'] ?? '';
    final landmark = address['landmark'];

    String formatted = '$street\n$city, $state $zipCode';
    if (landmark != null && landmark.isNotEmpty) {
      formatted += '\nLandmark: $landmark';
    }
    return formatted;
  }
}
