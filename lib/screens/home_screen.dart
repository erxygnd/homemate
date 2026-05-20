import 'package:flutter/material.dart';

import '../constants/app_theme.dart';
import '../models/app_user.dart';
import '../models/listing.dart';
import '../models/listing_filter.dart';
import '../services/block_service.dart';
import '../services/listing_service.dart';
import '../widgets/empty_state.dart';
import '../widgets/listing_card.dart';
import 'chat_list_screen.dart';
import 'create_listing_screen.dart';
import 'filter_screen.dart';
import 'listing_detail_screen.dart';
import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.currentUser});

  final AppUser currentUser;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ListingService _listingService = ListingService();
  final BlockService _blockService = BlockService();
  ListingFilter _filter = const ListingFilter();
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      _ListingsTab(
        currentUser: widget.currentUser,
        filter: _filter,
        listingService: _listingService,
        blockService: _blockService,
        onFilter: _openFilters,
        onOpenListing: _openListing,
      ),
      ChatListScreen(currentUser: widget.currentUser),
      ProfileScreen(currentUser: widget.currentUser),
    ];

    return Scaffold(
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) =>
            setState(() => _selectedIndex = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Ilanlar',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Mesajlar',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Profil',
          ),
        ],
      ),
      floatingActionButton: _selectedIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _openCreateListing,
              icon: const Icon(Icons.add_home_work_rounded),
              label: const Text('Ilan olustur'),
            )
          : null,
    );
  }

  Future<void> _openFilters() async {
    final result = await Navigator.of(context).push<ListingFilter>(
      MaterialPageRoute(builder: (_) => FilterScreen(initialFilter: _filter)),
    );
    if (result != null && mounted) {
      setState(() => _filter = result);
    }
  }

  Future<void> _openCreateListing() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CreateListingScreen(currentUser: widget.currentUser),
      ),
    );
  }

  void _openListing(Listing listing) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ListingDetailScreen(
          listing: listing,
          currentUser: widget.currentUser,
        ),
      ),
    );
  }
}

class _ListingsTab extends StatelessWidget {
  const _ListingsTab({
    required this.currentUser,
    required this.filter,
    required this.listingService,
    required this.blockService,
    required this.onFilter,
    required this.onOpenListing,
  });

  final AppUser currentUser;
  final ListingFilter filter;
  final ListingService listingService;
  final BlockService blockService;
  final VoidCallback onFilter;
  final ValueChanged<Listing> onOpenListing;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('EvArk'),
        actions: [
          IconButton(
            tooltip: 'Filtrele',
            onPressed: onFilter,
            icon: Badge(
              isLabelVisible: !filter.isEmpty,
              child: const Icon(Icons.tune_rounded),
            ),
          ),
        ],
      ),
      body: StreamBuilder<List<String>>(
        stream: blockService.watchBlockedUserIds(currentUser.uid),
        builder: (context, blockSnapshot) {
          final blockedIds = blockSnapshot.data ?? const <String>[];
          return StreamBuilder<List<Listing>>(
            stream: listingService.watchListings(
              filter: filter,
              currentUser: currentUser,
            ),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snapshot.hasError) {
                return EmptyState(
                  icon: Icons.error_outline_rounded,
                  title: 'Ilanlar yuklenemedi',
                  message:
                      'Firestore index veya baglanti ayarlarini kontrol et.',
                  action: OutlinedButton.icon(
                    onPressed: onFilter,
                    icon: const Icon(Icons.tune_rounded),
                    label: const Text('Filtreleri ac'),
                  ),
                );
              }
              final listings = (snapshot.data ?? const <Listing>[])
                  .where((listing) => !blockedIds.contains(listing.ownerId))
                  .toList();
              if (listings.isEmpty) {
                return EmptyState(
                  icon: Icons.apartment_rounded,
                  title: 'Uygun ilan bulunamadi',
                  message: filter.isEmpty
                      ? 'Ilk ilani olusturarak pazaryerini baslatabilirsin.'
                      : 'Filtreleri genisleterek daha fazla ilan gorebilirsin.',
                  action: filter.isEmpty
                      ? null
                      : OutlinedButton.icon(
                          onPressed: onFilter,
                          icon: const Icon(Icons.tune_rounded),
                          label: const Text('Filtreleri duzenle'),
                        ),
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                itemCount: listings.length + 1,
                separatorBuilder: (_, _) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  if (index == 0) {
                    return _HomePromise(user: currentUser);
                  }
                  final listing = listings[index - 1];
                  return ListingCard(
                    listing: listing,
                    currentUser: currentUser,
                    onTap: () => onOpenListing(listing),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}

class _HomePromise extends StatelessWidget {
  const _HomePromise({required this.user});

  final AppUser user;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xffe0f2fe),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xffbae6fd)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            const Icon(Icons.shield_outlined, color: AppTheme.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                '${user.city} icin guvenli, sade ve uyum odakli eslesmeler.',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.primaryDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
