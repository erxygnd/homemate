import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../models/report_record.dart';
import '../services/report_service.dart';

class ReportUserScreen extends StatefulWidget {
  const ReportUserScreen({
    super.key,
    required this.currentUser,
    this.reportedUserId,
    this.listingId,
    this.initialReason,
  });

  final AppUser currentUser;
  final String? reportedUserId;
  final String? listingId;
  final String? initialReason;

  @override
  State<ReportUserScreen> createState() => _ReportUserScreenState();
}

class _ReportUserScreenState extends State<ReportUserScreen> {
  final _descriptionController = TextEditingController();
  final _reportService = ReportService();
  bool _saving = false;
  late String _reason;

  static const List<String> _reasons = [
    'Sahte ilan bildir',
    'Kullaniciyi bildir',
    'Sikayet et',
    'Uygunsuz mesaj',
    'Guvenlik endisesi',
  ];

  @override
  void initState() {
    super.initState();
    _reason = _reasons.contains(widget.initialReason)
        ? widget.initialReason!
        : _reasons.first;
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Bildir')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Guvenlik bildirimi',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: _reason,
                      decoration: const InputDecoration(
                        labelText: 'Sebep',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      items: [
                        for (final reason in _reasons)
                          DropdownMenuItem(value: reason, child: Text(reason)),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() => _reason = value);
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _descriptionController,
                      minLines: 5,
                      maxLines: 8,
                      decoration: const InputDecoration(
                        labelText: 'Aciklama',
                        alignLabelWithHint: true,
                        prefixIcon: Icon(Icons.notes_outlined),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _saving ? null : _submit,
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.send_outlined),
              label: const Text('Bildirimi gonder'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_descriptionController.text.trim().length < 8) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Kisa bir aciklama ekle.')));
      return;
    }
    setState(() => _saving = true);
    try {
      await _reportService.submitReport(
        ReportRecord(
          reportId: '',
          reporterId: widget.currentUser.uid,
          reportedUserId: widget.reportedUserId,
          listingId: widget.listingId,
          reason: _reason,
          description: _descriptionController.text.trim(),
          createdAt: DateTime.now(),
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Bildirim alindi.')));
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Bildirim gonderilemedi.')),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }
}
