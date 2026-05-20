import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/block_record.dart';

class BlockService {
  BlockService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _blocks =>
      _firestore.collection('blocks');

  Future<void> blockUser({
    required String blockerId,
    required String blockedUserId,
  }) {
    final record = BlockRecord(
      blockerId: blockerId,
      blockedUserId: blockedUserId,
      createdAt: DateTime.now(),
    );
    return _blocks.doc(record.id).set(record.toMap());
  }

  Future<void> unblockUser({
    required String blockerId,
    required String blockedUserId,
  }) {
    return _blocks.doc('${blockerId}_$blockedUserId').delete();
  }

  Stream<List<String>> watchBlockedUserIds(String blockerId) {
    return _blocks
        .where('blockerId', isEqualTo: blockerId)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs
              .map((doc) => doc.data()['blockedUserId'] as String? ?? '')
              .where((id) => id.isNotEmpty)
              .toList(),
        );
  }
}
