import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/app_user.dart';
import '../models/listing.dart';
import '../models/listing_filter.dart';

class ListingService {
  ListingService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _listings =>
      _firestore.collection('listings');

  Stream<List<Listing>> watchListings({
    ListingFilter filter = const ListingFilter(),
    AppUser? currentUser,
  }) {
    Query<Map<String, dynamic>> query = _listings
        .where('isActive', isEqualTo: true)
        .orderBy('createdAt', descending: true)
        .limit(80);

    return query.snapshots().map((snapshot) {
      final listings = snapshot.docs
          .map((doc) => Listing.fromMap(doc.id, doc.data()))
          .where((listing) => _matchesFilter(listing, filter, currentUser))
          .toList();

      listings.sort((a, b) {
        final boosted = _rank(b).compareTo(_rank(a));
        if (boosted != 0) {
          return boosted;
        }
        return b.createdAt.compareTo(a.createdAt);
      });
      return listings;
    });
  }

  Future<Listing?> getListing(String listingId) async {
    final snapshot = await _listings.doc(listingId).get();
    if (!snapshot.exists) {
      return null;
    }
    return Listing.fromMap(snapshot.id, snapshot.data()!);
  }

  Future<String> createListing(Listing listing, AppUser owner) async {
    final ref = listing.listingId.isEmpty
        ? _listings.doc()
        : _listings.doc(listing.listingId);
    final now = DateTime.now();
    final withId = listing.copyWith(
      listingId: ref.id,
      ownerId: owner.uid,
      ownerUserType: owner.userType,
      ownerGender: owner.gender,
      ownerVerified: owner.displayVerifiedBadge,
      createdAt: listing.listingId.isEmpty ? now : listing.createdAt,
      updatedAt: now,
    );
    await ref.set(withId.toMap(), SetOptions(merge: true));
    return ref.id;
  }

  bool _matchesFilter(
    Listing listing,
    ListingFilter filter,
    AppUser? currentUser,
  ) {
    if (currentUser?.safeModeOnlyWomen == true &&
        listing.ownerGender != 'Kadin') {
      return false;
    }
    if (filter.city != null && listing.city != filter.city) {
      return false;
    }
    if (filter.district != null && listing.district != filter.district) {
      return false;
    }
    if (filter.neighborhood != null &&
        listing.neighborhood != filter.neighborhood) {
      return false;
    }
    if (filter.maxRent != null && listing.rent > filter.maxRent!) {
      return false;
    }
    if (filter.userType != null && listing.ownerUserType != filter.userType) {
      return false;
    }
    if (filter.smokingPreference != null &&
        listing.smokingRule != filter.smokingPreference) {
      return false;
    }
    if (filter.petPreference != null &&
        listing.petRule != filter.petPreference) {
      return false;
    }
    if (filter.genderPreference != null &&
        listing.preferredGender != filter.genderPreference &&
        listing.preferredGender != 'Farketmez') {
      return false;
    }
    if (filter.onlyVerified && !listing.ownerVerified) {
      return false;
    }
    if (filter.onlyUrgent && !listing.isUrgent) {
      return false;
    }
    if (filter.listingType != null &&
        listing.listingType != filter.listingType) {
      return false;
    }
    return true;
  }

  int _rank(Listing listing) {
    var rank = 0;
    if (listing.isBoosted) {
      rank += 3;
    }
    if (listing.isUrgent) {
      rank += 2;
    }
    return rank;
  }
}
