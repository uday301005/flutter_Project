import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/call_model.dart';
import '../services/call_history_service.dart';
import 'auth_provider.dart';

final callHistoryServiceProvider = Provider<CallHistoryService>((ref) {
  return CallHistoryService();
});

final callHistoryProvider = StreamProvider<List<CallModel>>((ref) {
  final uid = ref.watch(authProvider).value?.uid;
  if (uid == null) return Stream.value(const <CallModel>[]);
  return ref.read(callHistoryServiceProvider).watchForUser(uid);
});
