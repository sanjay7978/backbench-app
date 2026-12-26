import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/theme.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/widgets/app_loading.dart';
import 'delete_all_data.dart';

final _issuesUri = Uri.parse(
  'https://github.com/sanjay7978/backbench-app/issues',
);

/// One "## ..." part of PRIVACY.md. A line is a paragraph, or a bullet when it
/// starts with "- ".
class PolicySection {
  PolicySection(this.title);
  final String title;
  final lines = <String>[];
}

class PolicyText {
  const PolicyText({
    required this.updated,
    required this.headline,
    required this.summary,
    required this.sections,
  });
  final String updated, headline, summary;
  final List<PolicySection> sections;
}

/// Reads the small part of Markdown that PRIVACY.md uses: a title, headings,
/// paragraphs, bullets and **bold**.
PolicyText parsePolicy(String markdown) {
  final intro = <String>[];
  final sections = <PolicySection>[];
  for (final raw in markdown.split('\n')) {
    final line = raw.trim();
    if (line.isEmpty || line.startsWith('# ')) continue;
    if (line.startsWith('## ')) {
      sections.add(PolicySection(line.substring(3)));
    } else {
      (sections.isEmpty ? intro : sections.last.lines).add(line);
    }
  }
  return PolicyText(
    updated: intro.first,
    headline: intro[1].replaceAll('**', ''),
    summary: intro.skip(2).join('\n\n'),
    sections: sections,
  );
}

/// PRIVACY.md is bundled with the app, so the text here and on GitHub is the
/// same file.
final policyProvider = FutureProvider<PolicyText>(
  (_) async => parsePolicy(await rootBundle.loadString('PRIVACY.md')),
);

class PrivacyScreen extends ConsumerWidget {
  const PrivacyScreen({super.key});

  Future<void> _ask(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    try {
      final ok = await launchUrl(
        _issuesUri,
        mode: LaunchMode.externalApplication,
      );
      if (!ok) throw StateError('launchUrl returned false');
    } catch (e, st) {
      debugPrint('Could not open GitHub: $e\n$st');
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not open your browser.')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: const AppHeader(title: 'Privacy policy'),
    body: ref
        .watch(policyProvider)
        .when(
          loading: () => const AppLoading(),
          error: (_, _) => const EmptyPage(
            EmptyState.error(
              title: 'Could not open the policy',
              body: 'You can also read it on the app’s GitHub page.',
            ),
          ),
          data: (p) => ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: [
              _Summary(p),
              for (final s in p.sections) _Section(s),
              const SizedBox(height: 24),
              OutlinedButton(
                onPressed: () => _ask(context),
                child: const Text('Ask a question on GitHub'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                style: dangerOutlinedStyle(context),
                onPressed: () => confirmDeleteAllData(context, ref),
                child: const Text('Delete all data'),
              ),
            ],
          ),
        ),
  );
}

class _Summary extends StatelessWidget {
  const _Summary(this.policy);
  final PolicyText policy;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return FolderCard(
      color: Accents.mint,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppIcon(AppIcons.lock, size: 30, color: Accents.onMint),
          const SizedBox(height: 14),
          Text(
            policy.headline,
            style: headingStyle(31, color: Accents.onMint, height: 1.02),
          ),
          const SizedBox(height: 12),
          Text(
            policy.summary,
            style: text.bodyMedium!.copyWith(
              color: Accents.onMint,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            policy.updated,
            style: text.labelMedium!.copyWith(color: Accents.onMint),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.section);
  final PolicySection section;

  @override
  Widget build(BuildContext context) {
    final body = Theme.of(context).textTheme.bodyMedium!.copyWith(height: 1.5);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(header: true, child: SectionTitle(section.title)),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              for (final line in section.lines)
                if (line.startsWith('- '))
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 7),
                        child: Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: AppColors.of(context).ink,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                      Expanded(child: _rich(line.substring(2), body)),
                    ],
                  )
                else
                  _rich(line, body),
            ],
          ),
        ),
      ],
    );
  }

  /// "**bold** normal": every second part of the split is bold.
  Widget _rich(String line, TextStyle style) => Text.rich(
    TextSpan(
      children: [
        for (final (i, part) in line.split('**').indexed)
          TextSpan(
            text: part,
            style: i.isOdd
                ? const TextStyle(fontWeight: FontWeight.w700)
                : null,
          ),
      ],
    ),
    style: style,
  );
}
