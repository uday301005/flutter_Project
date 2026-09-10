import 'package:cloud_firestore/cloud_firestore.dart';

enum CallType { audio, video }

enum CallStatus {
  calling,
  ringing,
  connected,
  completed,
  rejected,
  missed,
  failed,
}

class CallModel {
  final String callId;
  final String callerId;
  final String receiverId;
  final CallType callType;
  final CallStatus status;
  final DateTime startedAt;
  final DateTime? endedAt;
  final int duration;
  final bool missed;

  const CallModel({
    required this.callId,
    required this.callerId,
    required this.receiverId,
    required this.callType,
    required this.status,
    required this.startedAt,
    this.endedAt,
    this.duration = 0,
    this.missed = false,
  });

  Map<String, dynamic> toMap() {
    return {
      'callId': callId,
      'callerId': callerId,
      'receiverId': receiverId,
      'callType': callType.name,
      'status': status.name,
      'startedAt': startedAt.toIso8601String(),
      'endedAt': endedAt?.toIso8601String(),
      'duration': duration,
      'missed': missed,
      'participantIds': [callerId, receiverId],
    };
  }

  factory CallModel.fromMap(Map<String, dynamic> map) {
    return CallModel(
      callId: map['callId'] as String,
      callerId: map['callerId'] as String,
      receiverId: map['receiverId'] as String,
      callType: CallType.values.byName(map['callType'] as String),
      status: CallStatus.values.byName(map['status'] as String),
      startedAt: _dateTimeFromValue(map['startedAt']),
      endedAt: map['endedAt'] == null
          ? null
          : _dateTimeFromValue(map['endedAt']),
      duration: map['duration'] as int? ?? 0,
      missed: map['missed'] as bool? ?? false,
    );
  }

  static DateTime _dateTimeFromValue(Object? value) {
    if (value is DateTime) return value;
    if (value is String) return DateTime.parse(value);
    if (value is Timestamp) {
      return value.toDate();
    }
    return DateTime.now();
  }
}
