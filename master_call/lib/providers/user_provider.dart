import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/user_model.dart';
import 'auth_provider.dart';

final usersProvider = FutureProvider<List<UserModel>>((ref) async {
  final currentUid = ref.watch(authProvider).value?.uid;
  final users = await ref.read(userServiceProvider).getUsers();
  return users.where((user) => user.uid != currentUid).toList();
});

final currentUserProfileProvider = FutureProvider<UserModel?>((ref) async {
  final uid = ref.watch(authProvider).value?.uid;
  if (uid == null) return null;
  return ref.read(userServiceProvider).getUser(uid);
});
