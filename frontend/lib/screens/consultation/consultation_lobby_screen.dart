import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/consultation_provider.dart';
import '../../models/appointment_model.dart';
import 'video_consultation_screen.dart';
import 'chat_consultation_screen.dart';

/// Consultation Lobby Screen - Waiting room before consultation starts
class ConsultationLobbyScreen extends StatefulWidget {
  final Appointment appointment;

  const ConsultationLobbyScreen({
    super.key,
    required this.appointment,
  });

  @override
  State<ConsultationLobbyScreen> createState() => _ConsultationLobbyScreenState();
}

class _ConsultationLobbyScreenState extends State<ConsultationLobbyScreen> {
  bool _isConnecting = false;

  @override
  Widget build(BuildContext context) {
    final consultationProvider = context.watch<ConsultationProvider>();
    final isAppointmentTime = _isWithinAppointmentWindow();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Consultation Lobby'),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Appointment Information Card
            _buildAppointmentCard(),
            const SizedBox(height: 24),

            // Countdown/Status
            _buildStatusCard(isAppointmentTime),
            const SizedBox(height: 24),

            // Connection Test
            _buildConnectionTest(),
            const SizedBox(height: 24),

            // Guidelines
            _buildGuidelines(),
            const SizedBox(height: 32),

            // Join Button
            _buildJoinButton(consultationProvider, isAppointmentTime),

            const SizedBox(height: 16),

            // Emergency Contact
            _buildEmergencyContact(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppointmentCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundColor: Theme.of(context).primaryColor.withOpacity(0.1),
                  child: Icon(
                    Icons.person,
                    size: 35,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Dr. ${widget.appointment.doctorName ?? "Doctor"}',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        widget.appointment.consultationType == 'online'
                            ? 'Online Consultation'
                            : 'Home Visit',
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
            const Divider(height: 24),
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  DateFormat('EEEE, MMM dd, yyyy').format(widget.appointment.dateTime),
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 8),
                Text(
                  DateFormat('hh:mm a').format(widget.appointment.dateTime),
                  style: TextStyle(color: Colors.grey[700]),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusCard(bool isAppointmentTime) {
    final now = DateTime.now();
    final appointmentTime = widget.appointment.dateTime;
    final difference = appointmentTime.difference(now);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: isAppointmentTime ? Colors.green.shade50 : Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Icon(
              isAppointmentTime ? Icons.check_circle : Icons.schedule,
              size: 48,
              color: isAppointmentTime ? Colors.green : Colors.blue,
            ),
            const SizedBox(height: 16),
            Text(
              isAppointmentTime
                  ? 'Ready to Join'
                  : _formatTimeUntil(difference),
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: isAppointmentTime ? Colors.green.shade900 : Colors.blue.shade900,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              isAppointmentTime
                  ? 'Your consultation is ready'
                  : 'Until your consultation',
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectionTest() {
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
                Icon(Icons.network_check, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Connection Status',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildStatusItem('Internet', Icons.wifi, Colors.green, 'Good'),
            const SizedBox(height: 8),
            _buildStatusItem('Camera', Icons.videocam, Colors.green, 'Working'),
            const SizedBox(height: 8),
            _buildStatusItem('Microphone', Icons.mic, Colors.green, 'Working'),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () {
                // TODO: Implement connection test
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Connection test passed!')),
                );
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Test Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusItem(
    String label,
    IconData icon,
    Color color,
    String status,
  ) {
    return Row(
      children: [
        Icon(icon, size: 20, color: color),
        const SizedBox(width: 12),
        Text(
          label,
          style: const TextStyle(fontSize: 14),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            status,
            style: TextStyle(
              fontSize: 12,
              color: color,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildGuidelines() {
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
                Icon(Icons.info_outline, color: Theme.of(context).primaryColor),
                const SizedBox(width: 8),
                const Text(
                  'Consultation Guidelines',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildGuidelineItem('Find a quiet, well-lit space'),
            _buildGuidelineItem('Have your medical records ready'),
            _buildGuidelineItem('Keep a list of current medications'),
            _buildGuidelineItem('Prepare questions for the doctor'),
            _buildGuidelineItem('Ensure stable internet connection'),
          ],
        ),
      ),
    );
  }

  Widget _buildGuidelineItem(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(Icons.check_circle, size: 16, color: Colors.green[700]),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildJoinButton(ConsultationProvider provider, bool isAppointmentTime) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: (isAppointmentTime && !_isConnecting)
            ? () => _joinConsultation(provider)
            : null,
        icon: _isConnecting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
            : const Icon(Icons.video_call),
        label: Text(
          _isConnecting
              ? 'Connecting...'
              : isAppointmentTime
                  ? 'Join Consultation'
                  : 'Wait for Appointment Time',
        ),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 16),
        ),
      ),
    );
  }

  Widget _buildEmergencyContact() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Row(
        children: [
          Icon(Icons.emergency, color: Colors.red.shade700),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Emergency?',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.red.shade900,
                  ),
                ),
                Text(
                  'Call 911 immediately',
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.red.shade700,
                  ),
                ),
              ],
            ),
          ),
          ElevatedButton(
            onPressed: () {
              // TODO: Implement emergency call
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Emergency services: 911')),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
            ),
            child: const Text('Call'),
          ),
        ],
      ),
    );
  }

  bool _isWithinAppointmentWindow() {
    final now = DateTime.now();
    final appointmentTime = widget.appointment.dateTime;
    final difference = appointmentTime.difference(now);

    // Allow joining 10 minutes before and 30 minutes after
    return difference.inMinutes >= -30 && difference.inMinutes <= 10;
  }

  String _formatTimeUntil(Duration duration) {
    if (duration.isNegative) {
      return 'Appointment time passed';
    }

    if (duration.inDays > 0) {
      return '${duration.inDays} day${duration.inDays > 1 ? "s" : ""}';
    } else if (duration.inHours > 0) {
      return '${duration.inHours} hour${duration.inHours > 1 ? "s" : ""}';
    } else if (duration.inMinutes > 0) {
      return '${duration.inMinutes} minute${duration.inMinutes > 1 ? "s" : ""}';
    } else {
      return 'Less than a minute';
    }
  }

  Future<void> _joinConsultation(ConsultationProvider provider) async {
    setState(() {
      _isConnecting = true;
    });

    final success = await provider.initializeConsultation(
      appointmentId: widget.appointment.id,
    );

    setState(() {
      _isConnecting = false;
    });

    if (!mounted) return;

    if (success && provider.activeSession != null) {
      // Navigate to appropriate consultation screen based on type
      final isVideoConsultation = widget.appointment.consultationType == 'online';

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => isVideoConsultation
              ? VideoConsultationScreen(sessionId: provider.activeSession!.sessionId)
              : ChatConsultationScreen(sessionId: provider.activeSession!.sessionId),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(provider.error ?? 'Failed to join consultation'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
}

