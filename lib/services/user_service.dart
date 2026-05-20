import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../models/app_user.dart';

class UserService {
  UserService({FirebaseFirestore? firestore, FirebaseAuth? firebaseAuth})
    : _firestore = firestore ?? FirebaseFirestore.instance,
      _auth = firebaseAuth ?? FirebaseAuth.instance;

  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  CollectionReference<Map<String, dynamic>> get _users =>
      _firestore.collection('users');

  Stream<AppUser?> watchUser(String uid) {
    return _users.doc(uid).snapshots().map((snapshot) {
      if (!snapshot.exists) {
        return null;
      }
      return AppUser.fromMap(snapshot.id, snapshot.data());
    });
  }

  Future<AppUser?> getUser(String uid) async {
    final snapshot = await _users.doc(uid).get();
    if (!snapshot.exists) {
      return null;
    }
    return AppUser.fromMap(snapshot.id, snapshot.data());
  }

  Future<void> ensureUserDocument(User firebaseUser) async {
    final ref = _users.doc(firebaseUser.uid);
    final snapshot = await ref.get();
    if (snapshot.exists) {
      await ref.set({
        'email': firebaseUser.email,
        'emailVerified': firebaseUser.emailVerified,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return;
    }

    final emptyUser = AppUser.empty(firebaseUser.uid, email: firebaseUser.email)
        .copyWith(
          emailVerified: firebaseUser.emailVerified,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        );
    await ref.set(emptyUser.toMap());
  }

  Future<void> saveProfile(AppUser user) {
    final current = _auth.currentUser;
    final emailVerified = current?.emailVerified ?? user.emailVerified;
    final isVerified = user.phoneVerified && emailVerified && user.hasPhoto;
    return _users
        .doc(user.uid)
        .set(
          user
              .copyWith(
                email: current?.email ?? user.email,
                emailVerified: emailVerified,
                isVerified: isVerified,
                verifiedBadge: isVerified || user.verifiedBadge,
                updatedAt: DateTime.now(),
              )
              .toMap(),
          SetOptions(merge: true),
        );
  }

  Future<void> updateSafetySettings({
    required String uid,
    required bool safeModeOnlyWomen,
    required bool onlyVerifiedMessages,
  }) {
    return _users.doc(uid).set({
      'safeModeOnlyWomen': safeModeOnlyWomen,
      'onlyVerifiedMessages': onlyVerifiedMessages,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> incrementProfileViews(String uid) {
    return _users.doc(uid).set({
      'profileViews': FieldValue.increment(1),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
