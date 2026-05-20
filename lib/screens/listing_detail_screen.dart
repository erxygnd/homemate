import 'package:flutter/material.dart';

import '../constants/app_theme.dart';
import '../models/app_user.dart';
import '../models/listing.dart';
import '../services/block_service.dart';
import '../services/chat_service.dart';
import '../services/compatibility_service.dart';
import '../services/user_service.dart';
import '../utils/formatters.dart';
import '../widgets/app_badge.dart';
import '../widgets/empty_state.dart';
import '../widgets/verified_badge.dart';
import 'chat_detail_screen.dart';
import 'report_user_screen.dart';

class ListingDetailScreen extends StatefulWidget {
  const ListingDetailScreen({
    super.key,
    required this.listing,
    required this.currentUser,
  });

  final Listing listing;
  final AppUser currentUser;

  @override
  State<ListingDetailScreen> createState() => _ListingDetailScreenState();
}

class _ListingDetailScreenState extends State<ListingDetailScreen> {
  final UserService _userService = UserService();
  final ChatService _chatService = ChatService();
  final BlockService _blockService = BlockService();
  late Future<AppUser?> _ownerFuture;
  bool _startingChat = false;

  @override
  void initState() {
    super.initState();
    _ownerFuture = _loadOwner();
  }

  @override
  Widget build(BuildContext context) {
    final compatibility = const CompatibilityService().calculate(
      user: widget.currentUser,
      listing: widget.listing,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Ilan detayi'),
        actions: [
          PopupMenuButton<String>(
            onSelected: _handleMenu,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'report',
                child: ListTile(
                  leading: Icon(Icons.flag_outlined),
                  title: Text('Sikayet et'),
                ),
              ),
              PopupMenuItem(
                value: 'block',
                child: ListTile(
                  leading: Icon(Icons.block_rounded),
                  title: Text('Engelle'),
                ),
              ),
            ],
          ),
        ],
      ),
      body: FutureBuilder<AppUser?>(
        future: _ownerFuture,
        builder: (context, snapshot) {
          final owner = snapshot.data;
          return ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
            children: [
              _PhotoGallery(urls: widget.listing.imageUrls),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.listing.title,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          '${widget.listing.neighborhood} / '
                          '${widget.listing.district} / ${widget.listing.city}',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppTheme.mutedText),
                        ),
                      ],
                    ),
                  ),
                  _ScoreCircle(score: compatibility.score),
                ],
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (widget.listing.isUrgent)
                    const AppBadge(
                      label: 'Acil',
                      icon: Icons.priority_high_rounded,
                      color: AppTheme.warning,
                    ),
                  if (widget.listing.furnished)
                    const AppBadge(
                      label: 'Esyali',
                      icon: Icons.chair_rounded,
                      color: AppTheme.primary,
                    ),
                  if (widget.listing.billsIncluded)
                    const AppBadge(
                      label: 'Faturalar dahil',
                      icon: Icons.receipt_long_rounded,
                      color: AppTheme.success,
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _InfoGrid(listing: widget.listing),
              const SizedBox(height: 16),
              _RulesCard(listing: widget.listing),
              const SizedBox(height: 16),
              _WhyMatched(reasons: compatibility.reasons),
              const SizedBox(height: 16),
              _OwnerCard(owner: owner, listing: widget.listing),
              const SizedBox(height: 16),
              _Description(text: widget.listing.description),
            ],
          );
        },
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _startingChat ? null : _startChat,
                  icon: _startingChat
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.chat_bubble_outline_rounded),
                  label: const Text('Mesaj gonder'),
                ),
              ),
              const SizedBox(width: 10),
              IconButton.outlined(
                tooltip: 'Sahte ilan bildir',
                onPressed: () => _openReport(reason: 'Sahte ilan bildir'),
                icon: const Icon(Icons.flag_outlined),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<AppUser?> _loadOwner() async {
    final owner = await _userService.getUser(widget.listing.ownerId);
    await _userService.incrementProfileViews(widget.listing.ownerId);
    return owner;
  }

  Future<void> _startChat() async {
    if (widget.currentUser.uid == widget.listing.ownerId) {
      _showMessage('Kendi ilanin icin mesaj baslatamazsin.');
      return;
    }
    setState(() => _startingChat = true);
    try {
      final owner = await _ownerFuture;
      if (owner?.onlyVerifiedMessages == true &&
          !widget.currentUser.displayVerifiedBadge) {
        _showMessage(
          'Bu kullanici sadece dogrulanmis profillerden mesaj aliyor.',
        );
        return;
      }
      final thread = await _chatService.startChat(
        currentUserId: widget.currentUser.uid,
        otherUserId: widget.listing.ownerId,
        listingId: widget.listing.listingId,
      );
      if (!mounted) {
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => ChatDetailScreen(
            chatId: thread.chatId,
            currentUser: widget.currentUser,
            otherUserId: widget.listing.ownerId,
            title: owner?.name ?? 'Ilan sahibi',
          ),
        ),
      );
    } catch (_) {
      _showMessage('Mesajlasma baslatilamadi.');
    } finally {
      if (mounted) {
        setState(() => _startingChat = false);
      }
    }
  }

  Future<void> _handleMenu(String value) async {
    if (value == 'report') {
      _openReport(reason: 'Kullaniciyi bildir');
      return;
    }
    if (value == 'block') {
      await _blockService.blockUser(
        blockerId: widget.currentUser.uid,
        blockedUserId: widget.listing.ownerId,
      );
      _showMessage('Kullanici engellendi.');
      if (mounted) {
        Navigator.of(context).pop();
      }
    }
  }

  void _openReport({required String reason}) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ReportUserScreen(
          currentUser: widget.currentUser,
          reportedUserId: widget.listing.ownerId,
          listingId: widget.listing.listingId,
          initialReason: reason,
        ),
      ),
    );
  }

  void _showMessage(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}

class _PhotoGallery extends StatelessWidget {
  const _PhotoGallery({required this.urls});

  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    if (urls.isEmpty) {
      return const SizedBox(
        height: 220,
        child: EmptyState(
          icon: Icons.apartment_rounded,
          title: 'Fotograf yok',
          message: 'Bu ilan henuz fotograf eklememis.',
        ),
      );
    }
    return SizedBox(
      height: 230,
      child: PageView.builder(
        itemCount: urls.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                urls[index],
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: Color(0xffe2e8f0),
                  child: Icon(Icons.apartment_rounded, size: 48),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ScoreCircle extends StatelessWidget {
  const _ScoreCircle({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Color(0xffdcfce7),
      ),
      child: SizedBox.square(
        dimension: 72,
        child: Center(
          child: Text(
            '%$score\nuyumlu',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: const Color(0xff166534),
              fontWeight: FontWeight.w900,
            ),
          ),
        ),
      ),
    );
  }
}

class _InfoGrid extends StatelessWidget {
  const _InfoGrid({required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _InfoTile(
              icon: Icons.payments_outlined,
              title: 'Kira',
              value: formatMoney(listing.rent),
            ),
            _InfoTile(
              icon: Icons.account_balance_wallet_outlined,
              title: 'Depozito',
              value: formatMoney(listing.deposit),
            ),
            _InfoTile(
              icon: Icons.groups_2_outlined,
              title: 'Evdeki kisi',
              value: '${listing.currentHousemateCount}',
            ),
            _InfoTile(
              icon: Icons.swap_horiz_rounded,
              title: 'Ilan tipi',
              value: listing.listingType,
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 150,
      child: Row(
        children: [
          Icon(icon, color: AppTheme.primary),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: Theme.of(
                    context,
                  ).textTheme.labelSmall?.copyWith(color: AppTheme.mutedText),
                ),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RulesCard extends StatelessWidget {
  const _RulesCard({required this.listing});

  final Listing listing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Ev kurallari',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 10),
            _Rule(label: 'Sigara', value: listing.smokingRule),
            _Rule(label: 'Evcil hayvan', value: listing.petRule),
            _Rule(label: 'Misafir', value: listing.guestRule),
            _Rule(label: 'Temizlik', value: listing.cleanlinessExpectation),
            _Rule(label: 'Aranan cinsiyet', value: listing.preferredGender),
          ],
        ),
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(child: Text(label)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}

class _WhyMatched extends StatelessWidget {
  const _WhyMatched({required this.reasons});

  final List<String> reasons;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Neden eslestiniz?',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            for (final reason in reasons)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_rounded,
                      size: 18,
                      color: AppTheme.success,
                    ),
                    const SizedBox(width: 8),
                    Expanded(child: Text(reason)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _OwnerCard extends StatelessWidget {
  const _OwnerCard({required this.owner, required this.listing});

  final AppUser? owner;
  final Listing listing;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(
              radius: 28,
              backgroundImage: owner?.photoUrl.isNotEmpty == true
                  ? NetworkImage(owner!.photoUrl)
                  : null,
              child: owner?.photoUrl.isNotEmpty == true
                  ? null
                  : const Icon(Icons.person_outline_rounded),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    owner?.name ?? 'Ilan sahibi',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    '${owner?.userType ?? listing.ownerUserType ?? 'Profil'}'
                    ' / Telefon gizli',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppTheme.mutedText),
                  ),
                ],
              ),
            ),
            if (owner?.displayVerifiedBadge == true || listing.ownerVerified)
              const VerifiedBadge(compact: true),
          ],
        ),
      ),
    );
  }
}

class _Description extends StatelessWidget {
  const _Description({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Aciklama',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 8),
            Text(text),
          ],
        ),
      ),
    );
  }
}
