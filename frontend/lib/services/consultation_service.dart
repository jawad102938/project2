import 'package:flutter/foundation.dart';
import '../services/api_service.dart';
import '../models/consultation_models.dart';

/// Service for managing consultation sessions and real-time communication
class ConsultationService {
  final ApiService _apiService;

  ConsultationService({ApiService? apiService}) : _apiService = apiService ?? ApiService();

  /// Start a new consultation session
  Future<Map<String, dynamic>> startConsultation({required String appointmentId}) async {
    try {
      final response = await _apiService.post('/consultations/start', {
        'appointmentId': appointmentId,
      });

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'session': ConsultationSession.fromJson(response['data']['session']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to start consultation',
      };
    } catch (e) {
      debugPrint('Error starting consultation: $e');
      return {
        'success': false,
        'message': 'Error starting consultation: ${e.toString()}',
      };
    }
  }

  /// Join an existing consultation session
  Future<Map<String, dynamic>> joinConsultation({required String sessionId}) async {
    try {
      final response = await _apiService.post('/consultations/$sessionId/join', {});

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'session': ConsultationSession.fromJson(response['data']['session']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to join consultation',
      };
    } catch (e) {
      debugPrint('Error joining consultation: $e');
      return {
        'success': false,
        'message': 'Error joining consultation: ${e.toString()}',
      };
    }
  }

  /// End a consultation session
  Future<Map<String, dynamic>> endConsultation({
    required String sessionId,
    String? notes,
    String? summary,
    bool followUpRequired = false,
  }) async {
    try {
      final response = await _apiService.post('/consultations/$sessionId/end', {
        'notes': notes,
        'summary': summary,
        'followUpRequired': followUpRequired,
      });

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'session': ConsultationSession.fromJson(response['data']['session']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to end consultation',
      };
    } catch (e) {
      debugPrint('Error ending consultation: $e');
      return {
        'success': false,
        'message': 'Error ending consultation: ${e.toString()}',
      };
    }
  }

  /// Get consultation session details
  Future<Map<String, dynamic>> getSessionDetails({required String sessionId}) async {
    try {
      final response = await _apiService.get('/consultations/$sessionId');

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'session': ConsultationSession.fromJson(response['data']['session']),
          'stats': response['data']['stats'],
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to get session details',
      };
    } catch (e) {
      debugPrint('Error getting session details: $e');
      return {
        'success': false,
        'message': 'Error getting session details: ${e.toString()}',
      };
    }
  }

  /// Send a chat message
  Future<Map<String, dynamic>> sendMessage({
    required String sessionId,
    required String content,
    MessageType messageType = MessageType.text,
    List<Map<String, dynamic>>? attachments,
  }) async {
    try {
      final response = await _apiService.post('/consultations/$sessionId/messages', {
        'content': content,
        'messageType': messageType.toString().split('.').last,
        'attachments': attachments ?? [],
        'clientTimestamp': DateTime.now().toIso8601String(),
      });

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'chatMessage': ChatMessage.fromJson(response['data']['message']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to send message',
      };
    } catch (e) {
      debugPrint('Error sending message: $e');
      return {
        'success': false,
        'message': 'Error sending message: ${e.toString()}',
      };
    }
  }

  /// Get chat messages for a session
  Future<Map<String, dynamic>> getSessionMessages({
    required String sessionId,
    int limit = 50,
    DateTime? before,
  }) async {
    try {
      final queryParams = {
        'limit': limit.toString(),
        if (before != null) 'before': before.toIso8601String(),
      };

      final response = await _apiService.get(
        '/consultations/$sessionId/messages',
        queryParameters: queryParams,
      );

      if (response['success'] == true && response['data'] != null) {
        final messages = (response['data']['messages'] as List)
            .map((json) => ChatMessage.fromJson(json))
            .toList();

        return {
          'success': true,
          'message': response['message'],
          'messages': messages,
          'count': response['data']['count'],
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to get messages',
      };
    } catch (e) {
      debugPrint('Error getting messages: $e');
      return {
        'success': false,
        'message': 'Error getting messages: ${e.toString()}',
      };
    }
  }

  /// Update media settings
  Future<Map<String, dynamic>> updateMediaSettings({
    required String sessionId,
    bool? videoEnabled,
    bool? audioEnabled,
    bool? screenShareEnabled,
  }) async {
    try {
      final response = await _apiService.put('/consultations/$sessionId/media', {
        if (videoEnabled != null) 'videoEnabled': videoEnabled,
        if (audioEnabled != null) 'audioEnabled': audioEnabled,
        if (screenShareEnabled != null) 'screenShareEnabled': screenShareEnabled,
      });

      if (response['success'] == true && response['data'] != null) {
        return {
          'success': true,
          'message': response['message'],
          'session': ConsultationSession.fromJson(response['data']['session']),
        };
      }

      return {
        'success': false,
        'message': response['message'] ?? 'Failed to update media settings',
      };
    } catch (e) {
      debugPrint('Error updating media settings: $e');
      return {
        'success': false,
        'message': 'Error updating media settings: ${e.toString()}',
      };
    }
  }

  /// Send WebRTC offer
  Future<Map<String, dynamic>> sendWebRTCOffer({
    required String sessionId,
    required Map<String, dynamic> offer,
    ConnectionQuality? connectionQuality,
  }) async {
    try {
      final response = await _apiService.post('/consultations/webrtc/offer', {
        'sessionId': sessionId,
        'offer': offer,
        if (connectionQuality != null) 'connectionQuality': connectionQuality.toJson(),
      });

      return {
        'success': response['success'] == true,
        'message': response['message'] ?? 'WebRTC offer sent',
      };
    } catch (e) {
      debugPrint('Error sending WebRTC offer: $e');
      return {
        'success': false,
        'message': 'Error sending WebRTC offer: ${e.toString()}',
      };
    }
  }

  /// Send WebRTC answer
  Future<Map<String, dynamic>> sendWebRTCAnswer({
    required String sessionId,
    required Map<String, dynamic> answer,
    ConnectionQuality? connectionQuality,
  }) async {
    try {
      final response = await _apiService.post('/consultations/webrtc/answer', {
        'sessionId': sessionId,
        'answer': answer,
        if (connectionQuality != null) 'connectionQuality': connectionQuality.toJson(),
      });

      return {
        'success': response['success'] == true,
        'message': response['message'] ?? 'WebRTC answer sent',
      };
    } catch (e) {
      debugPrint('Error sending WebRTC answer: $e');
      return {
        'success': false,
        'message': 'Error sending WebRTC answer: ${e.toString()}',
      };
    }
  }

  /// Send ICE candidate
  Future<Map<String, dynamic>> sendIceCandidate({
    required String sessionId,
    required Map<String, dynamic> candidate,
  }) async {
    try {
      final response = await _apiService.post('/consultations/webrtc/ice-candidate', {
        'sessionId': sessionId,
        'candidate': candidate,
      });

      return {
        'success': response['success'] == true,
        'message': response['message'] ?? 'ICE candidate sent',
      };
    } catch (e) {
      debugPrint('Error sending ICE candidate: $e');
      return {
        'success': false,
        'message': 'Error sending ICE candidate: ${e.toString()}',
      };
    }
  }

  /// Report connection quality
  Future<Map<String, dynamic>> reportConnectionQuality({
    required String sessionId,
    required ConnectionQuality quality,
  }) async {
    try {
      final response = await _apiService.post('/consultations/webrtc/connection-quality', {
        'sessionId': sessionId,
        'quality': quality.toJson(),
      });

      return {
        'success': response['success'] == true,
        'message': response['message'] ?? 'Connection quality reported',
      };
    } catch (e) {
      debugPrint('Error reporting connection quality: $e');
      return {
        'success': false,
        'message': 'Error reporting connection quality: ${e.toString()}',
      };
    }
  }

  /// Report technical issue
  Future<Map<String, dynamic>> reportTechnicalIssue({
    required String sessionId,
    required String issue,
    String severity = 'medium',
  }) async {
    try {
      final response = await _apiService.post('/consultations/webrtc/technical-issue', {
        'sessionId': sessionId,
        'issue': issue,
        'severity': severity,
      });

      return {
        'success': response['success'] == true,
        'message': response['message'] ?? 'Technical issue reported',
      };
    } catch (e) {
      debugPrint('Error reporting technical issue: $e');
      return {
        'success': false,
        'message': 'Error reporting technical issue: ${e.toString()}',
      };
    }
  }
}

