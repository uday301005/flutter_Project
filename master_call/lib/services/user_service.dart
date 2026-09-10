import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

import '../models/user_model.dart';

class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> createUser(UserModel user) async {
    debugPrint('FIRESTORE CREATE STARTED');
    debugPrint('UID: ${user.uid}');

    await _firestore.collection('users').doc(user.uid).set(user.toMap());

    debugPrint('FIRESTORE CREATE SUCCESS');
  }

  Future<UserModel?> getUser(String uid) async {
    final document = await _firestore.collection('users').doc(uid).get();

    if (!document.exists) {
      return null;
    }

    return UserModel.fromMap(document.data()!);
  }

  Future<List<UserModel>> getUsers() async {
    final snapshot = await _firestore.collection('users').get();

    return snapshot.docs.map((document) {
      return UserModel.fromMap(document.data());
    }).toList();
  }

  Future<void> updateUser(UserModel user) async {
    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(user.toMap(), SetOptions(merge: true));
  }
}
