class ListingFilter {
  const ListingFilter({
    this.city,
    this.district,
    this.neighborhood,
    this.maxRent,
    this.userType,
    this.smokingPreference,
    this.petPreference,
    this.genderPreference,
    this.onlyVerified = false,
    this.onlyUrgent = false,
    this.listingType,
  });

  final String? city;
  final String? district;
  final String? neighborhood;
  final int? maxRent;
  final String? userType;
  final String? smokingPreference;
  final String? petPreference;
  final String? genderPreference;
  final bool onlyVerified;
  final bool onlyUrgent;
  final String? listingType;

  bool get isEmpty {
    return city == null &&
        district == null &&
        neighborhood == null &&
        maxRent == null &&
        userType == null &&
        smokingPreference == null &&
        petPreference == null &&
        genderPreference == null &&
        !onlyVerified &&
        !onlyUrgent &&
        listingType == null;
  }

  ListingFilter copyWith({
    String? city,
    String? district,
    String? neighborhood,
    int? maxRent,
    String? userType,
    String? smokingPreference,
    String? petPreference,
    String? genderPreference,
    bool? onlyVerified,
    bool? onlyUrgent,
    String? listingType,
    bool clearDistrict = false,
    bool clearNeighborhood = false,
  }) {
    return ListingFilter(
      city: city ?? this.city,
      district: clearDistrict ? null : district ?? this.district,
      neighborhood: clearNeighborhood
          ? null
          : neighborhood ?? this.neighborhood,
      maxRent: maxRent ?? this.maxRent,
      userType: userType ?? this.userType,
      smokingPreference: smokingPreference ?? this.smokingPreference,
      petPreference: petPreference ?? this.petPreference,
      genderPreference: genderPreference ?? this.genderPreference,
      onlyVerified: onlyVerified ?? this.onlyVerified,
      onlyUrgent: onlyUrgent ?? this.onlyUrgent,
      listingType: listingType ?? this.listingType,
    );
  }
}
