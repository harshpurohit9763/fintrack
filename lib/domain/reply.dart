import 'dart:convert';

import 'entry_draft.dart';
import 'form_draft.dart';

/// Something drawn below an answer. Amounts are paise.
sealed class ReplyBlock {
  const ReplyBlock(this.title);
  final String title;
  Map<String, dynamic> toJson();

  static ReplyBlock? fromJson(Map m) {
    final title = m['title'] as String;
    return switch (m['type']) {
      'facts' => FactsBlock(title, [
          for (final r in m['rows'] as List) (r[0] as String, r[1] as String, r[2] as bool)
        ]),
      'lines' => LinesBlock(title, (m['labels'] as List).cast<String>(), [
          for (final s in m['series'] as List)
            (s[0] as String, (s[1] as List).cast<int>())
        ]),
      'bars' => BarsBlock(
          title, [for (final r in m['rows'] as List) (r[0] as String, r[1] as int)]),
      'months' => MonthsBlock(title,
          [for (final r in m['rows'] as List) (r[0] as String, r[1] as int, r[2] as int)]),
      _ => null,
    };
  }
}

/// Label and value; true marks the good news.
class FactsBlock extends ReplyBlock {
  const FactsBlock(super.title, this.rows);
  final List<(String, String, bool)> rows;
  @override
  Map<String, dynamic> toJson() => {
        'type': 'facts',
        'title': title,
        'rows': [for (final r in rows) [r.$1, r.$2, r.$3]]
      };
}

/// Balances over time. With two series, the first is how things stand now.
class LinesBlock extends ReplyBlock {
  const LinesBlock(super.title, this.labels, this.series);
  final List<String> labels;
  final List<(String, List<int>)> series;
  @override
  Map<String, dynamic> toJson() => {
        'type': 'lines',
        'title': title,
        'labels': labels,
        'series': [for (final s in series) [s.$1, s.$2]]
      };
}

class BarsBlock extends ReplyBlock {
  const BarsBlock(super.title, this.rows);
  final List<(String, int)> rows;
  @override
  Map<String, dynamic> toJson() => {
        'type': 'bars',
        'title': title,
        'rows': [for (final r in rows) [r.$1, r.$2]]
      };
}

/// Money in and out by month.
class MonthsBlock extends ReplyBlock {
  const MonthsBlock(super.title, this.rows);
  final List<(String, int, int)> rows;
  @override
  Map<String, dynamic> toJson() => {
        'type': 'months',
        'title': title,
        'rows': [for (final r in rows) [r.$1, r.$2, r.$3]]
      };
}

/// What comes with a message besides its words.
class ReplyExtra {
  const ReplyExtra({this.blocks = const [], this.next = const [], this.drafts = const [], this.forms = const [], this.ai = false});
  final List<ReplyBlock> blocks;

  /// Worded by the AI rather than by the app.
  final bool ai;

  /// Questions to ask next.
  final List<String> next;
  final List<EntryDraft> drafts;
  final List<FormDraft> forms;

  ReplyExtra copyWith({List<EntryDraft>? drafts, List<FormDraft>? forms}) => ReplyExtra(
      blocks: blocks, next: next, ai: ai, drafts: drafts ?? this.drafts, forms: forms ?? this.forms);

  String encode() => blocks.isEmpty && next.isEmpty && drafts.isEmpty && forms.isEmpty && !ai
      ? ''
      : jsonEncode({
          'blocks': [for (final b in blocks) b.toJson()],
          'next': next,
          'drafts': [for (final d in drafts) d.toJson()],
          if (ai) 'ai': true,
          if (forms.isNotEmpty) 'forms': [for (final f in forms) f.toJson()],
        });

  static ReplyExtra decode(String s) {
    if (s.isEmpty) return const ReplyExtra();
    final m = jsonDecode(s) as Map;
    return ReplyExtra(
      blocks: [for (final b in m['blocks'] as List) ?ReplyBlock.fromJson(b as Map)],
      next: (m['next'] as List).cast<String>(),
      drafts: [for (final d in m['drafts'] as List) EntryDraft.fromJson(d as Map)],
      // Not in chats kept by older versions.
      forms: [for (final f in m['forms'] as List? ?? const []) FormDraft.fromJson(f as Map)],
      ai: m['ai'] == true,
    );
  }
}
