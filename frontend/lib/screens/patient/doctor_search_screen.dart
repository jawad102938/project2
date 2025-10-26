import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/appointment_provider.dart';
import '../../models/appointment_model.dart';
import 'doctor_profile_screen.dart';

/// Doctor Search Screen - Search and filter doctors
class DoctorSearchScreen extends StatefulWidget {
  const DoctorSearchScreen({super.key});

  @override
  State<DoctorSearchScreen> createState() => _DoctorSearchScreenState();
}

class _DoctorSearchScreenState extends State<DoctorSearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedSpecialization;
  double? _maxFee;
  double? _minRating;
  bool _isInitialLoad = true;

  // Common specializations for filtering
  final List<String> _specializations = [
    'All Specializations',
    'Cardiology',
    'Dermatology',
    'Pediatrics',
    'Orthopedics',
    'Neurology',
    'Psychiatry',
    'General Medicine',
    'ENT',
    'Ophthalmology',
  ];

  @override
  void initState() {
    super.initState();
    _loadDoctors();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadDoctors() async {
    final appointmentProvider = context.read<AppointmentProvider>();
    
    await appointmentProvider.fetchAvailableDoctors(
      specialization: _selectedSpecialization == 'All Specializations' 
          ? null 
          : _selectedSpecialization,
      maxFee: _maxFee,
      minRating: _minRating,
      search: _searchController.text.isEmpty ? null : _searchController.text,
    );

    if (mounted) {
      setState(() => _isInitialLoad = false);
    }
  }

  void _handleSearch() {
    _loadDoctors();
  }

  void _handleClearFilters() {
    setState(() {
      _searchController.clear();
      _selectedSpecialization = null;
      _maxFee = null;
      _minRating = null;
    });
    _loadDoctors();
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => _FilterDialog(
        selectedSpecialization: _selectedSpecialization,
        maxFee: _maxFee,
        minRating: _minRating,
        specializations: _specializations,
        onApply: (specialization, maxFee, minRating) {
          setState(() {
            _selectedSpecialization = specialization;
            _maxFee = maxFee;
            _minRating = minRating;
          });
          _loadDoctors();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appointmentProvider = context.watch<AppointmentProvider>();
    final doctors = appointmentProvider.availableDoctors;
    final isLoading = appointmentProvider.isLoading && _isInitialLoad;
    final error = appointmentProvider.error;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Find Doctor'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
            tooltip: 'Filters',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar
          Container(
            padding: const EdgeInsets.all(16),
            color: Colors.white,
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search by name or specialization',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () {
                              _searchController.clear();
                              _handleSearch();
                            },
                          )
                        : null,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onSubmitted: (_) => _handleSearch(),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                // Active Filters
                if (_selectedSpecialization != null ||
                    _maxFee != null ||
                    _minRating != null)
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      if (_selectedSpecialization != null &&
                          _selectedSpecialization != 'All Specializations')
                        Chip(
                          label: Text(_selectedSpecialization!),
                          onDeleted: () {
                            setState(() => _selectedSpecialization = null);
                            _loadDoctors();
                          },
                        ),
                      if (_maxFee != null)
                        Chip(
                          label: Text('Max Fee: \$${_maxFee!.toStringAsFixed(0)}'),
                          onDeleted: () {
                            setState(() => _maxFee = null);
                            _loadDoctors();
                          },
                        ),
                      if (_minRating != null)
                        Chip(
                          label: Text('Min Rating: $_minRating★'),
                          onDeleted: () {
                            setState(() => _minRating = null);
                            _loadDoctors();
                          },
                        ),
                      if (_selectedSpecialization != null ||
                          _maxFee != null ||
                          _minRating != null)
                        ActionChip(
                          label: const Text('Clear All'),
                          onPressed: _handleClearFilters,
                        ),
                    ],
                  ),
              ],
            ),
          ),

          // Results
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline, size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            Text(
                              error,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: Colors.red),
                            ),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadDoctors,
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      )
                    : doctors.isEmpty
                        ? _buildEmptyState()
                        : _buildDoctorsList(doctors),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.search_off,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              'No Doctors Found',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try adjusting your search or filters',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _handleClearFilters,
              icon: const Icon(Icons.refresh),
              label: const Text('Clear Filters'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDoctorsList(List<DoctorProfile> doctors) {
    return RefreshIndicator(
      onRefresh: _loadDoctors,
      child: ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: doctors.length,
        itemBuilder: (context, index) {
          final doctor = doctors[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildDoctorCard(doctor),
          );
        },
      ),
    );
  }

  Widget _buildDoctorCard(DoctorProfile doctor) {
    return Card(
      child: InkWell(
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => DoctorProfileScreen(doctor: doctor),
            ),
          );
        },
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Doctor Avatar
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                    child: Icon(
                      Icons.person,
                      size: 35,
                      color: Theme.of(context).primaryColor,
                    ),
                  ),
                  const SizedBox(width: 16),
                  
                  // Doctor Info
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dr. ${doctor.firstName} ${doctor.lastName}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          doctor.specialization,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        
                        // Rating
                        Row(
                          children: [
                            const Icon(Icons.star, size: 16, color: Colors.amber),
                            const SizedBox(width: 4),
                            Text(
                              doctor.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '(${doctor.totalReviews} reviews)',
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

                  // Status Badge
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: doctor.status == 'active'
                          ? Colors.green.withOpacity(0.1)
                          : Colors.grey.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      doctor.status.toUpperCase(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: doctor.status == 'active' ? Colors.green : Colors.grey,
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),
              const Divider(),
              const SizedBox(height: 12),

              // Experience & Qualifications
              Row(
                children: [
                  Icon(Icons.work_outline, size: 16, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    '${doctor.experience} years experience',
                    style: const TextStyle(fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Fees
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        Icon(Icons.video_call, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 8),
                        Text(
                          '\$${doctor.onlineConsultationFee.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Online',
                          style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    children: [
                      Icon(Icons.home, size: 16, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Text(
                        '\$${doctor.homeVisitFee.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).primaryColor,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Home',
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 12),
              
              // Book Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: doctor.status == 'active'
                      ? () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => DoctorProfileScreen(doctor: doctor),
                            ),
                          );
                        }
                      : null,
                  icon: const Icon(Icons.calendar_month, size: 18),
                  label: const Text('View Profile & Book'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Filter Dialog Widget
class _FilterDialog extends StatefulWidget {
  final String? selectedSpecialization;
  final double? maxFee;
  final double? minRating;
  final List<String> specializations;
  final Function(String?, double?, double?) onApply;

  const _FilterDialog({
    required this.selectedSpecialization,
    required this.maxFee,
    required this.minRating,
    required this.specializations,
    required this.onApply,
  });

  @override
  State<_FilterDialog> createState() => _FilterDialogState();
}

class _FilterDialogState extends State<_FilterDialog> {
  String? _selectedSpecialization;
  double _maxFee = 500;
  double _minRating = 0;

  @override
  void initState() {
    super.initState();
    _selectedSpecialization = widget.selectedSpecialization;
    _maxFee = widget.maxFee ?? 500;
    _minRating = widget.minRating ?? 0;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Filter Doctors'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Specialization
            const Text(
              'Specialization',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: _selectedSpecialization,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: widget.specializations.map((spec) {
                return DropdownMenuItem(
                  value: spec,
                  child: Text(spec),
                );
              }).toList(),
              onChanged: (value) {
                setState(() => _selectedSpecialization = value);
              },
              hint: const Text('Select Specialization'),
            ),

            const SizedBox(height: 20),

            // Max Fee
            const Text(
              'Maximum Consultation Fee',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _maxFee,
                    min: 0,
                    max: 1000,
                    divisions: 20,
                    label: '\$${_maxFee.toStringAsFixed(0)}',
                    onChanged: (value) {
                      setState(() => _maxFee = value);
                    },
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Text(
                    '\$${_maxFee.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                    textAlign: TextAlign.right,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Min Rating
            const Text(
              'Minimum Rating',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Slider(
                    value: _minRating,
                    min: 0,
                    max: 5,
                    divisions: 10,
                    label: _minRating.toStringAsFixed(1),
                    onChanged: (value) {
                      setState(() => _minRating = value);
                    },
                  ),
                ),
                SizedBox(
                  width: 60,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        _minRating.toStringAsFixed(1),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Icon(Icons.star, size: 16, color: Colors.amber),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onApply(
              _selectedSpecialization == 'All Specializations' 
                  ? null 
                  : _selectedSpecialization,
              _maxFee > 0 ? _maxFee : null,
              _minRating > 0 ? _minRating : null,
            );
            Navigator.of(context).pop();
          },
          child: const Text('Apply'),
        ),
      ],
    );
  }
}

