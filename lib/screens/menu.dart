import 'package:material_ui/material_ui.dart';
import 'package:myportofolio_mobile/screens/education_form.dart';
import 'package:myportofolio_mobile/screens/education_list_screen.dart';
import 'package:myportofolio_mobile/screens/login_screen.dart';
import 'package:myportofolio_mobile/screens/project_form.dart';
import 'package:myportofolio_mobile/screens/project_list_screen.dart';
import 'package:myportofolio_mobile/services/auth_state.dart';
import 'package:myportofolio_mobile/widgets/auth_guard.dart';
import 'package:myportofolio_mobile/widgets/left_drawer.dart';
import 'package:myportofolio_mobile/widgets/project_card.dart';
import 'package:provider/provider.dart';

class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final isLoggedIn = context.watch<AuthState>().isLoggedIn;
    final items = [
      ItemHomepage(
        'Lihat Proyek',
        Icons.folder,
        const Color(0xFF1565C0),
        onTap: () => _openPage(context, const ProjectListScreen()),
      ),
      ItemHomepage(
        'Tambah Proyek',
        Icons.add_circle,
        const Color(0xFF2E7D32),
        onTap: () async {
          if (await ensureLoggedIn(context) && context.mounted) {
            _openPage(context, const ProjectFormPage());
          }
        },
      ),
      ItemHomepage(
        isLoggedIn ? 'Logout' : 'Login',
        isLoggedIn ? Icons.logout : Icons.login,
        const Color(0xFFC62828),
        onTap: isLoggedIn
            ? () => logoutWithFeedback(context)
            : () => _openPage(context, const LoginScreen()),
      ),
      ItemHomepage(
        'Lihat Edukasi',
        Icons.school_outlined,
        const Color(0xFF00695C),
        onTap: () => _openPage(context, const EducationListScreen()),
      ),
      ItemHomepage(
        'Tambah Edukasi',
        Icons.school_outlined,
        const Color(0xFF6A1B9A),
        onTap: () async {
          if (await ensureLoggedIn(context) && context.mounted) {
            _openPage(context, const EducationFormPage());
          }
        },
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('MyPortfolio'),
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
      ),
      drawer: const LeftDrawer(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                children: [
                  const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: InfoCard(title: 'NPM', content: '2506619045'),
                      ),
                      Expanded(
                        child: InfoCard(
                          title: 'Name',
                          content: 'Callysta Arviana',
                        ),
                      ),
                      Expanded(
                        child: InfoCard(title: 'Class', content: 'PBP A'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Selamat datang di MyPortfolio Mobile!',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        const spacing = 10.0;
                        final textScale =
                            MediaQuery.textScalerOf(context).scale(14) / 14;
                        final minCardWidth = 84.0 * textScale;
                        final columns =
                            ((constraints.maxWidth + spacing) /
                                    (minCardWidth + spacing))
                                .floor()
                                .clamp(1, items.length);
                        final cardWidth =
                            (constraints.maxWidth - spacing * (columns - 1)) /
                            columns;

                        return Wrap(
                          alignment: WrapAlignment.center,
                          spacing: spacing,
                          runSpacing: spacing,
                          children: [
                            for (final item in items)
                              SizedBox(width: cardWidth, child: ItemCard(item)),
                          ],
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _openPage(BuildContext context, Widget page) {
    Navigator.push<void>(
      context,
      MaterialPageRoute<void>(builder: (_) => page),
    );
  }
}

class InfoCard extends StatelessWidget {
  const InfoCard({super.key, required this.title, required this.content});

  final String title;
  final String content;

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(content, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
