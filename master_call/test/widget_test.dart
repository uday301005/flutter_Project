import 'package:flutter_test/flutter_test.dart';
import 'package:master_call/models/call_model.dart';

void main() {
  test('call records include both participants', () {
    final call = CallModel(
      callId: 'call-1',
      callerId: 'caller',
      receiverId: 'receiver',
      callType: CallType.audio,
      status: CallStatus.calling,
      startedAt: DateTime.utc(2026, 1, 1),
    );

    expect(call.toMap()['participantIds'], ['caller', 'receiver']);
  });
}
