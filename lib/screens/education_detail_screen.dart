import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/models/education.dart';

class EducationDetailScreen extends StatelessWidget {
  const EducationDetailScreen({super.key, required this.education});

  final Education education;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    final fields = [
      ('Deskripsi', education.description),
      ('Tahun masuk', education.yearStarted.toString()),
      ('Tahun selesai', education.yearEnded?.toString() ?? 'Belum selesai'),
      ('Masih menempuh pendidikan', education.isCurrent ? 'Ya' : 'Tidak'),
      ('Jumlah bintang', education.starCount.toString()),
      ('Ditandai bintang', education.isStarred ? 'Ya' : 'Tidak'),
      ('ID', education.id?.toString() ?? '—'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Edukasi')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(education.institution, style: theme.headlineSmall),
                  Text(education.degree, style: theme.titleSmall),
                  const SizedBox(height: 20),
                  for (final (label, value) in fields) ...[
                    Text(label, style: theme.labelLarge),
                    const SizedBox(height: 4),
                    Text(value),
                    const SizedBox(height: 12),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
