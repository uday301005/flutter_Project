import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/call_model.dart';

class CallHistoryService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _calls =>
      _firestore.collection('calls');

  static List<CallModel> mergeAndSort(Iterable<CallModel> calls) {
    final merged = <String, CallModel>{};
    for (final call in calls) {
      merged.putIfAbsent(call.callId, () => call);
    }
    final items = merged.values.toList();
    items.sort((a, b) => b.startedAt.compareTo(a.startedAt));
    return items;
  }

  Future<void> create(CallModel call) async {
    await _calls.doc(call.callId).set(call.toMap());
  }

  Future<void> update(String callId, Map<String, dynamic> values) async {
    await _calls.doc(callId).set(values, SetOptions(merge: true));
  }

  Future<List<CallModel>> getForUser(String uid) async {
    final snapshots = await Future.wait([
      _calls
          .where('callerId', isEqualTo: uid)
          .orderBy('startedAt', descending: true)
          .get(),
      _calls
          .where('receiverId', isEqualTo: uid)
          .orderBy('startedAt', descending: true)
          .get(),
    ]);

    final calls = <CallModel>[];
    for (final snapshot in snapshots) {
      calls.addAll(
        snapshot.docs.map((doc) => CallModel.fromMap(doc.data())).toList(),
      );
    }

    return mergeAndSort(calls);
  }

  Stream<List<CallModel>> watchForUser(String uid) {
    final callerStream = _calls
        .where('callerId', isEqualTo: uid)
        .orderBy('startedAt', descending: true)
        .snapshots();
    final receiverStream = _calls
        .where('receiverId', isEqualTo: uid)
        .orderBy('startedAt', descending: true)
        .snapshots();

    return Stream.multi((sink) {
      final subscriptions = <StreamSubscription<dynamic>>[];
      final values = <List<CallModel>>[<CallModel>[], <CallModel>[]];

      void emit() {
        final merged = mergeAndSort([...values[0], ...values[1]]);
        sink.add(merged);
      }

      subscriptions.add(
        callerStream.listen(
          (snapshot) {
            values[0] = snapshot.docs
                .map((doc) => CallModel.fromMap(doc.data()))
                .toList();
            emit();
          },
          onError: (Object error, StackTrace stackTrace) {
            sink.addError(error, stackTrace);
          },
        ),
      );

      subscriptions.add(
        receiverStream.listen(
          (snapshot) {
            values[1] = snapshot.docs
                .map((doc) => CallModel.fromMap(doc.data()))
                .toList();
            emit();
          },
          onError: (Object error, StackTrace stackTrace) {
            sink.addError(error, stackTrace);
          },
        ),
      );

      sink.onCancel = () async {
        for (final subscription in subscriptions) {
          await subscription.cancel();
        }
      };
    });
  }
}
