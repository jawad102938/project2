import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../../providers/consultation_provider.dart';
import '../../models/consultation_models.dart';

/// Video Consultation Screen - WebRTC video call interface
/// 
/// Note: Full WebRTC functionality requires flutter_webrtc package
/// Install with: flutter pub add flutter_webrtc
class VideoConsultationScreen extends StatefulWidget {
  final String sessionId;

  const VideoConsultationScreen({
    super.key,
    required this.sessionId,
  });

  @override
  State<VideoConsultationScreen> createState() => _VideoConsultationScreenState();
}

class _VideoConsultationScreenState extends State<VideoConsultationScreen> {
  Timer? _durationTimer;
  Duration _callDuration = Duration.zero;

  @override
  void initState() {
    super.initState();
    _startDurationTimer();
  }

  @override
  void dispose() {
    _durationTimer?.cancel();
    super.dispose();
  }

  void _startDurationTimer() {
    _durationTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _callDuration = Duration(seconds: _callDuration.inSeconds + 1);
      });
    });
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final hours = twoDigits(duration.inHours);
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return hours == '00' ? '$minutes:$seconds' : '$hours:$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final consultationProvider = context.watch<ConsultationProvider>();

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Remote Video (Full Screen)
            _buildRemoteVideo(consultationProvider),

            // Local Video (Picture-in-Picture)
            Positioned(
              top: 16,
              right: 16,
              child: _buildLocalVideo(consultationProvider),
            ),

            // Top Bar (Info)
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: _buildTopBar(consultationProvider),
            ),

            // Bottom Controls
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: _buildControlBar(consultationProvider),
            ),

            // Connection Quality Indicator
            Positioned(
              top: 80,
              left: 16,
              child: _buildConnectionQuality(consultationProvider),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRemoteVideo(ConsultationProvider provider) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: Colors.grey[900],
      child: provider.remoteVideoEnabled
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Placeholder for remote video
                  Container(
                    width: 200,
                    height: 200,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[800],
                    ),
                    child: Icon(
                      Icons.person,
                      size: 100,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Remote Video',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Connecting...',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            )
          : Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.videocam_off,
                    size: 80,
                    color: Colors.grey[700],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Camera is off',
                    style: TextStyle(
                      color: Colors.grey[400],
                      fontSize: 18,
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildLocalVideo(ConsultationProvider provider) {
    return Container(
      width: 120,
      height: 160,
      decoration: BoxDecoration(
        color: Colors.grey[850],
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            spreadRadius: 2,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: provider.localVideoEnabled
            ? Stack(
                children: [
                  // Placeholder for local video
                  Container(
                    color: Colors.grey[800],
                    child: Center(
                      child: Icon(
                        Icons.person,
                        size: 50,
                        color: Colors.grey[600],
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 8,
                    left: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'You',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Center(
                child: Icon(
                  Icons.videocam_off,
                  size: 40,
                  color: Colors.grey[600],
                ),
              ),
      ),
    );
  }

  Widget _buildTopBar(ConsultationProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Colors.black.withOpacity(0.7),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        children: [
          // Call Duration
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.red,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.fiber_manual_record, size: 12, color: Colors.white),
                const SizedBox(width: 8),
                Text(
                  _formatDuration(_callDuration),
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          // Participant Name
          Text(
            provider.activeSession?.sessionType.displayName ?? 'Video Call',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildControlBar(ConsultationProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            Colors.black.withOpacity(0.8),
            Colors.transparent,
          ],
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Toggle Audio
          _buildControlButton(
            icon: provider.localAudioEnabled ? Icons.mic : Icons.mic_off,
            label: provider.localAudioEnabled ? 'Mute' : 'Unmute',
            onPressed: () => provider.toggleAudio(),
            isActive: provider.localAudioEnabled,
          ),

          // Toggle Video
          _buildControlButton(
            icon: provider.localVideoEnabled ? Icons.videocam : Icons.videocam_off,
            label: provider.localVideoEnabled ? 'Stop Video' : 'Start Video',
            onPressed: () => provider.toggleVideo(),
            isActive: provider.localVideoEnabled,
          ),

          // Switch Camera
          _buildControlButton(
            icon: Icons.flip_camera_ios,
            label: 'Switch',
            onPressed: () {
              // TODO: Implement camera switch
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Camera switch coming soon')),
              );
            },
            isActive: true,
          ),

          // End Call
          _buildControlButton(
            icon: Icons.call_end,
            label: 'End',
            onPressed: () => _showEndCallDialog(),
            backgroundColor: Colors.red,
            isActive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool isActive = true,
    Color? backgroundColor,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: backgroundColor ??
                (isActive ? Colors.white.withOpacity(0.2) : Colors.red.withOpacity(0.3)),
            shape: BoxShape.circle,
          ),
          child: IconButton(
            icon: Icon(icon, color: Colors.white, size: 28),
            onPressed: onPressed,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
      ],
    );
  }

  Widget _buildConnectionQuality(ConsultationProvider provider) {
    final quality = provider.connectionQuality;
    Color qualityColor;
    IconData qualityIcon;

    switch (quality.level) {
      case 'excellent':
        qualityColor = Colors.green;
        qualityIcon = Icons.signal_cellular_4_bar;
        break;
      case 'good':
        qualityColor = Colors.lightGreen;
        qualityIcon = Icons.signal_cellular_4_bar;
        break;
      case 'fair':
        qualityColor = Colors.orange;
        qualityIcon = Icons.signal_cellular_alt;
        break;
      case 'poor':
        qualityColor = Colors.red;
        qualityIcon = Icons.signal_cellular_alt_1_bar;
        break;
      default:
        qualityColor = Colors.grey;
        qualityIcon = Icons.signal_cellular_null;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.6),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(qualityIcon, size: 16, color: qualityColor),
          const SizedBox(width: 8),
          Text(
            quality.level.toUpperCase(),
            style: TextStyle(
              color: qualityColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  void _showEndCallDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('End Consultation?'),
        content: const Text('Are you sure you want to end this consultation?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context); // Close dialog
              
              final provider = context.read<ConsultationProvider>();
              final success = await provider.endConsultation();

              if (success && mounted) {
                Navigator.pop(context); // Exit consultation screen
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Consultation ended')),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('End Call'),
          ),
        ],
      ),
    );
  }
}

