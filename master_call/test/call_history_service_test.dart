import 'package:flutter_test/flutter_test.dart';
import 'package:master_call/models/call_model.dart';
import 'package:master_call/services/call_history_service.dart';

void main() {
  test('mergeAndSort keeps each call once and sorts newest first', () {
    final older = CallModel(
      callId: 'call-1',
      callerId: 'user-a',
      receiverId: 'user-b',
      callType: CallType.audio,
      status: CallStatus.completed,
      startedAt: DateTime.utc(2024, 1, 1, 10, 0),
      endedAt: DateTime.utc(2024, 1, 1, 10, 5),
      duration: 300,
    );

    final newer = CallModel(
      callId: 'call-2',
      callerId: 'user-b',
      receiverId: 'user-a',
      callType: CallType.video,
      status: CallStatus.rejected,
      startedAt: DateTime.utc(2024, 1, 2, 10, 0),
      duration: 0,
      missed: false,
    );

    final duplicate = CallModel(
      callId: 'call-2',
      callerId: 'user-b',
      receiverId: 'user-a',
      callType: CallType.video,
      status: CallStatus.rejected,
      startedAt: DateTime.utc(2024, 1, 2, 10, 0),
      duration: 0,
      missed: false,
    );

    final merged = CallHistoryService.mergeAndSort([older, newer, duplicate]);

    expect(merged.length, 2);
    expect(merged.first.callId, 'call-2');
    expect(merged.last.callId, 'call-1');
  });
}
