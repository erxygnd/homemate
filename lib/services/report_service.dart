import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/report_record.dart';

class ReportService {
  ReportService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  Future<void> submitReport(ReportRecord report) {
    final ref = report.reportId.isEmpty
        ? _firestore.collection('reports').doc()
        : _firestore.collection('reports').doc(report.reportId);
    final withId = ReportRecord(
      reportId: ref.id,
      reporterId: report.reporterId,
      reportedUserId: report.reportedUserId,
      listingId: report.listingId,
      reason: report.reason,
      description: report.description,
      createdAt: report.createdAt,
      status: report.status,
    );
    return ref.set(withId.toMap());
  }
}
