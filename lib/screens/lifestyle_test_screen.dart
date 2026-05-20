import 'package:flutter/material.dart';

class LifestyleTestScreen extends StatefulWidget {
  const LifestyleTestScreen({super.key});

  @override
  State<LifestyleTestScreen> createState() => _LifestyleTestScreenState();
}

class _LifestyleTestScreenState extends State<LifestyleTestScreen> {
  final Map<int, int> _answers = {};

  static const List<_LifestyleQuestion> _questions = [
    _LifestyleQuestion('Evde sessizlik mi sosyal ortam mi?', [
      'Sessizlik',
      'Dengeli',
      'Sosyal ortam',
    ]),
    _LifestyleQuestion('Temizlik senin icin ne kadar onemli?', [
      'Cok onemli',
      'Onemli',
      'Esnek olabilir',
    ]),
    _LifestyleQuestion('Sigara icilen evde yasar misin?', [
      'Hayir',
      'Balkon uygunsa',
      'Evet',
    ]),
    _LifestyleQuestion('Evcil hayvan olur mu?', ['Olmaz', 'Konusulur', 'Olur']),
    _LifestyleQuestion('Misafir sikligi nasil olmali?', [
      'Nadiren',
      'Haberleserek',
      'Sik olabilir',
    ]),
    _LifestyleQuestion('Gece gec uyur musun?', ['Hayir', 'Bazen', 'Evet']),
    _LifestyleQuestion('Fatura paylasimi nasil olmali?', [
      'Net ve esit',
      'Kullanim bazli',
      'Esnek',
    ]),
    _LifestyleQuestion('Ogrenci evi mi sakin ev mi tercih edersin?', [
      'Sakin ev',
      'Dengeli ev',
      'Ogrenci evi',
    ]),
  ];

  @override
  Widget build(BuildContext context) {
    final completed = _answers.length == _questions.length;
    return Scaffold(
      appBar: AppBar(title: const Text('Ev arkadasi testi')),
      body: SafeArea(
        child: ListView.separated(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          itemCount: _questions.length + 1,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) {
            if (index == _questions.length) {
              return FilledButton.icon(
                onPressed: completed ? _finish : null,
                icon: const Icon(Icons.psychology_alt_rounded),
                label: const Text('Profil sonucunu olustur'),
              );
            }
            final question = _questions[index];
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      question.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 10),
                    SegmentedButton<int>(
                      segments: [
                        for (var i = 0; i < question.options.length; i++)
                          ButtonSegment<int>(
                            value: i,
                            label: Text(question.options[i]),
                          ),
                      ],
                      selected: {if (_answers[index] != null) _answers[index]!},
                      emptySelectionAllowed: true,
                      onSelectionChanged: (values) {
                        setState(() {
                          if (values.isEmpty) {
                            _answers.remove(index);
                          } else {
                            _answers[index] = values.first;
                          }
                        });
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _finish() {
    final profile = _buildProfile();
    Navigator.of(context).pop(profile);
  }

  String _buildProfile() {
    final socialScore =
        (_answers[0] ?? 1) +
        (_answers[4] ?? 1) +
        (_answers[5] ?? 1) +
        (_answers[7] ?? 1);
    final cleanlinessScore = 2 - (_answers[1] ?? 1);
    final strictScore =
        (_answers[2] == 0 ? 1 : 0) +
        (_answers[3] == 0 ? 1 : 0) +
        (_answers[6] == 0 ? 1 : 0);

    if (cleanlinessScore >= 1 && strictScore >= 2) {
      return 'Temizlige onem veren calisan profil';
    }
    if (socialScore >= 7) {
      return 'Sosyal ogrenci profili';
    }
    if (socialScore <= 3) {
      return 'Duzenli ve sakin profil';
    }
    return 'Esnek ve sosyal profil';
  }
}

class _LifestyleQuestion {
  const _LifestyleQuestion(this.title, this.options);

  final String title;
  final List<String> options;
}
