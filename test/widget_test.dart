import 'package:flutter_test/flutter_test.dart';

import 'package:evark_app/models/app_user.dart';
import 'package:evark_app/models/listing.dart';
import 'package:evark_app/services/compatibility_service.dart';

void main() {
  test(
    'compatibility score rewards budget, location, and lifestyle matches',
    () {
      final now = DateTime(2026, 5, 12);
      final user = AppUser(
        uid: 'u1',
        email: 'ayse@example.com',
        name: 'Ayse',
        age: 27,
        gender: 'Kadin',
        userType: 'Calisan',
        city: 'Ankara',
        district: 'Bahcelievler',
        neighborhood: 'Bahcelievler',
        budgetMin: 8000,
        budgetMax: 12000,
        smoking: 'Icmem',
        petPreference: 'Farketmez',
        cleanliness: 'Duzenli',
        sleepSchedule: 'Dengeli',
        guestPreference: 'Onceden haberleserek',
        lifestyle: 'Dengeli',
        bio: 'Sakin ve duzenli bir ev ariyorum.',
        photoUrl: 'https://example.com/photo.jpg',
        phoneVerified: true,
        emailVerified: true,
        isVerified: true,
        isPremium: false,
        safeModeOnlyWomen: false,
        onlyVerifiedMessages: false,
        createdAt: now,
        updatedAt: now,
      );

      final listing = Listing(
        listingId: 'l1',
        ownerId: 'u2',
        listingType: 'Evim var, ev arkadasi ariyorum',
        title: 'Bahcelievlerde esyali oda',
        city: 'Ankara',
        district: 'Bahcelievler',
        neighborhood: 'Bahcelievler',
        rent: 9000,
        deposit: 9000,
        billsIncluded: true,
        furnished: true,
        currentHousemateCount: 1,
        preferredGender: 'Kadin',
        smokingRule: 'Evde sigara icilmez',
        petRule: 'Farketmez',
        guestRule: 'Onceden haberleserek',
        cleanlinessExpectation: 'Duzenli',
        description: 'Acil olmayan, sakin ve guvenli oda.',
        isUrgent: false,
        imageUrls: const ['https://example.com/room.jpg'],
        isActive: true,
        createdAt: now,
        updatedAt: now,
        ownerUserType: 'Calisan',
        ownerGender: 'Kadin',
        ownerVerified: true,
      );

      final result = const CompatibilityService().calculate(
        user: user,
        listing: listing,
      );

      expect(result.score, greaterThanOrEqualTo(85));
      expect(result.reasons, contains('Butceniz bu ilanla uyumlu'));
      expect(result.reasons, contains('Ayni ilcede ariyorsunuz'));
    },
  );
}
