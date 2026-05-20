import 'package:cloud_firestore/cloud_firestore.dart';

class BlockRecord {
  const BlockRecord({
    required this.blockerId,
    required this.blockedUserId,
    required this.createdAt,
  });

  final String blockerId;
  final String blockedUserId;
  final DateTime createdAt;

  String get id => '${blockerId}_$blockedUserId';

  Map<String, dynamic> toMap() {
    return {
      'blockerId': blockerId,
      'blockedUserId': blockedUserId,
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }
}
