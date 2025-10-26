import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/appointment_model.dart';
import '../../providers/appointment_provider.dart';
import 'dashboard_screen.dart';

/// Appointment Booking Screen - Final step to book an appointment
class AppointmentBookingScreen extends StatefulWidget {
  final DoctorProfile doctor;

  const AppointmentBookingScreen({
    super.key,
    required this.doctor,
  });

  @override
  State<AppointmentBookingScreen> createState() => _AppointmentBookingScreenState();
}

class _AppointmentBookingScreenState extends State<AppointmentBookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesController = TextEditingController();
  
  String _selectedConsultationType = 'online';
  DateTime? _selectedDate;
  TimeSlot? _selectedTimeSlot;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAvailability();
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _loadAvailability() async {
    final appointmentProvider = context.read<AppointmentProvider>();
    
    await appointmentProvider.selectDoctorAndFetchAvailability(
      doctor: widget.doctor,
      startDate: DateTime.now(),
      endDate: DateTime.now().add(const Duration(days: 30)),
    );
  }

  Future<void> _handleBooking() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedTimeSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a date and time'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    // Show confirmation dialog
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => _buildConfirmationDialog(),
    );

    if (confirmed != true) return;

    setState(() => _isLoading = true);

    final appointmentProvider = context.read<AppointmentProvider>();
    
    final result = await appointmentProvider.bookAppointment(
      doctorId: widget.doctor.id,
      timeSlotId: _selectedTimeSlot!.id,
      consultationType: _selectedConsultationType,
      notes: _notesController.text.isEmpty ? null : _notesController.text,
    );

    setState(() => _isLoading = false);

    if (!mounted) return;

    if (result['success'] == true) {
      // Show success dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => _buildSuccessDialog(result['appointment']),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result['message'] ?? 'Failed to book appointment'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final appointmentProvider = context.watch<AppointmentProvider>();
    final availability = appointmentProvider.doctorAvailability;
    
    // Group time slots by date
    final Map<DateTime, List<TimeSlot>> groupedSlots = {};
    for (var slot in availability) {
      final dateOnly = DateTime(
        slot.startTime.year,
        slot.startTime.month,
        slot.startTime.day,
      );
      groupedSlots.putIfAbsent(dateOnly, () => []);
      if (slot.isAvailable) {
        groupedSlots[dateOnly]!.add(slot);
      }
    }

    final availableDates = groupedSlots.keys.toList()..sort();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Appointment'),
      ),
      body: Stack(
        children: [
          Form(
            key: _formKey,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Doctor Info Card
                  _buildDoctorInfoCard(),
                  const SizedBox(height: 24),

                  // Consultation Type
                  Text(
                    'Select Consultation Type',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  _buildConsultationTypeSelector(),
                  const SizedBox(height: 24),

                  // Date Selection
                  Text(
                    'Select Date',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  _buildDateSelector(availableDates),
                  const SizedBox(height: 24),

                  // Time Slot Selection
                  if (_selectedDate != null) ...[
                    Text(
                      'Select Time Slot',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildTimeSlotSelector(groupedSlots[_selectedDate] ?? []),
                    const SizedBox(height: 24),
                  ],

                  // Notes
                  Text(
                    'Additional Notes (Optional)',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _notesController,
                    maxLines: 4,
                    decoration: const InputDecoration(
                      hintText: 'Describe your symptoms or concerns...',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Booking Summary
                  if (_selectedTimeSlot != null) ...[
                    _buildBookingSummary(),
                    const SizedBox(height: 24),
                  ],

                  // Book Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _selectedTimeSlot != null && !_isLoading
                          ? _handleBooking
                          : null,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: const Text(
                        'Confirm Booking',
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),

          // Loading Overlay
          if (_isLoading)
            Container(
              color: Colors.black.withOpacity(0.5),
              child: const Center(
                child: CircularProgressIndicator(),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDoctorInfoCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
              child: Icon(
                Icons.person,
                size: 30,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Dr. ${widget.doctor.firstName} ${widget.doctor.lastName}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.doctor.specialization,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star, size: 14, color: Colors.amber),
                      const SizedBox(width: 4),
                      Text(
                        widget.doctor.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${widget.doctor.experience} years exp.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsultationTypeSelector() {
    return Row(
      children: [
        Expanded(
          child: Card(
            color: _selectedConsultationType == 'online'
                ? Theme.of(context).primaryColor.withOpacity(0.1)
                : Colors.white,
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedConsultationType = 'online';
                });
              },
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(
                      Icons.video_call,
                      size: 40,
                      color: _selectedConsultationType == 'online'
                          ? Theme.of(context).primaryColor
                          : Colors.grey,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Online',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${widget.doctor.onlineConsultationFee.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Card(
            color: _selectedConsultationType == 'home'
                ? Theme.of(context).primaryColor.withOpacity(0.1)
                : Colors.white,
            child: InkWell(
              onTap: () {
                setState(() {
                  _selectedConsultationType = 'home';
                });
              },
              borderRadius: BorderRadius.circular(16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Icon(
                      Icons.home,
                      size: 40,
                      color: _selectedConsultationType == 'home'
                          ? Theme.of(context).primaryColor
                          : Colors.grey,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Home Visit',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '\$${widget.doctor.homeVisitFee.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).primaryColor,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateSelector(List<DateTime> availableDates) {
    if (availableDates.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text(
              'No available dates',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ),
      );
    }

    return SizedBox(
      height: 100,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: availableDates.length,
        itemBuilder: (context, index) {
          final date = availableDates[index];
          final isSelected = _selectedDate != null &&
              _selectedDate!.year == date.year &&
              _selectedDate!.month == date.month &&
              _selectedDate!.day == date.day;

          return Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Card(
              color: isSelected
                  ? Theme.of(context).primaryColor
                  : Colors.white,
              child: InkWell(
                onTap: () {
                  setState(() {
                    _selectedDate = date;
                    _selectedTimeSlot = null; // Reset time slot selection
                  });
                },
                borderRadius: BorderRadius.circular(16),
                child: Container(
                  width: 80,
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        DateFormat('EEE').format(date),
                        style: TextStyle(
                          fontSize: 14,
                          color: isSelected ? Colors.white : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('dd').format(date),
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: isSelected ? Colors.white : Colors.black,
                        ),
                      ),
                      Text(
                        DateFormat('MMM').format(date),
                        style: TextStyle(
                          fontSize: 12,
                          color: isSelected ? Colors.white : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimeSlotSelector(List<TimeSlot> timeSlots) {
    if (timeSlots.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text(
              'No available time slots for this date',
              style: TextStyle(color: Colors.grey[600]),
            ),
          ),
        ),
      );
    }

    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: timeSlots.map((slot) {
        final isSelected = _selectedTimeSlot?.id == slot.id;
        final timeFormat = DateFormat('hh:mm a');

        return ChoiceChip(
          label: Text(
            timeFormat.format(slot.startTime),
            style: TextStyle(
              color: isSelected ? Colors.white : Colors.black,
            ),
          ),
          selected: isSelected,
          onSelected: (selected) {
            setState(() {
              _selectedTimeSlot = selected ? slot : null;
            });
          },
          selectedColor: Theme.of(context).primaryColor,
          backgroundColor: Colors.green[50],
        );
      }).toList(),
    );
  }

  Widget _buildBookingSummary() {
    final fee = _selectedConsultationType == 'online'
        ? widget.doctor.onlineConsultationFee
        : widget.doctor.homeVisitFee;

    return Card(
      color: Theme.of(context).primaryColor.withOpacity(0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking Summary',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),
            _buildSummaryRow(
              'Doctor',
              'Dr. ${widget.doctor.firstName} ${widget.doctor.lastName}',
            ),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Specialization',
              widget.doctor.specialization,
            ),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Consultation Type',
              _selectedConsultationType == 'online' ? 'Online Consultation' : 'Home Visit',
            ),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Date',
              DateFormat('EEEE, MMM dd, yyyy').format(_selectedDate!),
            ),
            const SizedBox(height: 8),
            _buildSummaryRow(
              'Time',
              DateFormat('hh:mm a').format(_selectedTimeSlot!.startTime),
            ),
            const Divider(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total Fee',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '\$${fee.toStringAsFixed(2)}',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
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

  Widget _buildConfirmationDialog() {
    final fee = _selectedConsultationType == 'online'
        ? widget.doctor.onlineConsultationFee
        : widget.doctor.homeVisitFee;

    return AlertDialog(
      title: const Text('Confirm Booking'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Are you sure you want to book this appointment?'),
          const SizedBox(height: 16),
          Text(
            'Dr. ${widget.doctor.firstName} ${widget.doctor.lastName}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            DateFormat('EEEE, MMM dd, yyyy - hh:mm a').format(_selectedTimeSlot!.startTime),
          ),
          Text(
            _selectedConsultationType == 'online' ? 'Online Consultation' : 'Home Visit',
          ),
          const SizedBox(height: 8),
          Text(
            'Total: \$${fee.toStringAsFixed(2)}',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).primaryColor,
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('Confirm'),
        ),
      ],
    );
  }

  Widget _buildSuccessDialog(Appointment appointment) {
    return AlertDialog(
      title: Row(
        children: [
          Icon(Icons.check_circle, color: Colors.green, size: 32),
          const SizedBox(width: 12),
          const Text('Booking Confirmed!'),
        ],
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Your appointment has been successfully booked.'),
          const SizedBox(height: 16),
          Text(
            'Appointment ID: ${appointment.id}',
            style: const TextStyle(fontSize: 12, color: Colors.grey),
          ),
          const SizedBox(height: 8),
          Text(
            'Dr. ${appointment.doctor.firstName} ${appointment.doctor.lastName}',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          Text(
            DateFormat('EEEE, MMM dd, yyyy').format(appointment.dateTime),
          ),
          Text(
            DateFormat('hh:mm a').format(appointment.dateTime),
          ),
        ],
      ),
      actions: [
        ElevatedButton(
          onPressed: () {
            // Close dialog and go to dashboard
            Navigator.of(context).pop();
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => const PatientDashboardScreen(),
              ),
              (route) => false,
            );
          },
          child: const Text('Go to Dashboard'),
        ),
      ],
    );
  }
}

