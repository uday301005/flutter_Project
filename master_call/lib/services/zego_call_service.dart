import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';

import '../core/config/zego_config.dart';
import '../models/call_model.dart';
import 'call_history_service.dart';

class ZegoCallService {
  ZegoCallService._();

  static final ZegoCallService instance = ZegoCallService._();
  final ZegoUIKitPrebuiltCallInvitationService invitationService =
      ZegoUIKitPrebuiltCallInvitationService();
  final CallHistoryService historyService = CallHistoryService();
  bool _initialized = false;
  String? _incomingCallId;
  final Map<String, DateTime> _connectedAt = {};

  bool get isInitialized => _initialized;

  Future<void> _markConnected(String callId) async {
    _connectedAt[callId] = DateTime.now();
    await historyService.update(callId, {'status': CallStatus.connected.name});
  }

  Future<void> _finishCall(String callId, CallStatus status) async {
    final endedAt = DateTime.now();
    final connectedAt = _connectedAt.remove(callId);
    await historyService.update(callId, {
      'status': status.name,
      'endedAt': Timestamp.fromDate(endedAt),
      if (connectedAt != null)
        'duration': endedAt.difference(connectedAt).inSeconds,
    });
  }

  void setNavigatorKey(GlobalKey<NavigatorState> navigatorKey) {
    invitationService.setNavigatorKey(navigatorKey);
  }

  Future<void> initialize({
    required String uid,
    required String displayName,
  }) async {
    if (_initialized || !ZegoConfig.isConfigured) return;

    await invitationService.init(
      appID: ZegoConfig.appId,
      appSign: ZegoConfig.appSign,
      userID: uid,
      userName: displayName,
      plugins: [ZegoUIKitSignalingPlugin()],
      config: ZegoCallInvitationConfig(
        offline: ZegoCallInvitationOfflineConfig(
          autoEnterAcceptedOfflineCall: false,
        ),
        missedCall: ZegoCallInvitationMissedCallConfig(enabled: false),
      ),
      invitationEvents: ZegoUIKitPrebuiltCallInvitationEvents(
        onOutgoingCallSent: (callId, _, _, _, _) =>
            historyService.update(callId, {'status': CallStatus.ringing.name}),
        onOutgoingCallAccepted: (callId, _) => _markConnected(callId),
        onIncomingCallAcceptButtonPressed: () {
          final callId = _incomingCallId;
          if (callId != null) {
            _markConnected(callId);
          }
        },
        onIncomingCallDeclineButtonPressed: () {
          final callId = _incomingCallId;
          if (callId != null) {
            _finishCall(callId, CallStatus.rejected);
          }
        },
        onOutgoingCallDeclined: (callId, _, _) =>
            _finishCall(callId, CallStatus.rejected),
        onOutgoingCallRejectedCauseBusy: (callId, _, _) =>
            _finishCall(callId, CallStatus.rejected),
        onOutgoingCallTimeout: (callId, _, _) async {
          await _finishCall(callId, CallStatus.missed);
          await historyService.update(callId, {'missed': true});
        },
        onIncomingCallReceived: (callId, caller, type, _, _) async {
          _incomingCallId = callId;
          await historyService.create(
            CallModel(
              callId: callId,
              callerId: caller.id,
              receiverId: uid,
              callType: type == ZegoCallInvitationType.videoCall
                  ? CallType.video
                  : CallType.audio,
              status: CallStatus.ringing,
              startedAt: DateTime.now(),
            ),
          );
        },
        onIncomingCallTimeout: (callId, _) async {
          await _finishCall(callId, CallStatus.missed);
          await historyService.update(callId, {'missed': true});
        },
        onIncomingCallCanceled: (callId, _, _) =>
            _finishCall(callId, CallStatus.failed),
      ),
      events: ZegoUIKitPrebuiltCallEvents(
        onCallEnd: (event, defaultAction) async {
          await _finishCall(event.callID, CallStatus.completed);
          defaultAction();
        },
      ),
    );
    _initialized = invitationService.isInit;
  }

  Future<void> dispose() async {
    if (!_initialized) return;
    await invitationService.uninit();
    _initialized = false;
  }

  String validateUserId(String uid) {
    final normalized = uid.trim();
    if (normalized.isEmpty) {
      throw ArgumentError('A Firebase user ID is required for calling.');
    }
    return normalized;
  }
}
