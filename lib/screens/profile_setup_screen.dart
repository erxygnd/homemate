import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/app_constants.dart';
import '../constants/app_theme.dart';
import '../models/app_user.dart';
import '../services/storage_service.dart';
import '../services/user_service.dart';
import 'lifestyle_test_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key, required this.initialUser});

  final AppUser initialUser;

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _budgetMinController = TextEditingController();
  final _budgetMaxController = TextEditingController();
  final _bioController = TextEditingController();
  final _picker = ImagePicker();
  final _storageService = StorageService();
  final _userService = UserService();

  late String _gender;
  late String _userType;
  late String _city;
  late String _district;
  late String _neighborhood;
  late String _smoking;
  late String _petPreference;
  late String _cleanliness;
  late String _sleepSchedule;
  late String _guestPreference;
  late String _lifestyle;
  late String _photoUrl;
  late bool _phoneVerified;
  late bool _safeModeOnlyWomen;
  late bool _onlyVerifiedMessages;
  bool _saving = false;
  bool _photoUploading = false;

  @override
  void initState() {
    super.initState();
    final user = widget.initialUser;
    _nameController.text = user.name;
    _ageController.text = user.age == 0 ? '' : user.age.toString();
    _budgetMinController.text = user.budgetMin == 0
        ? ''
        : user.budgetMin.toString();
    _budgetMaxController.text = user.budgetMax == 0
        ? ''
        : user.budgetMax.toString();
    _bioController.text = user.bio;
    _gender = _valueOrDefault(user.gender, AppConstants.profileGenders.first);
    _userType = _valueOrDefault(user.userType, AppConstants.userTypes.first);
    _city = _valueOrDefault(user.city, AppConstants.cities.first);
    _district = _valueOrDefault(
      user.district,
      AppConstants.districts[_city]!.first,
    );
    _neighborhood = _valueOrDefault(
      user.neighborhood,
      AppConstants.neighborhoods.first,
    );
    _smoking = _valueOrDefault(user.smoking, AppConstants.smokingOptions.first);
    _petPreference = _valueOrDefault(
      user.petPreference,
      AppConstants.petOptions.first,
    );
    _cleanliness = _valueOrDefault(
      user.cleanliness,
      AppConstants.cleanlinessOptions.first,
    );
    _sleepSchedule = _valueOrDefault(
      user.sleepSchedule,
      AppConstants.sleepOptions.first,
    );
    _guestPreference = _valueOrDefault(
      user.guestPreference,
      AppConstants.guestOptions.first,
    );
    _lifestyle = user.lifestyle;
    _photoUrl = user.photoUrl;
    _phoneVerified = user.phoneVerified;
    _safeModeOnlyWomen = user.safeModeOnlyWomen;
    _onlyVerifiedMessages = user.onlyVerifiedMessages;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _budgetMinController.dispose();
    _budgetMaxController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    final emailVerified =
        firebaseUser?.emailVerified ?? widget.initialUser.emailVerified;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profilini tamamla'),
        actions: [
          IconButton(
            tooltip: 'Cikis yap',
            onPressed: _saving ? null : () => FirebaseAuth.instance.signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              _Header(photoUrl: _photoUrl, uploading: _photoUploading),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: _photoUploading ? null : _pickProfilePhoto,
                icon: const Icon(Icons.add_a_photo_rounded),
                label: Text(
                  _photoUrl.isEmpty
                      ? 'Profil fotografi ekle'
                      : 'Fotografi degistir',
                ),
              ),
              if (_photoUrl.isEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  'Profil tamamlamak icin fotograf gerekli.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              _Section(
                title: 'Temel bilgiler',
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Ad',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                    validator: _required,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _ageController,
                    decoration: const InputDecoration(
                      labelText: 'Yas',
                      prefixIcon: Icon(Icons.cake_outlined),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      final age = int.tryParse(value ?? '');
                      if (age == null || age < 18 || age > 80) {
                        return '18-80 arasi bir yas gir.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _Dropdown(
                    label: 'Cinsiyet',
                    icon: Icons.badge_outlined,
                    value: _gender,
                    items: AppConstants.profileGenders,
                    onChanged: (value) => setState(() => _gender = value),
                  ),
                  const SizedBox(height: 12),
                  _Dropdown(
                    label: 'Ogrenci / calisan',
                    icon: Icons.work_outline_rounded,
                    value: _userType,
                    items: AppConstants.userTypes,
                    onChanged: (value) => setState(() => _userType = value),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'Konum ve butce',
                children: [
                  _Dropdown(
                    label: 'Sehir',
                    icon: Icons.location_city_rounded,
                    value: _city,
                    items: AppConstants.cities,
                    onChanged: (value) {
                      setState(() {
                        _city = value;
                        _district = AppConstants.districts[value]!.first;
                      });
                    },
                  ),
                  const SizedBox(height: 12),
                  _Dropdown(
                    label: 'Ilce',
                    icon: Icons.map_outlined,
                    value: _district,
                    items: AppConstants.districts[_city]!,
                    onChanged: (value) => setState(() => _district = value),
                  ),
                  const SizedBox(height: 12),
                  _Dropdown(
                    label: 'Mahalle',
                    icon: Icons.place_outlined,
                    value: _neighborhood,
                    items: AppConstants.neighborhoods,
                    onChanged: (value) => setState(() => _neighborhood = value),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _budgetMinController,
                          decoration: const InputDecoration(
                            labelText: 'Min butce',
                            prefixIcon: Icon(Icons.payments_outlined),
                          ),
                          keyboardType: TextInputType.number,
                          validator: _positiveNumber,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _budgetMaxController,
                          decoration: const InputDecoration(
                            labelText: 'Max butce',
                            prefixIcon: Icon(Icons.savings_outlined),
                          ),
                          keyboardType: TextInputType.number,
                          validator: _positiveNumber,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'Yasam tarzi',
                children: [
                  _Dropdown(
                    label: 'Sigara kullanimi',
                    icon: Icons.smoke_free_rounded,
                    value: _smoking,
                    items: AppConstants.smokingOptions,
                    onChanged: (value) => setState(() => _smoking = value),
                  ),
                  const SizedBox(height: 12),
                  _Dropdown(
                    label: 'Evcil hayvan tercihi',
                    icon: Icons.pets_rounded,
                    value: _petPreference,
                    items: AppConstants.petOptions,
                    onChanged: (value) =>
                        setState(() => _petPreference = value),
                  ),
                  const SizedBox(height: 12),
                  _Dropdown(
                    label: 'Temizlik duzeni',
                    icon: Icons.cleaning_services_outlined,
                    value: _cleanliness,
                    items: AppConstants.cleanlinessOptions,
                    onChanged: (value) => setState(() => _cleanliness = value),
                  ),
                  const SizedBox(height: 12),
                  _Dropdown(
                    label: 'Uyku duzeni',
                    icon: Icons.bedtime_outlined,
                    value: _sleepSchedule,
                    items: AppConstants.sleepOptions,
                    onChanged: (value) =>
                        setState(() => _sleepSchedule = value),
                  ),
                  const SizedBox(height: 12),
                  _Dropdown(
                    label: 'Misafir kabul',
                    icon: Icons.groups_2_outlined,
                    value: _guestPreference,
                    items: AppConstants.guestOptions,
                    onChanged: (value) =>
                        setState(() => _guestPreference = value),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _openLifestyleTest,
                    icon: const Icon(Icons.psychology_alt_rounded),
                    label: Text(
                      _lifestyle.isEmpty
                          ? 'Ev arkadasi testini yap'
                          : _lifestyle,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'Guven ve aciklama',
                children: [
                  TextFormField(
                    controller: _bioController,
                    decoration: const InputDecoration(
                      labelText: 'Kisa aciklama',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                    minLines: 3,
                    maxLines: 5,
                    validator: (value) {
                      if (value == null || value.trim().length < 10) {
                        return 'Kendini kisaca anlat.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    value: _phoneVerified,
                    onChanged: (value) =>
                        setState(() => _phoneVerified = value),
                    title: const Text('Telefon dogrulandi'),
                    subtitle: const Text(
                      'Simdilik demo alanidir. SMS sonra baglanabilir.',
                    ),
                    secondary: const Icon(Icons.phone_iphone_rounded),
                  ),
                  SwitchListTile(
                    value: emailVerified,
                    onChanged: null,
                    title: const Text('Email dogrulandi'),
                    secondary: const Icon(Icons.mark_email_read_outlined),
                  ),
                  SwitchListTile(
                    value: _safeModeOnlyWomen,
                    onChanged: (value) {
                      setState(() => _safeModeOnlyWomen = value);
                    },
                    title: const Text('Sadece kadin profillerini goster'),
                    secondary: const Icon(Icons.shield_outlined),
                  ),
                  SwitchListTile(
                    value: _onlyVerifiedMessages,
                    onChanged: (value) {
                      setState(() => _onlyVerifiedMessages = value);
                    },
                    title: const Text(
                      'Sadece dogrulanmis kullanicilardan mesaj al',
                    ),
                    secondary: const Icon(Icons.verified_user_outlined),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _saving ? null : _saveProfile,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check_circle_outline_rounded),
                label: const Text('Profili tamamla'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickProfilePhoto() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1400,
    );
    if (file == null) {
      return;
    }
    setState(() => _photoUploading = true);
    try {
      final url = await _storageService.uploadProfilePhoto(
        uid: widget.initialUser.uid,
        file: file,
      );
      if (mounted) {
        setState(() => _photoUrl = url);
      }
    } catch (_) {
      _showMessage(
        'Fotograf yuklenemedi. Firebase Storage ayarlarini kontrol et.',
      );
    } finally {
      if (mounted) {
        setState(() => _photoUploading = false);
      }
    }
  }

  Future<void> _openLifestyleTest() async {
    final result = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const LifestyleTestScreen()),
    );
    if (result != null && mounted) {
      setState(() => _lifestyle = result);
    }
  }

  Future<void> _saveProfile() async {
    final minBudget = int.tryParse(_budgetMinController.text.trim()) ?? 0;
    final maxBudget = int.tryParse(_budgetMaxController.text.trim()) ?? 0;
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (maxBudget < minBudget) {
      _showMessage('Max butce min butceden dusuk olamaz.');
      return;
    }
    if (_lifestyle.isEmpty) {
      _showMessage('Once ev arkadasi testini tamamla.');
      return;
    }
    if (_photoUrl.isEmpty) {
      _showMessage('Profil fotografi ekle.');
      return;
    }
    setState(() => _saving = true);
    try {
      final profile = widget.initialUser.copyWith(
        name: _nameController.text.trim(),
        age: int.parse(_ageController.text.trim()),
        gender: _gender,
        userType: _userType,
        city: _city,
        district: _district,
        neighborhood: _neighborhood,
        budgetMin: minBudget,
        budgetMax: maxBudget,
        smoking: _smoking,
        petPreference: _petPreference,
        cleanliness: _cleanliness,
        sleepSchedule: _sleepSchedule,
        guestPreference: _guestPreference,
        lifestyle: _lifestyle,
        bio: _bioController.text.trim(),
        photoUrl: _photoUrl,
        phoneVerified: _phoneVerified,
        safeModeOnlyWomen: _safeModeOnlyWomen,
        onlyVerifiedMessages: _onlyVerifiedMessages,
        updatedAt: DateTime.now(),
      );
      await _userService.saveProfile(profile);
    } catch (_) {
      _showMessage('Profil kaydedilemedi.');
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  String? _required(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Bu alan gerekli.';
    }
    return null;
  }

  String? _positiveNumber(String? value) {
    final parsed = int.tryParse(value ?? '');
    if (parsed == null || parsed <= 0) {
      return 'Gecerli tutar gir.';
    }
    return null;
  }

  String _valueOrDefault(String value, String fallback) {
    return value.trim().isEmpty ? fallback : value;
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

class _Header extends StatelessWidget {
  const _Header({required this.photoUrl, required this.uploading});

  final String photoUrl;
  final bool uploading;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 36,
              backgroundColor: const Color(0xffe0f2fe),
              backgroundImage: photoUrl.isEmpty ? null : NetworkImage(photoUrl),
              child: uploading
                  ? const CircularProgressIndicator()
                  : photoUrl.isEmpty
                  ? const Icon(
                      Icons.person_outline_rounded,
                      size: 34,
                      color: AppTheme.primary,
                    )
                  : null,
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Yasam tarzina uygun eslesme icin profilini net tut.',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Acik adres ve telefon numarasi gizli kalir.',
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(color: AppTheme.mutedText),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _Dropdown extends StatelessWidget {
  const _Dropdown({
    required this.label,
    required this.icon,
    required this.value,
    required this.items,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final String value;
  final List<String> items;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final safeValue = items.contains(value) ? value : items.first;
    return DropdownButtonFormField<String>(
      initialValue: safeValue,
      decoration: InputDecoration(labelText: label, prefixIcon: Icon(icon)),
      items: [
        for (final item in items)
          DropdownMenuItem<String>(value: item, child: Text(item)),
      ],
      onChanged: (value) {
        if (value != null) {
          onChanged(value);
        }
      },
    );
  }
}
