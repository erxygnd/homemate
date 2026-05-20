import '../models/app_user.dart';
import '../models/listing.dart';

class CompatibilityResult {
  const CompatibilityResult({required this.score, required this.reasons});

  final int score;
  final List<String> reasons;
}

class CompatibilityService {
  const CompatibilityService();

  CompatibilityResult calculate({
    required AppUser user,
    required Listing listing,
  }) {
    var score = 0;
    final reasons = <String>[];

    final budgetScore = _budgetScore(user, listing);
    score += budgetScore;
    if (budgetScore >= 18) {
      reasons.add('Butceniz bu ilanla uyumlu');
    }

    final locationScore = _locationScore(user, listing);
    score += locationScore;
    if (user.district == listing.district && user.district.isNotEmpty) {
      reasons.add('Ayni ilcede ariyorsunuz');
    } else if (user.city == listing.city && user.city.isNotEmpty) {
      reasons.add('Ayni sehirde ariyorsunuz');
    }

    final cleanlinessScore = _similarityScore(
      user.cleanliness,
      listing.cleanlinessExpectation,
      max: 15,
    );
    score += cleanlinessScore;
    if (cleanlinessScore >= 10) {
      reasons.add('Temizlik beklentiniz benzer');
    }

    final smokingPetScore =
        _smokingScore(user, listing) + _petScore(user, listing);
    score += smokingPetScore;
    if (smokingPetScore >= 10) {
      reasons.add('Sigara ve evcil hayvan tercihleriniz uyumlu');
    }

    final lifestyleScore = _lifestyleScore(user, listing);
    score += lifestyleScore;
    if (lifestyleScore >= 10) {
      reasons.add('Yasam tarzi beklentiniz yakin');
    }

    final genderScore = _genderScore(user, listing);
    score += genderScore;
    if (genderScore == 10) {
      reasons.add('Aranan profil tercihleri size uygun');
    }

    if (reasons.isEmpty) {
      reasons.add('Temel tercihlerinize gore degerlendirildi');
    }

    return CompatibilityResult(
      score: score.clamp(0, 100),
      reasons: reasons.take(5).toList(),
    );
  }

  int _budgetScore(AppUser user, Listing listing) {
    if (user.budgetMax <= 0) {
      return 0;
    }
    if (listing.rent >= user.budgetMin && listing.rent <= user.budgetMax) {
      return 25;
    }
    if (listing.rent <= user.budgetMax * 1.1) {
      return 18;
    }
    if (listing.rent <= user.budgetMax * 1.25) {
      return 10;
    }
    return 0;
  }

  int _locationScore(AppUser user, Listing listing) {
    var score = 0;
    if (user.city == listing.city && user.city.isNotEmpty) {
      score += 10;
    }
    if (user.district == listing.district && user.district.isNotEmpty) {
      score += 7;
    }
    if (user.neighborhood == listing.neighborhood &&
        user.neighborhood.isNotEmpty) {
      score += 3;
    }
    return score;
  }

  int _smokingScore(AppUser user, Listing listing) {
    if (user.smoking == 'Icmem' &&
        listing.smokingRule == 'Evde sigara icilmez') {
      return 8;
    }
    if (listing.smokingRule == 'Balkonda icilebilir' &&
        user.smoking != 'Icerim') {
      return 6;
    }
    if (user.smoking == 'Icerim' &&
        listing.smokingRule != 'Evde sigara icilmez') {
      return 8;
    }
    return 2;
  }

  int _petScore(AppUser user, Listing listing) {
    if (user.petPreference == listing.petRule) {
      return 7;
    }
    if (user.petPreference == 'Farketmez' || listing.petRule == 'Farketmez') {
      return 5;
    }
    return 0;
  }

  int _lifestyleScore(AppUser user, Listing listing) {
    final quietListing =
        listing.guestRule == 'Nadiren' ||
        listing.guestRule == 'Onceden haberleserek';
    if (user.lifestyle == 'Sakin' && quietListing) {
      return 15;
    }
    if (user.lifestyle == 'Sosyal' && listing.guestRule == 'Sik olabilir') {
      return 15;
    }
    if (user.lifestyle == 'Dengeli') {
      return 12;
    }
    return 5;
  }

  int _genderScore(AppUser user, Listing listing) {
    if (listing.preferredGender == 'Farketmez' ||
        listing.preferredGender == user.gender) {
      return 10;
    }
    return 0;
  }

  int _similarityScore(String first, String second, {required int max}) {
    if (first.isEmpty || second.isEmpty) {
      return 0;
    }
    if (first == second) {
      return max;
    }
    if ((first == 'Cok duzenli' && second == 'Duzenli') ||
        (first == 'Duzenli' && second == 'Cok duzenli') ||
        (first == 'Duzenli' && second == 'Esnek') ||
        (first == 'Esnek' && second == 'Duzenli')) {
      return (max * 0.65).round();
    }
    return (max * 0.25).round();
  }
}
