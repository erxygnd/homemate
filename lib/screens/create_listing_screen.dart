import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../constants/app_constants.dart';
import '../models/app_user.dart';
import '../models/listing.dart';
import '../services/listing_service.dart';
import '../services/storage_service.dart';

class CreateListingScreen extends StatefulWidget {
  const CreateListingScreen({super.key, required this.currentUser});

  final AppUser currentUser;

  @override
  State<CreateListingScreen> createState() => _CreateListingScreenState();
}

class _CreateListingScreenState extends State<CreateListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _rentController = TextEditingController();
  final _depositController = TextEditingController();
  final _housemateCountController = TextEditingController(text: '1');
  final _descriptionController = TextEditingController();
  final _picker = ImagePicker();
  final _storageService = StorageService();
  final _listingService = ListingService();
  final _draftListingId = 'listing_${DateTime.now().microsecondsSinceEpoch}';

  late String _listingType;
  late String _city;
  late String _district;
  late String _neighborhood;
  late String _preferredGender;
  late String _smokingRule;
  late String _petRule;
  late String _guestRule;
  late String _cleanlinessExpectation;
  bool _billsIncluded = false;
  bool _furnished = true;
  bool _isUrgent = false;
  bool _saving = false;
  bool _uploadingImage = false;
  final List<String> _imageUrls = [];

  @override
  void initState() {
    super.initState();
    _listingType = AppConstants.listingTypes.first;
    _city = widget.currentUser.city.isEmpty
        ? AppConstants.cities.first
        : widget.currentUser.city;
    _district = AppConstants.districts[_city]?.first ?? 'Merkez';
    if (widget.currentUser.district.isNotEmpty &&
        (AppConstants.districts[_city] ?? const []).contains(
          widget.currentUser.district,
        )) {
      _district = widget.currentUser.district;
    }
    _neighborhood = widget.currentUser.neighborhood.isEmpty
        ? AppConstants.neighborhoods.first
        : widget.currentUser.neighborhood;
    _preferredGender = 'Farketmez';
    _smokingRule = AppConstants.smokingRules.first;
    _petRule = AppConstants.petOptions.last;
    _guestRule = AppConstants.guestOptions[1];
    _cleanlinessExpectation = AppConstants.cleanlinessOptions[1];
  }

  @override
  void dispose() {
    _titleController.dispose();
    _rentController.dispose();
    _depositController.dispose();
    _housemateCountController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ilan olustur')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              _Section(
                title: 'Ilan tipi',
                children: [
                  _Dropdown(
                    label: 'Tip',
                    icon: Icons.swap_horiz_rounded,
                    value: _listingType,
                    items: AppConstants.listingTypes,
                    onChanged: (value) => setState(() => _listingType = value),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'Konum',
                children: [
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      labelText: 'Ilan basligi',
                      prefixIcon: Icon(Icons.title_rounded),
                    ),
                    validator: _required,
                  ),
                  const SizedBox(height: 12),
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
                ],
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'Ucret ve ev durumu',
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _rentController,
                          decoration: const InputDecoration(
                            labelText: 'Kira',
                            prefixIcon: Icon(Icons.payments_outlined),
                          ),
                          keyboardType: TextInputType.number,
                          validator: _positiveNumber,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _depositController,
                          decoration: const InputDecoration(
                            labelText: 'Depozito',
                            prefixIcon: Icon(
                              Icons.account_balance_wallet_outlined,
                            ),
                          ),
                          keyboardType: TextInputType.number,
                          validator: _positiveNumber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    value: _billsIncluded,
                    onChanged: (value) =>
                        setState(() => _billsIncluded = value),
                    title: const Text('Faturalar dahil'),
                    secondary: const Icon(Icons.receipt_long_rounded),
                  ),
                  SwitchListTile(
                    value: _furnished,
                    onChanged: (value) => setState(() => _furnished = value),
                    title: const Text('Oda esyali'),
                    secondary: const Icon(Icons.chair_rounded),
                  ),
                  TextFormField(
                    controller: _housemateCountController,
                    decoration: const InputDecoration(
                      labelText: 'Evde kac kisi kaliyor?',
                      prefixIcon: Icon(Icons.groups_2_outlined),
                    ),
                    keyboardType: TextInputType.number,
                    validator: _positiveNumber,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'Kurallar ve beklenti',
                children: [
                  _Dropdown(
                    label: 'Aranan kisi cinsiyeti',
                    icon: Icons.badge_outlined,
                    value: _preferredGender,
                    items: AppConstants.genderPreferences,
                    onChanged: (value) =>
                        setState(() => _preferredGender = value),
                  ),
                  const SizedBox(height: 12),
                  _Dropdown(
                    label: 'Sigara kurali',
                    icon: Icons.smoke_free_rounded,
                    value: _smokingRule,
                    items: AppConstants.smokingRules,
                    onChanged: (value) => setState(() => _smokingRule = value),
                  ),
                  const SizedBox(height: 12),
                  _Dropdown(
                    label: 'Evcil hayvan kurali',
                    icon: Icons.pets_rounded,
                    value: _petRule,
                    items: AppConstants.petOptions,
                    onChanged: (value) => setState(() => _petRule = value),
                  ),
                  const SizedBox(height: 12),
                  _Dropdown(
                    label: 'Misafir kurali',
                    icon: Icons.diversity_3_outlined,
                    value: _guestRule,
                    items: AppConstants.guestOptions,
                    onChanged: (value) => setState(() => _guestRule = value),
                  ),
                  const SizedBox(height: 12),
                  _Dropdown(
                    label: 'Temizlik beklentisi',
                    icon: Icons.cleaning_services_outlined,
                    value: _cleanlinessExpectation,
                    items: AppConstants.cleanlinessOptions,
                    onChanged: (value) {
                      setState(() => _cleanlinessExpectation = value);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _Section(
                title: 'Fotograflar ve aciklama',
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final url in _imageUrls)
                        _ImageTile(
                          url: url,
                          onRemove: () =>
                              setState(() => _imageUrls.remove(url)),
                        ),
                      if (_imageUrls.length < 6)
                        SizedBox.square(
                          dimension: 92,
                          child: OutlinedButton(
                            onPressed: _uploadingImage
                                ? null
                                : _pickListingImage,
                            child: _uploadingImage
                                ? const CircularProgressIndicator()
                                : const Icon(Icons.add_photo_alternate_rounded),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      labelText: 'Aciklama',
                      prefixIcon: Icon(Icons.notes_rounded),
                    ),
                    minLines: 4,
                    maxLines: 7,
                    validator: (value) {
                      if (value == null || value.trim().length < 20) {
                        return 'En az 20 karakterlik aciklama gir.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 8),
                  SwitchListTile(
                    value: _isUrgent,
                    onChanged: (value) => setState(() => _isUrgent = value),
                    title: const Text('Acil ev arkadasi ariyorum'),
                    secondary: const Icon(Icons.priority_high_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.publish_rounded),
                label: const Text('Ilani yayinla'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _pickListingImage() async {
    final file = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 82,
      maxWidth: 1600,
    );
    if (file == null) {
      return;
    }
    setState(() => _uploadingImage = true);
    try {
      final url = await _storageService.uploadListingImage(
        listingId: _draftListingId,
        file: file,
      );
      if (mounted) {
        setState(() => _imageUrls.add(url));
      }
    } catch (_) {
      _showMessage('Fotograf yuklenemedi.');
    } finally {
      if (mounted) {
        setState(() => _uploadingImage = false);
      }
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    if (_imageUrls.isEmpty) {
      _showMessage('En az bir ilan fotografi ekle.');
      return;
    }
    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final listing = Listing(
        listingId: _draftListingId,
        ownerId: widget.currentUser.uid,
        listingType: _listingType,
        title: _titleController.text.trim(),
        city: _city,
        district: _district,
        neighborhood: _neighborhood,
        rent: int.parse(_rentController.text.trim()),
        deposit: int.parse(_depositController.text.trim()),
        billsIncluded: _billsIncluded,
        furnished: _furnished,
        currentHousemateCount: int.parse(_housemateCountController.text.trim()),
        preferredGender: _preferredGender,
        smokingRule: _smokingRule,
        petRule: _petRule,
        guestRule: _guestRule,
        cleanlinessExpectation: _cleanlinessExpectation,
        description: _descriptionController.text.trim(),
        isUrgent: _isUrgent,
        imageUrls: List<String>.from(_imageUrls),
        isActive: true,
        createdAt: now,
        updatedAt: now,
      );
      await _listingService.createListing(listing, widget.currentUser);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Ilan yayinlandi.')));
        Navigator.of(context).pop();
      }
    } catch (_) {
      _showMessage('Ilan kaydedilemedi.');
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
    if (parsed == null || parsed < 0) {
      return 'Gecerli sayi gir.';
    }
    return null;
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
    return DropdownButtonFormField<String>(
      initialValue: items.contains(value) ? value : items.first,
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

class _ImageTile extends StatelessWidget {
  const _ImageTile({required this.url, required this.onRemove});

  final String url;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return SizedBox.square(
      dimension: 92,
      child: Stack(
        children: [
          Positioned.fill(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.network(url, fit: BoxFit.cover),
            ),
          ),
          Positioned(
            right: 4,
            top: 4,
            child: IconButton.filled(
              tooltip: 'Kaldir',
              onPressed: onRemove,
              icon: const Icon(Icons.close_rounded, size: 16),
              style: IconButton.styleFrom(
                minimumSize: const Size.square(30),
                fixedSize: const Size.square(30),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
