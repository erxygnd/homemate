import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/formatters.dart';

class Listing {
  const Listing({
    required this.listingId,
    required this.ownerId,
    required this.listingType,
    required this.title,
    required this.city,
    required this.district,
    required this.neighborhood,
    required this.rent,
    required this.deposit,
    required this.billsIncluded,
    required this.furnished,
    required this.currentHousemateCount,
    required this.preferredGender,
    required this.smokingRule,
    required this.petRule,
    required this.guestRule,
    required this.cleanlinessExpectation,
    required this.description,
    required this.isUrgent,
    required this.imageUrls,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
    this.boostedUntil,
    this.ownerUserType,
    this.ownerGender,
    this.ownerVerified = false,
  });

  final String listingId;
  final String ownerId;
  final String listingType;
  final String title;
  final String city;
  final String district;
  final String neighborhood;
  final int rent;
  final int deposit;
  final bool billsIncluded;
  final bool furnished;
  final int currentHousemateCount;
  final String preferredGender;
  final String smokingRule;
  final String petRule;
  final String guestRule;
  final String cleanlinessExpectation;
  final String description;
  final bool isUrgent;
  final List<String> imageUrls;
  final bool isActive;
  final DateTime? boostedUntil;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String? ownerUserType;
  final String? ownerGender;
  final bool ownerVerified;

  bool get isBoosted {
    final until = boostedUntil;
    return until != null && until.isAfter(DateTime.now());
  }

  Listing copyWith({
    String? listingId,
    String? ownerId,
    String? listingType,
    String? title,
    String? city,
    String? district,
    String? neighborhood,
    int? rent,
    int? deposit,
    bool? billsIncluded,
    bool? furnished,
    int? currentHousemateCount,
    String? preferredGender,
    String? smokingRule,
    String? petRule,
    String? guestRule,
    String? cleanlinessExpectation,
    String? description,
    bool? isUrgent,
    List<String>? imageUrls,
    bool? isActive,
    DateTime? boostedUntil,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? ownerUserType,
    String? ownerGender,
    bool? ownerVerified,
  }) {
    return Listing(
      listingId: listingId ?? this.listingId,
      ownerId: ownerId ?? this.ownerId,
      listingType: listingType ?? this.listingType,
      title: title ?? this.title,
      city: city ?? this.city,
      district: district ?? this.district,
      neighborhood: neighborhood ?? this.neighborhood,
      rent: rent ?? this.rent,
      deposit: deposit ?? this.deposit,
      billsIncluded: billsIncluded ?? this.billsIncluded,
      furnished: furnished ?? this.furnished,
      currentHousemateCount:
          currentHousemateCount ?? this.currentHousemateCount,
      preferredGender: preferredGender ?? this.preferredGender,
      smokingRule: smokingRule ?? this.smokingRule,
      petRule: petRule ?? this.petRule,
      guestRule: guestRule ?? this.guestRule,
      cleanlinessExpectation:
          cleanlinessExpectation ?? this.cleanlinessExpectation,
      description: description ?? this.description,
      isUrgent: isUrgent ?? this.isUrgent,
      imageUrls: imageUrls ?? this.imageUrls,
      isActive: isActive ?? this.isActive,
      boostedUntil: boostedUntil ?? this.boostedUntil,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      ownerUserType: ownerUserType ?? this.ownerUserType,
      ownerGender: ownerGender ?? this.ownerGender,
      ownerVerified: ownerVerified ?? this.ownerVerified,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'listingId': listingId,
      'ownerId': ownerId,
      'listingType': listingType,
      'title': title,
      'city': city,
      'district': district,
      'neighborhood': neighborhood,
      'rent': rent,
      'deposit': deposit,
      'billsIncluded': billsIncluded,
      'furnished': furnished,
      'currentHousemateCount': currentHousemateCount,
      'preferredGender': preferredGender,
      'smokingRule': smokingRule,
      'petRule': petRule,
      'guestRule': guestRule,
      'cleanlinessExpectation': cleanlinessExpectation,
      'description': description,
      'isUrgent': isUrgent,
      'imageUrls': imageUrls,
      'isActive': isActive,
      'boostedUntil': boostedUntil == null
          ? null
          : Timestamp.fromDate(boostedUntil!),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'ownerUserType': ownerUserType,
      'ownerGender': ownerGender,
      'ownerVerified': ownerVerified,
    };
  }

  factory Listing.fromMap(String id, Map<String, dynamic> data) {
    final now = DateTime.now();
    return Listing(
      listingId: data['listingId'] as String? ?? id,
      ownerId: data['ownerId'] as String? ?? '',
      listingType: data['listingType'] as String? ?? '',
      title: data['title'] as String? ?? '',
      city: data['city'] as String? ?? '',
      district: data['district'] as String? ?? '',
      neighborhood: data['neighborhood'] as String? ?? '',
      rent: (data['rent'] as num?)?.toInt() ?? 0,
      deposit: (data['deposit'] as num?)?.toInt() ?? 0,
      billsIncluded: data['billsIncluded'] as bool? ?? false,
      furnished: data['furnished'] as bool? ?? false,
      currentHousemateCount:
          (data['currentHousemateCount'] as num?)?.toInt() ?? 0,
      preferredGender: data['preferredGender'] as String? ?? 'Farketmez',
      smokingRule: data['smokingRule'] as String? ?? '',
      petRule: data['petRule'] as String? ?? '',
      guestRule: data['guestRule'] as String? ?? '',
      cleanlinessExpectation: data['cleanlinessExpectation'] as String? ?? '',
      description: data['description'] as String? ?? '',
      isUrgent: data['isUrgent'] as bool? ?? false,
      imageUrls: List<String>.from(data['imageUrls'] as List? ?? const []),
      isActive: data['isActive'] as bool? ?? true,
      boostedUntil: dateFromJson(data['boostedUntil']),
      createdAt: dateFromJson(data['createdAt']) ?? now,
      updatedAt: dateFromJson(data['updatedAt']) ?? now,
      ownerUserType: data['ownerUserType'] as String?,
      ownerGender: data['ownerGender'] as String?,
      ownerVerified: data['ownerVerified'] as bool? ?? false,
    );
  }
}
