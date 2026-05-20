class AppConstants {
  const AppConstants._();

  static const List<String> cities = [
    'Ankara',
    'Istanbul',
    'Izmir',
    'Antalya',
    'Bursa',
    'Eskisehir',
  ];

  static const Map<String, List<String>> districts = {
    'Ankara': ['Cankaya', 'Bahcelievler', 'Yenimahalle', 'Etimesgut'],
    'Istanbul': ['Kadikoy', 'Besiktas', 'Sisli', 'Uskudar'],
    'Izmir': ['Bornova', 'Karsiyaka', 'Buca', 'Konak'],
    'Antalya': ['Muratpasa', 'Konyaalti', 'Kepez'],
    'Bursa': ['Nilufer', 'Osmangazi', 'Yildirim'],
    'Eskisehir': ['Tepebasi', 'Odunpazari'],
  };

  static const List<String> neighborhoods = [
    'Merkez',
    'Bahcelievler',
    'Kultur',
    'Ataturk',
    'Cumhuriyet',
    'Yildiz',
  ];

  static const List<String> profileGenders = ['Kadin', 'Erkek'];
  static const List<String> genderPreferences = ['Kadin', 'Erkek', 'Farketmez'];
  static const List<String> userTypes = ['Ogrenci', 'Calisan'];
  static const List<String> listingTypes = [
    'Evim var, ev arkadasi ariyorum',
    'Ev ariyorum, birlikte eve cikacak kisi ariyorum',
  ];
  static const List<String> smokingOptions = ['Icmem', 'Bazen', 'Icerim'];
  static const List<String> smokingRules = [
    'Evde sigara icilmez',
    'Balkonda icilebilir',
    'Sigara serbest',
  ];
  static const List<String> petOptions = [
    'Evcil hayvan olur',
    'Evcil hayvan olmaz',
    'Farketmez',
  ];
  static const List<String> cleanlinessOptions = [
    'Cok duzenli',
    'Duzenli',
    'Esnek',
  ];
  static const List<String> sleepOptions = [
    'Erken yatarim',
    'Dengeli',
    'Gec yatarim',
  ];
  static const List<String> guestOptions = [
    'Nadiren',
    'Onceden haberleserek',
    'Sik olabilir',
  ];
  static const List<String> lifestyleOptions = ['Sakin', 'Dengeli', 'Sosyal'];
}
