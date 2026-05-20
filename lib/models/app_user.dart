import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/formatters.dart';

class AppUser {
  const AppUser({
    required this.uid,
    required this.name,
    required this.age,
    required this.gender,
    required this.userType,
    required this.city,
    required this.district,
    required this.neighborhood,
    required this.budgetMin,
    required this.budgetMax,
    required this.smoking,
    required this.petPreference,
    required this.cleanliness,
    required this.sleepSchedule,
    required this.guestPreference,
    required this.lifestyle,
    required this.bio,
    required this.photoUrl,
    required this.phoneVerified,
    required this.emailVerified,
    required this.isVerified,
    required this.isPremium,
    required this.safeModeOnlyWomen,
    required this.onlyVerifiedMessages,
    required this.createdAt,
    required this.updatedAt,
    this.email,
    this.boostedUntil,
    this.profileViews = 0,
    this.urgentBoost = false,
    this.verifiedBadge = false,
  });

  final String uid;
  final String? email;
  final String name;
  final int age;
  final String gender;
  final String userType;
  final String city;
  final String district;
  final String neighborhood;
  final int budgetMin;
  final int budgetMax;
  final String smoking;
  final String petPreference;
  final String cleanliness;
  final String sleepSchedule;
  final String guestPreference;
  final String lifestyle;
  final String bio;
  final String photoUrl;
  final bool phoneVerified;
  final bool emailVerified;
  final bool isVerified;
  final bool isPremium;
  final bool safeModeOnlyWomen;
  final bool onlyVerifiedMessages;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? boostedUntil;
  final int profileViews;
  final bool urgentBoost;
  final bool verifiedBadge;

  bool get hasPhoto => photoUrl.trim().isNotEmpty;

  bool get isProfileComplete {
    return name.trim().isNotEmpty &&
        age >= 18 &&
        gender.trim().isNotEmpty &&
        userType.trim().isNotEmpty &&
        city.trim().isNotEmpty &&
        district.trim().isNotEmpty &&
        neighborhood.trim().isNotEmpty &&
        budgetMin > 0 &&
        budgetMax >= budgetMin &&
        lifestyle.trim().isNotEmpty &&
        hasPhoto &&
        bio.trim().length >= 10;
  }

  bool get displayVerifiedBadge => isVerified || verifiedBadge;

  AppUser copyWith({
    String? uid,
    String? email,
    String? name,
    int? age,
    String? gender,
    String? userType,
    String? city,
    String? district,
    String? neighborhood,
    int? budgetMin,
    int? budgetMax,
    String? smoking,
    String? petPreference,
    String? cleanliness,
    String? sleepSchedule,
    String? guestPreference,
    String? lifestyle,
    String? bio,
    String? photoUrl,
    bool? phoneVerified,
    bool? emailVerified,
    bool? isVerified,
    bool? isPremium,
    bool? safeModeOnlyWomen,
    bool? onlyVerifiedMessages,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? boostedUntil,
    int? profileViews,
    bool? urgentBoost,
    bool? verifiedBadge,
  }) {
    return AppUser(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      name: name ?? this.name,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      userType: userType ?? this.userType,
      city: city ?? this.city,
      district: district ?? this.district,
      neighborhood: neighborhood ?? this.neighborhood,
      budgetMin: budgetMin ?? this.budgetMin,
      budgetMax: budgetMax ?? this.budgetMax,
      smoking: smoking ?? this.smoking,
      petPreference: petPreference ?? this.petPreference,
      cleanliness: cleanliness ?? this.cleanliness,
      sleepSchedule: sleepSchedule ?? this.sleepSchedule,
      guestPreference: guestPreference ?? this.guestPreference,
      lifestyle: lifestyle ?? this.lifestyle,
      bio: bio ?? this.bio,
      photoUrl: photoUrl ?? this.photoUrl,
      phoneVerified: phoneVerified ?? this.phoneVerified,
      emailVerified: emailVerified ?? this.emailVerified,
      isVerified: isVerified ?? this.isVerified,
      isPremium: isPremium ?? this.isPremium,
      safeModeOnlyWomen: safeModeOnlyWomen ?? this.safeModeOnlyWomen,
      onlyVerifiedMessages: onlyVerifiedMessages ?? this.onlyVerifiedMessages,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      boostedUntil: boostedUntil ?? this.boostedUntil,
      profileViews: profileViews ?? this.profileViews,
      urgentBoost: urgentBoost ?? this.urgentBoost,
      verifiedBadge: verifiedBadge ?? this.verifiedBadge,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'name': name,
      'age': age,
      'gender': gender,
      'userType': userType,
      'city': city,
      'district': district,
      'neighborhood': neighborhood,
      'budgetMin': budgetMin,
      'budgetMax': budgetMax,
      'smoking': smoking,
      'petPreference': petPreference,
      'cleanliness': cleanliness,
      'sleepSchedule': sleepSchedule,
      'guestPreference': guestPreference,
      'lifestyle': lifestyle,
      'bio': bio,
      'photoUrl': photoUrl,
      'phoneVerified': phoneVerified,
      'emailVerified': emailVerified,
      'isVerified': isVerified,
      'isPremium': isPremium,
      'safeModeOnlyWomen': safeModeOnlyWomen,
      'onlyVerifiedMessages': onlyVerifiedMessages,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'boostedUntil': boostedUntil == null
          ? null
          : Timestamp.fromDate(boostedUntil!),
      'profileViews': profileViews,
      'urgentBoost': urgentBoost,
      'verifiedBadge': verifiedBadge,
    };
  }

  factory AppUser.fromMap(String uid, Map<String, dynamic>? map) {
    final data = map ?? <String, dynamic>{};
    final now = DateTime.now();
    return AppUser(
      uid: uid,
      email: data['email'] as String?,
      name: data['name'] as String? ?? '',
      age: (data['age'] as num?)?.toInt() ?? 0,
      gender: data['gender'] as String? ?? '',
      userType: data['userType'] as String? ?? '',
      city: data['city'] as String? ?? '',
      district: data['district'] as String? ?? '',
      neighborhood: data['neighborhood'] as String? ?? '',
      budgetMin: (data['budgetMin'] as num?)?.toInt() ?? 0,
      budgetMax: (data['budgetMax'] as num?)?.toInt() ?? 0,
      smoking: data['smoking'] as String? ?? '',
      petPreference: data['petPreference'] as String? ?? '',
      cleanliness: data['cleanliness'] as String? ?? '',
      sleepSchedule: data['sleepSchedule'] as String? ?? '',
      guestPreference: data['guestPreference'] as String? ?? '',
      lifestyle: data['lifestyle'] as String? ?? '',
      bio: data['bio'] as String? ?? '',
      photoUrl: data['photoUrl'] as String? ?? '',
      phoneVerified: data['phoneVerified'] as bool? ?? false,
      emailVerified: data['emailVerified'] as bool? ?? false,
      isVerified: data['isVerified'] as bool? ?? false,
      isPremium: data['isPremium'] as bool? ?? false,
      safeModeOnlyWomen: data['safeModeOnlyWomen'] as bool? ?? false,
      onlyVerifiedMessages: data['onlyVerifiedMessages'] as bool? ?? false,
      createdAt: dateFromJson(data['createdAt']) ?? now,
      updatedAt: dateFromJson(data['updatedAt']) ?? now,
      boostedUntil: dateFromJson(data['boostedUntil']),
      profileViews: (data['profileViews'] as num?)?.toInt() ?? 0,
      urgentBoost: data['urgentBoost'] as bool? ?? false,
      verifiedBadge: data['verifiedBadge'] as bool? ?? false,
    );
  }

  factory AppUser.empty(String uid, {String? email}) {
    final now = DateTime.now();
    return AppUser(
      uid: uid,
      email: email,
      name: '',
      age: 0,
      gender: '',
      userType: '',
      city: '',
      district: '',
      neighborhood: '',
      budgetMin: 0,
      budgetMax: 0,
      smoking: '',
      petPreference: '',
      cleanliness: '',
      sleepSchedule: '',
      guestPreference: '',
      lifestyle: '',
      bio: '',
      photoUrl: '',
      phoneVerified: false,
      emailVerified: false,
      isVerified: false,
      isPremium: false,
      safeModeOnlyWomen: false,
      onlyVerifiedMessages: false,
      createdAt: now,
      updatedAt: now,
    );
  }
}
