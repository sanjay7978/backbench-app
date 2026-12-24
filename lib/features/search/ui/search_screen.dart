import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/widgets/app_loading.dart';
import '../../../app/widgets/app_header.dart';
import '../../../app/widgets/app_cards.dart';
import '../../../app/widgets/app_icon.dart';
import '../../../app/theme.dart';
import '../../../core/db/enums.dart';
import '../../ingestion/ingestion_providers.dart';
import '../../ingestion/ingestion_repository.dart';
import '../../media/ui/asset_thumbnail.dart';
import '../../subjects/domain/photo_grouping.dart';

/// Results for one query (OCR text + notes), best first.
final searchResultsProvider = FutureProvider.autoDispose
    .family<List<SearchHit>, String>(
      (ref, q) => ref.watch(ingestionRepositoryProvider).search(q),
    );

/// A piece of a search snippet; [match] pieces were wrapped in the FTS5
/// snippet() markers.
class SnippetPart {
  const SnippetPart(this.text, {required this.match});
  final String text;
  final bool match;
}

/// Splits an FTS5 snippet at [searchMarkStart]/[searchMarkEnd].
List<SnippetPart> splitSnippet(String snippet) {
  final parts = <SnippetPart>[];
  var match = false;
  final buf = StringBuffer();
  void flush() {
    if (buf.isEmpty) return;
    parts.add(SnippetPart(buf.toString(), match: match));
    buf.clear();
  }

  for (final ch in snippet.split('')) {
    if (ch == searchMarkStart) {
      flush();
      match = true;
    } else if (ch == searchMarkEnd) {
      flush();
      match = false;
    } else {
      buf.write(ch);
    }
  }
  flush();
  return parts;
}

/// Where a hit lives, in words.
String hitSubject(SearchHit h) => switch (h.status) {
  MediaStatus.auto || MediaStatus.user => h.courseTitle ?? 'Subject',
  MediaStatus.general => 'General',
  _ => 'Inbox',
};

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  static const debounce = Duration(milliseconds: 300);
  final _text = TextEditingController();
  Timer? _timer;
  String _query = '';

  @override
  void dispose() {
    _timer?.cancel();
    _text.dispose();
    super.dispose();
  }

  void _onChanged(String v) {
    _timer?.cancel();
    _timer = Timer(debounce, () {
      if (mounted) setState(() => _query = v.trim());
    });
  }

  void _clear() {
    _timer?.cancel();
    _text.clear();
    setState(() => _query = '');
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final c = AppColors.of(context);
    return Scaffold(
      appBar: AppHeader(
        titleWidget: TextField(
          controller: _text,
          autofocus: true,
          textInputAction: TextInputAction.search,
          style: text.titleSmall,
          decoration: InputDecoration(
            hintText: 'Search photos and notes',
            fillColor: c.card,
            contentPadding: const EdgeInsets.symmetric(vertical: 16),
            prefixIcon: Padding(
              padding: const EdgeInsets.only(left: 18, right: 10),
              child: AppIcon(AppIcons.search, color: c.ink),
            ),
            prefixIconConstraints: const BoxConstraints(),
            // Listens to the field itself: the query lags behind the typing.
            suffixIcon: ValueListenableBuilder(
              valueListenable: _text,
              builder: (_, value, _) => value.text.isEmpty
                  ? const SizedBox(width: 18)
                  : IconButton(
                      tooltip: 'Clear',
                      color: c.ink,
                      icon: const AppIcon(AppIcons.close),
                      onPressed: _clear,
                    ),
            ),
            border: _pill,
            enabledBorder: _pill,
            focusedBorder: _pill,
          ),
          onChanged: _onChanged,
        ),
      ),
      body: _query.isEmpty
          ? const EmptyPage(
              EmptyState(
                icon: AppIcons.search,
                color: Accents.yellow,
                title: 'Search inside your photos',
                body:
                    'Type a word from a board, slide or screenshot. Your '
                    'notes are searched too.',
              ),
            )
          : ref
                .watch(searchResultsProvider(_query))
                .when(
                  loading: () => const AppLoading(),
                  error: (e, _) => const EmptyPage(
                    EmptyState.error(
                      title: 'Search failed',
                      body: 'Please try again.',
                    ),
                  ),
                  data: (hits) {
                    if (hits.isEmpty) {
                      return EmptyPage(
                        EmptyState(
                          icon: AppIcons.search,
                          color: Accents.coral,
                          title: 'No photos mention "$_query"',
                          body: 'Check the spelling or try a shorter word.',
                          action: OutlinedButton(
                            onPressed: _clear,
                            child: const Text('Clear search'),
                          ),
                        ),
                      );
                    }
                    final order = [for (final h in hits) h.assetId];
                    return ListView.builder(
                      padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                      itemCount: hits.length + 1,
                      itemBuilder: (context, i) {
                        if (i == 0) {
                          return Padding(
                            padding: const EdgeInsets.fromLTRB(2, 12, 2, 10),
                            child: Text(
                              hits.length == 1
                                  ? '1 result'
                                  : '${hits.length} results',
                              style: text.bodyMedium!.copyWith(color: c.mute),
                            ),
                          );
                        }
                        final h = hits[i - 1];
                        return _HitCard(
                          hit: h,
                          onTap: () =>
                              context.push('/photo/${h.assetId}', extra: order),
                        );
                      },
                    );
                  },
                ),
    );
  }
}

class _HitCard extends StatelessWidget {
  const _HitCard({required this.hit, required this.onTap});
  final SearchHit hit;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final h = hit;
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          child: Row(
            spacing: 12,
            children: [
              SizedBox.square(
                dimension: 70,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: AssetThumbnail(h.assetId, size: 256),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(hitSubject(h), style: text.titleSmall),
                    Text(
                      h.takenAt == null
                          ? 'No date'
                          : formatPhotoTime(h.takenAt!),
                      style: text.bodySmall,
                    ),
                    const SizedBox(height: 2),
                    Text.rich(
                      TextSpan(
                        children: [
                          for (final p in splitSnippet(h.snippet))
                            TextSpan(
                              text: p.text,
                              style: p.match
                                  ? TextStyle(
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.of(context).ink,
                                    )
                                  : null,
                            ),
                        ],
                      ),
                      style: text.bodySmall,
                      maxLines: 3,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _pill = OutlineInputBorder(
  borderRadius: BorderRadius.all(Radius.circular(27)),
  borderSide: BorderSide.none,
);
