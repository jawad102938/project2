import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/equipment_provider.dart';
import '../../providers/auth_provider.dart';
import '../../models/equipment_models.dart';
import '../../utils/constants.dart';

class AlamgirRequestsScreen extends StatefulWidget {
  const AlamgirRequestsScreen({super.key});

  @override
  State<AlamgirRequestsScreen> createState() => _AlamgirRequestsScreenState();
}

class _AlamgirRequestsScreenState extends State<AlamgirRequestsScreen> {
  EquipmentRequestStatus? _selectedStatus;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadRequests();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadRequests() async {
    final equipmentProvider = Provider.of<EquipmentProvider>(context, listen: false);
    await equipmentProvider.loadAlamgirRequests();
    await equipmentProvider.loadAlamgirPendingRequests();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Equipment Requests'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadRequests,
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilters(),
          Expanded(
            child: Consumer<EquipmentProvider>(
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
                          'Error: ${equipmentProvider.error}',
                          style: const TextStyle(fontSize: 16),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadRequests,
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  );
                }

                final requests = _getFilteredRequests(equipmentProvider);
                
                if (requests.isEmpty) {
                  return _buildEmptyState();
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: requests.length,
                  itemBuilder: (context, index) {
                    return _buildRequestCard(requests[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilters() {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: Column(
        children: [
          // Search bar
          TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search by equipment name or request number...',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        setState(() {
                          _searchQuery = '';
                        });
                      },
                    )
                  : null,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey[300]!),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: AppColors.primary),
              ),
            ),
            onChanged: (value) {
              setState(() {
                _searchQuery = value;
              });
            },
          ),
          const SizedBox(height: 16),
          // Status filter
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('All', null),
                const SizedBox(width: 8),
                _buildFilterChip('Pending Doctor', EquipmentRequestStatus.pendingDoctorApproval),
                const SizedBox(width: 8),
                _buildFilterChip('Doctor Approved', EquipmentRequestStatus.doctorApproved),
                const SizedBox(width: 8),
                _buildFilterChip('Pending Alamgir', EquipmentRequestStatus.pendingAlamgirApproval),
                const SizedBox(width: 8),
                _buildFilterChip('Alamgir Approved', EquipmentRequestStatus.alamgirApproved),
                const SizedBox(width: 8),
                _buildFilterChip('In Process', EquipmentRequestStatus.inProcess),
                const SizedBox(width: 8),
                _buildFilterChip('Dispatched', EquipmentRequestStatus.dispatched),
                const SizedBox(width: 8),
                _buildFilterChip('Delivered', EquipmentRequestStatus.delivered),
                const SizedBox(width: 8),
                _buildFilterChip('Rejected', EquipmentRequestStatus.doctorRejected),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String label, EquipmentRequestStatus? status) {
    final isSelected = _selectedStatus == status;
    return FilterChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        setState(() {
          _selectedStatus = selected ? status : null;
        });
      },
      selectedColor: AppColors.primary.withOpacity(0.2),
      checkmarkColor: AppColors.primary,
      labelStyle: TextStyle(
        color: isSelected ? AppColors.primary : Colors.grey[700],
        fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
      ),
    );
  }

  List<EquipmentRequest> _getFilteredRequests(EquipmentProvider equipmentProvider) {
    List<EquipmentRequest> requests = [...equipmentProvider.alamgirRequests];
    
    // Filter by status
    if (_selectedStatus != null) {
      requests = requests.where((req) => req.status == _selectedStatus).toList();
    }
    
    // Filter by search query
    if (_searchQuery.isNotEmpty) {
      requests = requests.where((req) {
        final equipmentName = req.equipment?.name.toLowerCase() ?? '';
        final requestNumber = req.requestNumber.toLowerCase();
        final query = _searchQuery.toLowerCase();
        
        return equipmentName.contains(query) || requestNumber.contains(query);
      }).toList();
    }
    
    // Sort by creation date (newest first)
    requests.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    
    return requests;
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text(
            'No requests found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Try adjusting your filters or search terms',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRequestCard(EquipmentRequest request) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: _getStatusColor(request.status).withOpacity(0.1),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.equipment?.name ?? 'Unknown Equipment',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Request #${request.requestNumber}',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: _getStatusColor(request.status),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _getStatusText(request.status),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Content
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Quantity', '${request.quantity}'),
                _buildInfoRow('Rental Period', '${request.rentalPeriod.duration} days'),
                _buildInfoRow('Total Amount', '\$${request.pricing.totalAmount.toStringAsFixed(2)}'),
                _buildInfoRow('Request Date', _formatDate(request.createdAt)),
                
                // Doctor approval info
                if (request.doctorApproval != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: request.doctorApproval!.rejected 
                          ? Colors.red.withOpacity(0.1)
                          : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          request.doctorApproval!.rejected 
                              ? Icons.cancel_outlined 
                              : Icons.check_circle_outline,
                          color: request.doctorApproval!.rejected 
                              ? Colors.red 
                              : Colors.green,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            request.doctorApproval!.rejected
                                ? 'Rejected by Dr. ${request.doctorApproval!.approvedByName ?? 'Unknown'}'
                                : 'Approved by Dr. ${request.doctorApproval!.approvedByName ?? 'Unknown'}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: request.doctorApproval!.rejected 
                                  ? Colors.red[700] 
                                  : Colors.green[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                // Alamgir approval info
                if (request.alamgirApproval != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: request.alamgirApproval!.rejected 
                          ? Colors.red.withOpacity(0.1)
                          : Colors.green.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          request.alamgirApproval!.rejected 
                              ? Icons.cancel_outlined 
                              : Icons.check_circle_outline,
                          color: request.alamgirApproval!.rejected 
                              ? Colors.red 
                              : Colors.green,
                          size: 20,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            request.alamgirApproval!.rejected
                                ? 'Rejected by ${request.alamgirApproval!.approvedByName ?? 'Alamgir Staff'}'
                                : 'Approved by ${request.alamgirApproval!.approvedByName ?? 'Alamgir Staff'}',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: request.alamgirApproval!.rejected 
                                  ? Colors.red[700] 
                                  : Colors.green[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                
                const SizedBox(height: 16),
                
                // Action buttons
                _buildActionButtons(request),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[600],
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(EquipmentRequest request) {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _showRequestDetails(request),
            icon: const Icon(Icons.visibility, size: 18),
            label: const Text('View Details'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              side: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(width: 12),
        if (request.status == EquipmentRequestStatus.pendingAlamgirApproval) ...[
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _showApprovalDialog(request, true),
              icon: const Icon(Icons.check, size: 18),
              label: const Text('Approve'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                foregroundColor: Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _showApprovalDialog(request, false),
              icon: const Icon(Icons.close, size: 18),
              label: const Text('Reject'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ] else if (request.status == EquipmentRequestStatus.alamgirApproved ||
                   request.status == EquipmentRequestStatus.inProcess ||
                   request.status == EquipmentRequestStatus.dispatched) ...[
          Expanded(
            child: ElevatedButton.icon(
              onPressed: () => _showDeliveryStatusDialog(request),
              icon: const Icon(Icons.update, size: 18),
              label: const Text('Update Status'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ],
    );
  }

  Color _getStatusColor(EquipmentRequestStatus status) {
    switch (status) {
      case EquipmentRequestStatus.pendingDoctorApproval:
        return Colors.orange;
      case EquipmentRequestStatus.doctorApproved:
        return Colors.blue;
      case EquipmentRequestStatus.pendingAlamgirApproval:
        return Colors.purple;
      case EquipmentRequestStatus.alamgirApproved:
        return Colors.green;
      case EquipmentRequestStatus.inProcess:
        return Colors.indigo;
      case EquipmentRequestStatus.dispatched:
        return Colors.teal;
      case EquipmentRequestStatus.delivered:
        return Colors.green[700]!;
      case EquipmentRequestStatus.doctorRejected:
      case EquipmentRequestStatus.alamgirRejected:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(EquipmentRequestStatus status) {
    switch (status) {
      case EquipmentRequestStatus.pendingDoctorApproval:
        return 'Pending Doctor';
      case EquipmentRequestStatus.doctorApproved:
        return 'Doctor Approved';
      case EquipmentRequestStatus.pendingAlamgirApproval:
        return 'Pending Alamgir';
      case EquipmentRequestStatus.alamgirApproved:
        return 'Alamgir Approved';
      case EquipmentRequestStatus.inProcess:
        return 'In Process';
      case EquipmentRequestStatus.dispatched:
        return 'Dispatched';
      case EquipmentRequestStatus.delivered:
        return 'Delivered';
      case EquipmentRequestStatus.doctorRejected:
        return 'Doctor Rejected';
      case EquipmentRequestStatus.alamgirRejected:
        return 'Alamgir Rejected';
      default:
        return 'Unknown';
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showRequestDetails(EquipmentRequest request) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Request #${request.requestNumber}'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Equipment: ${request.equipment?.name ?? 'Unknown'}'),
              Text('Quantity: ${request.quantity}'),
              Text('Rental Period: ${request.rentalPeriod.duration} days'),
              Text('Total Amount: \$${request.pricing.totalAmount.toStringAsFixed(2)}'),
              Text('Status: ${_getStatusText(request.status)}'),
              if (request.notes != null) Text('Notes: ${request.notes}'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  void _showApprovalDialog(EquipmentRequest request, bool approved) {
    final TextEditingController notesController = TextEditingController();
    final TextEditingController reasonController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(approved ? 'Approve Request' : 'Reject Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                hintText: 'Add any additional notes...',
              ),
              maxLines: 3,
            ),
            if (!approved) ...[
              const SizedBox(height: 16),
              TextField(
                controller: reasonController,
                decoration: const InputDecoration(
                  labelText: 'Rejection Reason *',
                  hintText: 'Please provide a reason for rejection...',
                ),
                maxLines: 2,
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!approved && reasonController.text.trim().isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please provide a rejection reason')),
                );
                return;
              }
              
              Navigator.pop(context);
              await _handleApproval(request, approved, notesController.text, reasonController.text);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: approved ? Colors.green : Colors.red,
              foregroundColor: Colors.white,
            ),
            child: Text(approved ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );
  }

  void _showDeliveryStatusDialog(EquipmentRequest request) {
    final TextEditingController notesController = TextEditingController();
    String selectedStatus = request.status.toString().split('.').last;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Update Delivery Status'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DropdownButtonFormField<String>(
              value: selectedStatus,
              decoration: const InputDecoration(labelText: 'Status'),
              items: [
                'alamgir_approved',
                'in_process',
                'dispatched',
                'delivered',
              ].map((status) {
                return DropdownMenuItem(
                  value: status,
                  child: Text(_getStatusText(EquipmentRequestStatus.values.firstWhere(
                    (e) => e.toString().split('.').last == status,
                  ))),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  selectedStatus = value;
                }
              },
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              decoration: const InputDecoration(
                labelText: 'Notes (Optional)',
                hintText: 'Add delivery notes...',
              ),
              maxLines: 2,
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
              Navigator.pop(context);
              await _handleDeliveryStatusUpdate(request, selectedStatus, notesController.text);
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _handleApproval(EquipmentRequest request, bool approved, String notes, String reason) async {
    final equipmentProvider = Provider.of<EquipmentProvider>(context, listen: false);
    
    final success = await equipmentProvider.alamgirApproveRequest(
      requestId: request.id,
      approved: approved,
      notes: notes.isNotEmpty ? notes : null,
      rejectionReason: !approved && reason.isNotEmpty ? reason : null,
    );
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(approved ? 'Request approved successfully' : 'Request rejected'),
          backgroundColor: approved ? Colors.green : Colors.red,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${equipmentProvider.error}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _handleDeliveryStatusUpdate(EquipmentRequest request, String status, String notes) async {
    final equipmentProvider = Provider.of<EquipmentProvider>(context, listen: false);
    
    final success = await equipmentProvider.updateDeliveryTimeline(
      requestId: request.id,
      status: status,
      notes: notes.isNotEmpty ? notes : null,
    );
    
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Delivery status updated successfully'),
          backgroundColor: Colors.green,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${equipmentProvider.error}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}
