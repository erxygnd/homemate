import 'package:cloud_firestore/cloud_firestore.dart';

class ReportRecord {
  const ReportRecord({
    required this.reportId,
    required this.reporterId,
    required this.reason,
    required this.description,
    required this.createdAt,
    this.reportedUserId,
    this.listingId,
    this.status = 'open',
  });

  final String reportId;
  final String reporterId;
  final String? reportedUserId;
  final String? listingId;
  final String reason;
  final String description;
  final DateTime createdAt;
  final String status;

  Map<String, dynamic> toMap() {
    return {
      'reportId': reportId,
      'reporterId': reporterId,
      'reportedUserId': reportedUserId,
      'listingId': listingId,
      'reason': reason,
      'description': description,
      'createdAt': Timestamp.fromDate(createdAt),
      'status': status,
    };
  }
}
