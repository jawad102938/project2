import 'package:flutter/foundation.dart';
import '../models/consultation_models.dart';
import '../services/consultation_service.dart';
import '../services/socket_service.dart';

/// Provider for managing consultation sessions and real-time communication
/// 
/// This provider handles all consultation-related state including:
/// - Active consultation session
/// - Real-time messaging
/// - WebRTC connection management
/// - Participant tracking
/// - Media settings
/// 
/// Note: Full WebRTC functionality requires flutter_webrtc package
class ConsultationProvider with ChangeNotifier {
  final ConsultationService _consultationService;
  final SocketService _socketService;

  ConsultationProvider({
    ConsultationService? consultationService,
    SocketService? socketService,
  })  : _consultationService = consultationService ?? ConsultationService(),
        _socketService = socketService ?? SocketService();

  // State
  ConsultationSession? _activeSession;
  List<ChatMessage> _messages = [];
  List<SessionParticipant> _participants = [];
  bool _isLoading = false;
  String? _error;
  ConnectionStatus _connectionStatus = ConnectionStatus.disconnected;
  MediaSettings _mediaSettings = MediaSettings();
  DateTime? _sessionStartTime;
  Duration _sessionDuration = Duration.zero;

  // WebRTC state (placeholder - requires flutter_webrtc package)
  bool _localVideoEnabled = true;
  bool _localAudioEnabled = true;
  bool _remoteVideoEnabled = false;
  bool _remoteAudioEnabled = false;
  ConnectionQuality _connectionQuality = ConnectionQuality(level: 'good');

  // Getters
  ConsultationSession? get activeSession => _activeSession;
  List<ChatMessage> get messages => _messages;
  List<SessionParticipant> get participants => _participants;
  bool get isLoading => _isLoading;
  String? get error => _error;
  ConnectionStatus get connectionStatus => _connectionStatus;
  MediaSettings get mediaSettings => _mediaSettings;
  Duration get sessionDuration => _sessionDuration;
  bool get localVideoEnabled => _localVideoEnabled;
  bool get localAudioEnabled => _localAudioEnabled;
  bool get remoteVideoEnabled => _remoteVideoEnabled;
  bool get remoteAudioEnabled => _remoteAudioEnabled;
  ConnectionQuality get connectionQuality => _connectionQuality;
  bool get isInSession => _activeSession != null && _activeSession!.status == SessionStatus.active;

  /// Initialize a new consultation session
  Future<bool> initializeConsultation({required String appointmentId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Start consultation via API
      final response = await _consultationService.startConsultation(
        appointmentId: appointmentId,
      );

      if (response['success'] == true) {
        _activeSession = response['session'];
        _sessionStartTime = DateTime.now();
        
        // Connect to Socket.io
        await _connectToSocket();
        
        // Join consultation room
        if (_activeSession != null) {
          _socketService.joinConsultation(
            sessionId: _activeSession!.sessionId,
            userId: _activeSession!.doctorId, // Will be set dynamically
            userRole: 'doctor', // Will be set dynamically
          );
        }

        // Load initial messages
        await _loadMessages();

        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to start consultation';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error initializing consultation: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Join an existing consultation session
  Future<bool> joinConsultation({required String sessionId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // Join consultation via API
      final response = await _consultationService.joinConsultation(
        sessionId: sessionId,
      );

      if (response['success'] == true) {
        _activeSession = response['session'];
        _sessionStartTime = _activeSession!.startTime ?? DateTime.now();
        
        // Connect to Socket.io
        await _connectToSocket();
        
        // Join consultation room
        _socketService.joinConsultation(
          sessionId: sessionId,
          userId: _activeSession!.patientId, // Will be set dynamically
          userRole: 'patient', // Will be set dynamically
        );

        // Load messages
        await _loadMessages();

        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to join consultation';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error joining consultation: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Send a chat message
  Future<bool> sendMessage({
    required String content,
    MessageType messageType = MessageType.text,
    List<Map<String, dynamic>>? attachments,
  }) async {
    if (_activeSession == null) {
      _error = 'No active session';
      notifyListeners();
      return false;
    }

    try {
      // Send via API for persistence
      final response = await _consultationService.sendMessage(
        sessionId: _activeSession!.sessionId,
        content: content,
        messageType: messageType,
        attachments: attachments,
      );

      if (response['success'] == true) {
        final message = response['chatMessage'];
        _messages.add(message);
        
        // Also send via Socket.io for real-time delivery
        _socketService.sendMessage(
          sessionId: _activeSession!.sessionId,
          message: message.toJson(),
        );

        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to send message';
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error sending message: ${e.toString()}';
      notifyListeners();
      return false;
    }
  }

  /// Toggle audio on/off
  Future<void> toggleAudio() async {
    _localAudioEnabled = !_localAudioEnabled;

    // Update media settings in backend
    if (_activeSession != null) {
      await _consultationService.updateMediaSettings(
        sessionId: _activeSession!.sessionId,
        audioEnabled: _localAudioEnabled,
      );

      // Notify other participants via Socket.io
      _socketService.notifyAudioToggle(
        sessionId: _activeSession!.sessionId,
        enabled: _localAudioEnabled,
      );
    }

    notifyListeners();
  }

  /// Toggle video on/off
  Future<void> toggleVideo() async {
    _localVideoEnabled = !_localVideoEnabled;

    // Update media settings in backend
    if (_activeSession != null) {
      await _consultationService.updateMediaSettings(
        sessionId: _activeSession!.sessionId,
        videoEnabled: _localVideoEnabled,
      );

      // Notify other participants via Socket.io
      _socketService.notifyVideoToggle(
        sessionId: _activeSession!.sessionId,
        enabled: _localVideoEnabled,
      );
    }

    notifyListeners();
  }

  /// End the consultation session
  Future<bool> endConsultation({
    String? notes,
    String? summary,
    bool followUpRequired = false,
  }) async {
    if (_activeSession == null) return false;

    _isLoading = true;
    notifyListeners();

    try {
      final response = await _consultationService.endConsultation(
        sessionId: _activeSession!.sessionId,
        notes: notes,
        summary: summary,
        followUpRequired: followUpRequired,
      );

      if (response['success'] == true) {
        _activeSession = response['session'];
        
        // Disconnect from Socket.io
        _socketService.leaveConsultation();
        _socketService.disconnect();

        _isLoading = false;
        notifyListeners();
        return true;
      }

      _error = response['message'] ?? 'Failed to end consultation';
      _isLoading = false;
      notifyListeners();
      return false;
    } catch (e) {
      _error = 'Error ending consultation: ${e.toString()}';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Load message history
  Future<void> _loadMessages() async {
    if (_activeSession == null) return;

    try {
      final response = await _consultationService.getSessionMessages(
        sessionId: _activeSession!.sessionId,
        limit: 100,
      );

      if (response['success'] == true) {
        _messages = response['messages'];
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error loading messages: $e');
    }
  }

  /// Connect to Socket.io server
  Future<void> _connectToSocket() async {
    _connectionStatus = ConnectionStatus.connecting;
    notifyListeners();

    // TODO: Get actual server URL and token
    final serverUrl = 'http://localhost:5000';
    final token = 'your-jwt-token'; // Get from AuthProvider

    final connected = await _socketService.connect(
      serverUrl: serverUrl,
      token: token,
    );

    if (connected) {
      _connectionStatus = ConnectionStatus.connected;
      _setupSocketListeners();
    } else {
      _connectionStatus = ConnectionStatus.error;
    }

    notifyListeners();
  }

  /// Setup Socket.io event listeners
  void _setupSocketListeners() {
    _socketService.setupConsultationListeners(
      onUserJoined: (data) {
        debugPrint('User joined: $data');
        // Update participants list
        notifyListeners();
      },
      onUserLeft: (data) {
        debugPrint('User left: $data');
        // Update participants list
        notifyListeners();
      },
      onNewMessage: (data) {
        debugPrint('New message: $data');
        final message = ChatMessage.fromJson(data);
        _messages.add(message);
        notifyListeners();
      },
      onWebRTCOffer: (data) {
        debugPrint('WebRTC offer received');
        _handleWebRTCOffer(data);
      },
      onWebRTCAnswer: (data) {
        debugPrint('WebRTC answer received');
        _handleWebRTCAnswer(data);
      },
      onIceCandidate: (data) {
        debugPrint('ICE candidate received');
        _handleIceCandidate(data);
      },
      onUserTyping: (data) {
        debugPrint('User typing: ${data['userId']}');
        notifyListeners();
      },
      onUserStoppedTyping: (data) {
        debugPrint('User stopped typing: ${data['userId']}');
        notifyListeners();
      },
      onUserToggledVideo: (data) {
        _remoteVideoEnabled = data['enabled'];
        notifyListeners();
      },
      onUserToggledAudio: (data) {
        _remoteAudioEnabled = data['enabled'];
        notifyListeners();
      },
      onError: (data) {
        _error = data['message'];
        notifyListeners();
      },
    );
  }

  /// Handle WebRTC offer
  void _handleWebRTCOffer(Map<String, dynamic> data) {
    // TODO: Implement WebRTC offer handling with flutter_webrtc
    // This would involve creating an answer and sending it back
    debugPrint('Handling WebRTC offer (placeholder)');
  }

  /// Handle WebRTC answer
  void _handleWebRTCAnswer(Map<String, dynamic> data) {
    // TODO: Implement WebRTC answer handling with flutter_webrtc
    debugPrint('Handling WebRTC answer (placeholder)');
  }

  /// Handle ICE candidate
  void _handleIceCandidate(Map<String, dynamic> data) {
    // TODO: Implement ICE candidate handling with flutter_webrtc
    debugPrint('Handling ICE candidate (placeholder)');
  }

  /// Update connection quality
  void updateConnectionQuality(ConnectionQuality quality) {
    _connectionQuality = quality;
    notifyListeners();

    // Report to backend
    if (_activeSession != null) {
      _consultationService.reportConnectionQuality(
        sessionId: _activeSession!.sessionId,
        quality: quality,
      );
    }
  }

  /// Report technical issue
  Future<void> reportTechnicalIssue(String issue, {String severity = 'medium'}) async {
    if (_activeSession == null) return;

    await _consultationService.reportTechnicalIssue(
      sessionId: _activeSession!.sessionId,
      issue: issue,
      severity: severity,
    );
  }

  /// Start session duration timer
  void startSessionTimer() {
    // TODO: Implement timer to track session duration
    // Update _sessionDuration periodically
  }

  /// Clear error
  void clearError() {
    _error = null;
    notifyListeners();
  }

  /// Reset provider state
  void reset() {
    _activeSession = null;
    _messages = [];
    _participants = [];
    _isLoading = false;
    _error = null;
    _connectionStatus = ConnectionStatus.disconnected;
    _mediaSettings = MediaSettings();
    _sessionStartTime = null;
    _sessionDuration = Duration.zero;
    _localVideoEnabled = true;
    _localAudioEnabled = true;
    _remoteVideoEnabled = false;
    _remoteAudioEnabled = false;
    
    _socketService.disconnect();
    
    notifyListeners();
  }

  @override
  void dispose() {
    _socketService.disconnect();
    super.dispose();
  }
}

/// Connection status enum
enum ConnectionStatus {
  disconnected,
  connecting,
  connected,
  reconnecting,
  error,
}

