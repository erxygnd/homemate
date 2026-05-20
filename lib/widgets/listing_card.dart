import 'package:flutter/material.dart';

import '../constants/app_theme.dart';
import '../models/app_user.dart';
import '../models/listing.dart';
import '../services/compatibility_service.dart';
import '../utils/formatters.dart';
import 'app_badge.dart';
import 'verified_badge.dart';

class ListingCard extends StatelessWidget {
  const ListingCard({
    super.key,
    required this.listing,
    required this.currentUser,
    required this.onTap,
  });

  final Listing listing;
  final AppUser currentUser;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final result = const CompatibilityService().calculate(
      user: currentUser,
      listing: listing,
    );

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ListingImage(
                url: listing.imageUrls.isEmpty ? null : listing.imageUrls.first,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            listing.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.w900),
                          ),
                        ),
                        const SizedBox(width: 8),
                        _ScorePill(score: result.score),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${listing.city} / ${listing.district} / ${listing.neighborhood}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.mutedText,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Kira: ${formatMoney(listing.rent)}',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w900,
                        color: AppTheme.primaryDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${listing.ownerUserType ?? 'Profil'} / '
                      '${listing.ownerVerified ? 'Dogrulanmis Profil' : 'Profil'}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppTheme.mutedText,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        if (listing.ownerVerified)
                          const VerifiedBadge(compact: true),
                        if (listing.isUrgent)
                          const AppBadge(
                            label: 'Acil',
                            icon: Icons.priority_high_rounded,
                            color: AppTheme.warning,
                          ),
                        if (listing.furnished)
                          const AppBadge(
                            label: 'Esyali',
                            icon: Icons.chair_rounded,
                            color: AppTheme.primary,
                          ),
                        if (listing.billsIncluded)
                          const AppBadge(
                            label: 'Faturalar dahil',
                            icon: Icons.receipt_long_rounded,
                            color: AppTheme.success,
                          ),
                      ],
                    ),
                    if (listing.description.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        listing.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ListingImage extends StatelessWidget {
  const _ListingImage({this.url});

  final String? url;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(10),
      child: SizedBox(
        width: 92,
        height: 116,
        child: url == null || url!.isEmpty
            ? const ColoredBox(
                color: Color(0xffe2e8f0),
                child: Icon(Icons.apartment_rounded, color: AppTheme.primary),
              )
            : Image.network(
                url!,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const ColoredBox(
                  color: Color(0xffe2e8f0),
                  child: Icon(Icons.apartment_rounded, color: AppTheme.primary),
                ),
              ),
      ),
    );
  }
}

class _ScorePill extends StatelessWidget {
  const _ScorePill({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xffdcfce7),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        child: Text(
          '%$score uyumlu',
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: const Color(0xff166534),
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}
