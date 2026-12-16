import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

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
  Timer? _timer;
  String _query = '';

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onChanged(String v) {
    _timer?.cancel();
    _timer = Timer(debounce, () {
      if (mounted) setState(() => _query = v.trim());
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: TextField(
          autofocus: true,
          textInputAction: TextInputAction.search,
          decoration: const InputDecoration(
            hintText: 'Search text in photos and notes',
            border: InputBorder.none,
          ),
          onChanged: _onChanged,
        ),
      ),
      body: _query.isEmpty
          ? const _Message(
              'Type a word from a board, slide or screenshot. Your notes are searched too.',
            )
          : ref
                .watch(searchResultsProvider(_query))
                .when(
                  loading: () =>
                      const Center(child: CircularProgressIndicator()),
                  error: (e, _) =>
                      const _Message('Search failed. Please try again.'),
                  data: (hits) {
                    if (hits.isEmpty) {
                      return _Message('No photos mention "$_query".');
                    }
                    final order = [for (final h in hits) h.assetId];
                    return ListView.separated(
                      itemCount: hits.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, i) {
                        final h = hits[i];
                        return ListTile(
                          leading: SizedBox(
                            width: 56,
                            height: 56,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: AssetThumbnail(h.assetId, size: 128),
                            ),
                          ),
                          title: Text(
                            '${hitSubject(h)} · '
                            '${h.takenAt == null ? 'No date' : formatPhotoTime(h.takenAt!)}',
                            style: theme.textTheme.labelLarge,
                          ),
                          subtitle: Text.rich(
                            TextSpan(
                              children: [
                                for (final p in splitSnippet(h.snippet))
                                  TextSpan(
                                    text: p.text,
                                    style: p.match
                                        ? const TextStyle(
                                            fontWeight: FontWeight.bold,
                                          )
                                        : null,
                                  ),
                              ],
                            ),
                            maxLines: 3,
                            overflow: TextOverflow.ellipsis,
                          ),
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

class _Message extends StatelessWidget {
  const _Message(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: const EdgeInsets.all(32),
      child: Text(text, textAlign: TextAlign.center),
    ),
  );
}
