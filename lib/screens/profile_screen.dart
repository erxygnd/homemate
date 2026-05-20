import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../constants/app_theme.dart';
import '../models/app_user.dart';
import '../utils/formatters.dart';
import '../widgets/app_badge.dart';
import '../widgets/verified_badge.dart';
import 'profile_setup_screen.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key, required this.currentUser});

  final AppUser currentUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil'),
        actions: [
          IconButton(
            tooltip: 'Ayarlar',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => SettingsScreen(currentUser: currentUser),
                ),
              );
            },
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 38,
                    backgroundImage: currentUser.photoUrl.isEmpty
                        ? null
                        : NetworkImage(currentUser.photoUrl),
                    child: currentUser.photoUrl.isEmpty
                        ? const Icon(Icons.person_outline_rounded)
                        : null,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentUser.name,
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${currentUser.age} yas / ${currentUser.userType}',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: AppTheme.mutedText),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            if (currentUser.displayVerifiedBadge)
                              const VerifiedBadge(),
                            if (currentUser.isPremium)
                              const AppBadge(
                                label: 'Premium',
                                icon: Icons.workspace_premium_rounded,
                                color: AppTheme.warning,
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _InfoCard(
            title: 'Konum ve butce',
            rows: [
              _InfoRow('Sehir', currentUser.city),
              _InfoRow('Ilce', currentUser.district),
              _InfoRow('Mahalle', currentUser.neighborhood),
              _InfoRow(
                'Butce',
                '${formatMoney(currentUser.budgetMin)} - '
                    '${formatMoney(currentUser.budgetMax)}',
              ),
            ],
          ),
          const SizedBox(height: 12),
          _InfoCard(
            title: 'Yasam tarzi',
            rows: [
              _InfoRow('Profil tipi', currentUser.lifestyle),
              _InfoRow('Temizlik', currentUser.cleanliness),
              _InfoRow('Uyku', currentUser.sleepSchedule),
              _InfoRow('Sigara', currentUser.smoking),
              _InfoRow('Evcil hayvan', currentUser.petPreference),
              _InfoRow('Misafir', currentUser.guestPreference),
            ],
          ),
          const SizedBox(height: 12),
          _InfoCard(
            title: 'Guven',
            rows: [
              _InfoRow(
                'Telefon',
                currentUser.phoneVerified ? 'Dogrulandi' : 'Bekliyor',
              ),
              _InfoRow(
                'Email',
                currentUser.emailVerified ? 'Dogrulandi' : 'Bekliyor',
              ),
              _InfoRow(
                'Profil fotografi',
                currentUser.hasPhoto ? 'Var' : 'Yok',
              ),
              _InfoRow('Profil goruntulenme', '${currentUser.profileViews}'),
            ],
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Text(currentUser.bio),
            ),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ProfileSetupScreen(initialUser: currentUser),
                ),
              );
            },
            icon: const Icon(Icons.edit_outlined),
            label: const Text('Profili duzenle'),
          ),
          const SizedBox(height: 10),
          OutlinedButton.icon(
            onPressed: () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout_rounded),
            label: const Text('Cikis yap'),
          ),
        ],
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.rows});

  final String title;
  final List<_InfoRow> rows;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            for (final row in rows)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(child: Text(row.label)),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        row.value,
                        textAlign: TextAlign.end,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow {
  const _InfoRow(this.label, this.value);

  final String label;
  final String value;
}
