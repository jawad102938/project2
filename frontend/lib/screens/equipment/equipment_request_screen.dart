import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../models/equipment_models.dart';
import '../../providers/equipment_provider.dart';
import '../../providers/auth_provider.dart';

class EquipmentRequestScreen extends StatefulWidget {
  final Equipment equipment;

  const EquipmentRequestScreen({super.key, required this.equipment});

  @override
  State<EquipmentRequestScreen> createState() => _EquipmentRequestScreenState();
}

class _EquipmentRequestScreenState extends State<EquipmentRequestScreen> {
  final _formKey = GlobalKey<FormState>();
  final _streetController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();
  final _zipCodeController = TextEditingController();
  final _landmarkController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _notesController = TextEditingController();

  int _quantity = 1;
  DateTime? _startDate;
  DateTime? _endDate;
  int _rentalDays = 0;
  double _estimatedCost = 0;

  @override
  void initState() {
    super.initState();
    _calculateEstimatedCost();
  }

  void _calculateEstimatedCost() {
    if (_startDate != null && _endDate != null && _endDate!.isAfter(_startDate!)) {
      final days = _endDate!.difference(_startDate!).inDays;
      setState(() {
        _rentalDays = days;

        // Calculate rental fee
        double rentalFee;
        if (days >= 30 && widget.equipment.rentalTerms.monthlyRate != null) {
          final months = (days / 30).ceil();
          rentalFee = widget.equipment.rentalTerms.monthlyRate! * months * _quantity;
        } else if (days >= 7 && widget.equipment.rentalTerms.weeklyRate != null) {
          final weeks = (days / 7).ceil();
          rentalFee = widget.equipment.rentalTerms.weeklyRate! * weeks * _quantity;
        } else {
          rentalFee = widget.equipment.rentalTerms.dailyRate * days * _quantity;
        }

        final securityDeposit = widget.equipment.rentalTerms.securityDeposit * _quantity;
        final deliveryFee = 50.0; // Fixed delivery fee
        final setupFee = widget.equipment.deliveryInformation.requiresSetup ? 30.0 * _quantity : 0;

        _estimatedCost = rentalFee + securityDeposit + deliveryFee + setupFee;
      });
    }
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate
          ? (_startDate ?? DateTime.now().add(const Duration(days: 1)))
          : (_endDate ?? DateTime.now().add(const Duration(days: 8))),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          // If end date is before new start date, clear it
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
        _calculateEstimatedCost();
      });
    }
  }

  Future<void> _submitRequest() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_startDate == null || _endDate == null) {
      Fluttertoast.showToast(
        msg: 'Please select usage period dates',
        backgroundColor: Colors.red,
      );
      return;
    }

    if (_rentalDays < widget.equipment.rentalTerms.minRentalDays) {
      Fluttertoast.showToast(
        msg: 'Minimum usage period is ${widget.equipment.rentalTerms.minRentalDays} days',
        backgroundColor: Colors.red,
      );
      return;
    }

    if (_rentalDays > widget.equipment.rentalTerms.maxRentalDays) {
      Fluttertoast.showToast(
        msg: 'Maximum usage period is ${widget.equipment.rentalTerms.maxRentalDays} days',
        backgroundColor: Colors.red,
      );
      return;
    }

    final equipmentProvider = Provider.of<EquipmentProvider>(context, listen: false);

    final deliveryAddress = {
      'street': _streetController.text.trim(),
      'city': _cityController.text.trim(),
      'state': _stateController.text.trim(),
      'zipCode': _zipCodeController.text.trim(),
      'country': 'Pakistan',
      'landmark': _landmarkController.text.trim(),
      'contactPhone': _contactPhoneController.text.trim(),
    };

    final success = await equipmentProvider.requestEquipment(
      equipmentId: widget.equipment.id,
      quantity: _quantity,
      startDate: _startDate!,
      endDate: _endDate!,
      deliveryAddress: deliveryAddress,
      notes: _notesController.text.trim(),
    );

    if (!mounted) return;

    if (success) {
      Fluttertoast.showToast(
        msg: 'Equipment request submitted successfully!',
        backgroundColor: Colors.green,
      );
      Navigator.pop(context);
      Navigator.pop(context); // Go back to catalog
    } else {
      Fluttertoast.showToast(
        msg: equipmentProvider.error ?? 'Failed to submit request',
        backgroundColor: Colors.red,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Request Equipment'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Equipment Summary
              Container(
                padding: const EdgeInsets.all(16),
                color: Theme.of(context).primaryColor.withOpacity(0.1),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: widget.equipment.images.isNotEmpty
                          ? Image.network(
                              widget.equipment.images.first.url,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  _buildPlaceholderImage(),
                            )
                          : _buildPlaceholderImage(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.equipment.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '\$${widget.equipment.rentalTerms.dailyRate.toStringAsFixed(2)}/day',
                            style: const TextStyle(
                              fontSize: 14,
                              color: Colors.green,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Quantity Selector
                    _buildSectionTitle('Quantity'),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Select Quantity:', style: TextStyle(fontSize: 16)),
                            Row(
                              children: [
                                IconButton(
                                  onPressed: _quantity > 1
                                      ? () {
                                          setState(() {
                                            _quantity--;
                                            _calculateEstimatedCost();
                                          });
                                        }
                                      : null,
                                  icon: const Icon(Icons.remove_circle_outline),
                                ),
                                Text(
                                  '$_quantity',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                IconButton(
                                  onPressed: _quantity < widget.equipment.inventory.availableUnits
                                      ? () {
                                          setState(() {
                                            _quantity++;
                                            _calculateEstimatedCost();
                                          });
                                        }
                                      : null,
                                  icon: const Icon(Icons.add_circle_outline),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Usage Period
                    _buildSectionTitle('Usage Period'),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            ListTile(
                              leading: const Icon(Icons.calendar_today),
                              title: const Text('Start Date'),
                              subtitle: Text(
                                _startDate != null
                                    ? DateFormat('MMM dd, yyyy').format(_startDate!)
                                    : 'Select start date',
                              ),
                              onTap: () => _selectDate(context, true),
                            ),
                            const Divider(),
                            ListTile(
                              leading: const Icon(Icons.event),
                              title: const Text('End Date'),
                              subtitle: Text(
                                _endDate != null
                                    ? DateFormat('MMM dd, yyyy').format(_endDate!)
                                    : 'Select end date',
                              ),
                              onTap: () => _selectDate(context, false),
                            ),
                            if (_rentalDays > 0)
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  'Usage Duration: $_rentalDays days',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    color: Theme.of(context).primaryColor,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Delivery Address
                    _buildSectionTitle('Delivery Address'),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _streetController,
                              decoration: const InputDecoration(
                                labelText: 'Street Address',
                                prefixIcon: Icon(Icons.location_on),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter street address';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _cityController,
                                    decoration: const InputDecoration(
                                      labelText: 'City',
                                    ),
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _stateController,
                                    decoration: const InputDecoration(
                                      labelText: 'State/Province',
                                    ),
                                    validator: (value) {
                                      if (value == null || value.trim().isEmpty) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _zipCodeController,
                              decoration: const InputDecoration(
                                labelText: 'ZIP/Postal Code',
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter ZIP code';
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _landmarkController,
                              decoration: const InputDecoration(
                                labelText: 'Landmark (Optional)',
                                hintText: 'Nearby landmark for easier delivery',
                              ),
                            ),
                            const SizedBox(height: 12),
                            TextFormField(
                              controller: _contactPhoneController,
                              keyboardType: TextInputType.phone,
                              decoration: const InputDecoration(
                                labelText: 'Contact Phone',
                                prefixIcon: Icon(Icons.phone),
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return 'Please enter contact phone';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Additional Notes
                    _buildSectionTitle('Additional Notes (Optional)'),
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Any special instructions or requirements',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Pricing Summary
                    _buildSectionTitle('Pricing Summary'),
                    Card(
                      elevation: 3,
                      color: Colors.green[50],
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            if (_rentalDays > 0) ...[
                              const Text(
                                'Equipment is FREE',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.green,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Period: $_rentalDays days',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              if (_quantity > 1)
                                Text(
                                  'Quantity: $_quantity',
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.grey,
                                  ),
                                ),
                            ] else
                              const Text(
                                'Select usage period dates',
                                style: TextStyle(color: Colors.grey),
                              ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 80), // Space for button
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.3),
              spreadRadius: 1,
              blurRadius: 5,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          child: Consumer<EquipmentProvider>(
            builder: (context, equipmentProvider, child) {
              return ElevatedButton(
                onPressed: equipmentProvider.isLoading ? null : _submitRequest,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: equipmentProvider.isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        'Submit Request',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholderImage() {
    return Container(
      width: 60,
      height: 60,
      color: Colors.grey[300],
      child: const Icon(Icons.medical_services, size: 30, color: Colors.grey),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildPriceRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: isTotal ? 16 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: isTotal ? 18 : 14,
              fontWeight: isTotal ? FontWeight.bold : FontWeight.w600,
              color: isTotal ? Colors.green[700] : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  double _calculateRentalFee() {
    if (_rentalDays == 0) return 0;

    if (_rentalDays >= 30 && widget.equipment.rentalTerms.monthlyRate != null) {
      final months = (_rentalDays / 30).ceil();
      return widget.equipment.rentalTerms.monthlyRate! * months * _quantity;
    } else if (_rentalDays >= 7 && widget.equipment.rentalTerms.weeklyRate != null) {
      final weeks = (_rentalDays / 7).ceil();
      return widget.equipment.rentalTerms.weeklyRate! * weeks * _quantity;
    } else {
      return widget.equipment.rentalTerms.dailyRate * _rentalDays * _quantity;
    }
  }

  @override
  void dispose() {
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _zipCodeController.dispose();
    _landmarkController.dispose();
    _contactPhoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }
}

