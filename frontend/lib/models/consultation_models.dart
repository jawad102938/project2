import 'package:flutter/foundation.dart';

/// Represents a consultation session
class ConsultationSession {
  final String id;
  final String sessionId;
  final String appointmentId;
  final String doctorId;
  final String patientId;
  final SessionType sessionType;
  final SessionStatus status;
  final String? roomId;
  final DateTime? startTime;
  final DateTime? endTime;
  final int? duration; // in seconds
  final List<SessionParticipant> participants;
  final MediaSettings mediaSettings;
  final String? notes;
  final String? summary;
  final bool followUpRequired;
  final DateTime createdAt;
  final DateTime updatedAt;

  ConsultationSession({
    required this.id,
    required this.sessionId,
    required this.appointmentId,
    required this.doctorId,
    required this.patientId,
    required this.sessionType,
    required this.status,
    this.roomId,
    this.startTime,
    this.endTime,
    this.duration,
    this.participants = const [],
    required this.mediaSettings,
    this.notes,
    this.summary,
    this.followUpRequired = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory ConsultationSession.fromJson(Map<String, dynamic> json) {
    return ConsultationSession(
      id: json['_id'] ?? json['id'],
      sessionId: json['sessionId'],
      appointmentId: json['appointment'] is Map
          ? json['appointment']['_id']
          : json['appointment'],
      doctorId: json['doctor'] is Map ? json['doctor']['_id'] : json['doctor'],
      patientId:
          json['patient'] is Map ? json['patient']['_id'] : json['patient'],
      sessionType: SessionType.values.firstWhere(
        (e) => e.toString().split('.').last == json['sessionType'],
        orElse: () => SessionType.video,
      ),
      status: SessionStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => SessionStatus.waiting,
      ),
      roomId: json['roomId'],
      startTime:
          json['startTime'] != null ? DateTime.parse(json['startTime']) : null,
      endTime:
          json['endTime'] != null ? DateTime.parse(json['endTime']) : null,
      duration: json['duration'],
      participants: (json['participants'] as List?)
              ?.map((p) => SessionParticipant.fromJson(p))
              .toList() ??
          [],
      mediaSettings: json['mediaSettings'] != null
          ? MediaSettings.fromJson(json['mediaSettings'])
          : MediaSettings(),
      notes: json['notes'],
      summary: json['summary'],
      followUpRequired: json['followUpRequired'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sessionId': sessionId,
      'appointmentId': appointmentId,
      'doctorId': doctorId,
      'patientId': patientId,
      'sessionType': sessionType.toString().split('.').last,
      'status': status.toString().split('.').last,
      'roomId': roomId,
      'startTime': startTime?.toIso8601String(),
      'endTime': endTime?.toIso8601String(),
      'duration': duration,
      'participants': participants.map((p) => p.toJson()).toList(),
      'mediaSettings': mediaSettings.toJson(),
      'notes': notes,
      'summary': summary,
      'followUpRequired': followUpRequired,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }
}

/// Participant in a consultation session
class SessionParticipant {
  final String userId;
  final String role;
  final DateTime joinedAt;
  final DateTime? leftAt;
  final String? connectionQuality;

  SessionParticipant({
    required this.userId,
    required this.role,
    required this.joinedAt,
    this.leftAt,
    this.connectionQuality,
  });

  factory SessionParticipant.fromJson(Map<String, dynamic> json) {
    return SessionParticipant(
      userId: json['userId'] is Map ? json['userId']['_id'] : json['userId'],
      role: json['role'],
      joinedAt: DateTime.parse(json['joinedAt']),
      leftAt: json['leftAt'] != null ? DateTime.parse(json['leftAt']) : null,
      connectionQuality: json['connectionQuality'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'role': role,
      'joinedAt': joinedAt.toIso8601String(),
      'leftAt': leftAt?.toIso8601String(),
      'connectionQuality': connectionQuality,
    };
  }
}

/// Media settings for consultation
class MediaSettings {
  final bool videoEnabled;
  final bool audioEnabled;
  final bool screenShareEnabled;

  MediaSettings({
    this.videoEnabled = true,
    this.audioEnabled = true,
    this.screenShareEnabled = false,
  });

  factory MediaSettings.fromJson(Map<String, dynamic> json) {
    return MediaSettings(
      videoEnabled: json['videoEnabled'] ?? true,
      audioEnabled: json['audioEnabled'] ?? true,
      screenShareEnabled: json['screenShareEnabled'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'videoEnabled': videoEnabled,
      'audioEnabled': audioEnabled,
      'screenShareEnabled': screenShareEnabled,
    };
  }

  MediaSettings copyWith({
    bool? videoEnabled,
    bool? audioEnabled,
    bool? screenShareEnabled,
  }) {
    return MediaSettings(
      videoEnabled: videoEnabled ?? this.videoEnabled,
      audioEnabled: audioEnabled ?? this.audioEnabled,
      screenShareEnabled: screenShareEnabled ?? this.screenShareEnabled,
    );
  }
}

/// Chat message in a consultation
class ChatMessage {
  final String id;
  final String sessionId;
  final String senderId;
  final String senderRole;
  final MessageType messageType;
  final String content;
  final List<MessageAttachment> attachments;
  final List<ReadReceipt> readBy;
  final bool isEdited;
  final DateTime createdAt;

  ChatMessage({
    required this.id,
    required this.sessionId,
    required this.senderId,
    required this.senderRole,
    required this.messageType,
    required this.content,
    this.attachments = const [],
    this.readBy = const [],
    this.isEdited = false,
    required this.createdAt,
  });

  factory ChatMessage.fromJson(Map<String, dynamic> json) {
    return ChatMessage(
      id: json['_id'] ?? json['id'],
      sessionId: json['session'] is Map
          ? json['session']['_id']
          : json['session'],
      senderId: json['sender'] is Map ? json['sender']['_id'] : json['sender'],
      senderRole: json['senderRole'],
      messageType: MessageType.values.firstWhere(
        (e) => e.toString().split('.').last == json['messageType'],
        orElse: () => MessageType.text,
      ),
      content: json['content'],
      attachments: (json['attachments'] as List?)
              ?.map((a) => MessageAttachment.fromJson(a))
              .toList() ??
          [],
      readBy: (json['readBy'] as List?)
              ?.map((r) => ReadReceipt.fromJson(r))
              .toList() ??
          [],
      isEdited: json['isEdited'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'sessionId': sessionId,
      'senderId': senderId,
      'senderRole': senderRole,
      'messageType': messageType.toString().split('.').last,
      'content': content,
      'attachments': attachments.map((a) => a.toJson()).toList(),
      'readBy': readBy.map((r) => r.toJson()).toList(),
      'isEdited': isEdited,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

/// Message attachment
class MessageAttachment {
  final String filename;
  final String url;
  final String mimeType;
  final int size;

  MessageAttachment({
    required this.filename,
    required this.url,
    required this.mimeType,
    required this.size,
  });

  factory MessageAttachment.fromJson(Map<String, dynamic> json) {
    return MessageAttachment(
      filename: json['filename'],
      url: json['url'],
      mimeType: json['mimeType'],
      size: json['size'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'filename': filename,
      'url': url,
      'mimeType': mimeType,
      'size': size,
    };
  }
}

/// Read receipt for a message
class ReadReceipt {
  final String userId;
  final DateTime readAt;

  ReadReceipt({
    required this.userId,
    required this.readAt,
  });

  factory ReadReceipt.fromJson(Map<String, dynamic> json) {
    return ReadReceipt(
      userId: json['user'] is Map ? json['user']['_id'] : json['user'],
      readAt: DateTime.parse(json['readAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'readAt': readAt.toIso8601String(),
    };
  }
}

/// Connection quality details
class ConnectionQuality {
  final String level; // excellent, good, fair, poor
  final int? bandwidth; // kbps
  final int? latency; // ms
  final double? packetLoss; // percentage
  final int? jitter; // ms

  ConnectionQuality({
    required this.level,
    this.bandwidth,
    this.latency,
    this.packetLoss,
    this.jitter,
  });

  factory ConnectionQuality.fromJson(Map<String, dynamic> json) {
    return ConnectionQuality(
      level: json['level'] ?? 'good',
      bandwidth: json['bandwidth'],
      latency: json['latency'],
      packetLoss: json['packetLoss']?.toDouble(),
      jitter: json['jitter'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'level': level,
      'bandwidth': bandwidth,
      'latency': latency,
      'packetLoss': packetLoss,
      'jitter': jitter,
    };
  }
}

// Enums
enum SessionType { video, audio, chat }

enum SessionStatus { waiting, active, ended, cancelled, error }

enum MessageType { text, image, file, system }

// Extension methods for display
extension SessionTypeDisplay on SessionType {
  String get displayName {
    switch (this) {
      case SessionType.video:
        return 'Video Call';
      case SessionType.audio:
        return 'Audio Call';
      case SessionType.chat:
        return 'Chat';
    }
  }
}

extension SessionStatusDisplay on SessionStatus {
  String get displayName {
    switch (this) {
      case SessionStatus.waiting:
        return 'Waiting';
      case SessionStatus.active:
        return 'Active';
      case SessionStatus.ended:
        return 'Ended';
      case SessionStatus.cancelled:
        return 'Cancelled';
      case SessionStatus.error:
        return 'Error';
    }
  }
}

