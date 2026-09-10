import 'package:flutter/material.dart';
import 'package:zego_uikit/zego_uikit.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';

import '../core/config/zego_config.dart';
import '../models/call_model.dart';
import '../services/call_history_service.dart';

class CallButton extends StatefulWidget {
  const CallButton({
    super.key,
    required this.currentUserId,
    required this.target,
    required this.callType,
  });

  final String currentUserId;
  final ZegoUIKitUser target;
  final CallType callType;

  @override
  State<CallButton> createState() => _CallButtonState();
}

class _CallButtonState extends State<CallButton> {
  late final String _callId =
      '${widget.currentUserId}_${widget.target.id}_${DateTime.now().microsecondsSinceEpoch}';

  Future<bool> _prepareCall() async {
    if (!ZegoConfig.isConfigured) return false;
    await CallHistoryService().create(
      CallModel(
        callId: _callId,
        callerId: widget.currentUserId,
        receiverId: widget.target.id,
        callType: widget.callType,
        status: CallStatus.calling,
        startedAt: DateTime.now(),
      ),
    );
    return true;
  }

  @override
  Widget build(BuildContext context) {
    return ZegoSendCallInvitationButton(
      invitees: [widget.target],
      isVideoCall: widget.callType == CallType.video,
      callID: _callId,
      text: widget.callType == CallType.video ? 'Video' : 'Audio',
      iconVisible: false,
      verticalLayout: false,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      clickableTextColor: Theme.of(context).colorScheme.primary,
      unclickableTextColor: Theme.of(context).disabledColor,
      onWillPressed: _prepareCall,
      onPressed: (code, message, _) {
        if (code != '0') {
          CallHistoryService().update(_callId, {
            'status': CallStatus.failed.name,
            'endedAt': DateTime.now().toIso8601String(),
          });
        }
      },
    );
  }
}
