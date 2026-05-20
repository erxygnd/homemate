import 'package:flutter/material.dart';

import '../models/app_user.dart';
import '../services/user_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.currentUser});

  final AppUser currentUser;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final UserService _userService = UserService();
  late bool _safeModeOnlyWomen;
  late bool _onlyVerifiedMessages;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _safeModeOnlyWomen = widget.currentUser.safeModeOnlyWomen;
    _onlyVerifiedMessages = widget.currentUser.onlyVerifiedMessages;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ayarlar')),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Card(
              child: Column(
                children: [
                  SwitchListTile(
                    value: _safeModeOnlyWomen,
                    onChanged: (value) {
                      setState(() => _safeModeOnlyWomen = value);
                    },
                    title: const Text('Sadece kadin profillerini goster'),
                    subtitle: const Text(
                      'Guvenli mod filtrelemede desteklenir.',
                    ),
                    secondary: const Icon(Icons.shield_outlined),
                  ),
                  const Divider(height: 1),
                  SwitchListTile(
                    value: _onlyVerifiedMessages,
                    onChanged: (value) {
                      setState(() => _onlyVerifiedMessages = value);
                    },
                    title: const Text(
                      'Sadece dogrulanmis kullanicilardan mesaj al',
                    ),
                    secondary: const Icon(Icons.verified_user_outlined),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: ListTile(
                leading: const Icon(Icons.workspace_premium_outlined),
                title: const Text('Premium altyapi'),
                subtitle: Text(
                  widget.currentUser.isPremium
                      ? 'Premium aktif.'
                      : 'Odeme sistemi eklenince ilan one cikarilabilir.',
                ),
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: const Text('Ayarlari kaydet'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    try {
      await _userService.updateSafetySettings(
        uid: widget.currentUser.uid,
        safeModeOnlyWomen: _safeModeOnlyWomen,
        onlyVerifiedMessages: _onlyVerifiedMessages,
      );
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Ayarlar kaydedildi.')));
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Ayarlar kaydedilemedi.')));
      }
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }
}
