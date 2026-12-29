import '../core/constants/app_strings.dart';
import '../core/utils/format.dart';

/// Takes repeated sentences and filler out of what the AI wrote. [earlier]
/// holds its answers before this one in the same chat.
String tidyReply(String raw, {Iterable<String> earlier = const []}) {
  final seen = <String>{}, told = <String>{}, here = <String>{};
  for (final e in earlier) {
    told.addAll(_figures(e));
    for (final line in e.split('\n')) {
      seen.addAll(_sentences(line.replaceFirst(_mark, '')).map(_key).where(_counts));
    }
  }
  final out = <String>[];
  // Shown only once something is left to say under them.
  final headings = <String>[];
  var skipping = false, direct = false;
  for (final line in raw.split('\n')) {
    final h = _heading.firstMatch(line.trim());
    if (h != null) {
      final title = (h[1] ?? h[2] ?? h[3])!;
      skipping = _filler.hasMatch(title.trim());
      headings.clear();
      if (!skipping) headings.add(line);
      continue;
    }
    if (skipping) continue;
    if (_labelOnly.hasMatch(line.replaceFirst(_mark, ''))) {
      headings
        ..removeWhere((h) => !h.startsWith('#'))
        ..add(line);
      continue;
    }
    final tip = _tip.hasMatch(line);
    // A tip must bring a figure the answer has not given yet.
    if (tip && here.containsAll(_figures(line))) continue;
    here.addAll(_figures(line));
    if (line.trim().isEmpty) {
      if (out.isNotEmpty && out.last.isNotEmpty) out.add('');
      continue;
    }
    final mark = _mark.firstMatch(line)?[0] ?? '';
    final kept = <String>[];
    for (final s in _sentences(line.substring(mark.length))) {
      final k = _key(s);
      // The direct answer always stays, even when it was asked before.
      if (_counts(k) && !seen.add(k) && direct) continue;
      // The same figures in new words are still a repeat.
      final figures = _figures(s);
      if (direct && figures.isNotEmpty && told.containsAll(figures)) continue;
      if (_empty.hasMatch(s)) continue;
      kept.add(s);
    }
    direct = true;
    if (kept.isEmpty) continue;
    if (headings.isNotEmpty) {
      if (out.isNotEmpty && out.last.isNotEmpty) out.add('');
      out.addAll(headings);
      headings.clear();
    }
    final said = kept.join(' ');
    out.add('$mark${tip ? said.replaceFirst(_tipWord, AppStrings.tip) : said}');
  }
  return out.join('\n').trim();
}

final _heading = RegExp(r'^(?:#{1,6}\s+(.+)|\*\*([^*:]+)\*\*|(what to do next|next steps?):?)$',
    caseSensitive: false);
final _filler = RegExp(
    r'^\**(?:what (?:to|you (?:can|should|could)) do|next steps?|recommend|action|conclusion|summary|in short|key takeaway)',
    caseSensitive: false);
final _mark = RegExp(r'^\s*(?:(?:[*\-•+]\s+)+|\d{1,2}[.)]\s+)');
final _label = RegExp(r'^\s*\*\*[^*]+?:?\*\*:?\s*');
final _labelOnly = RegExp(r'^\s*\*\*[^*]+\*\*:?\s*$');

/// A suggestion with no figure in it is only general advice.
final _tip = RegExp(r'^\W*tip\b', caseSensitive: false);
final _tipWord = RegExp(r'\btip\b', caseSensitive: false);
final _empty = RegExp(r'^\s*\*{0,2}(?:loan name|name)\s*:', caseSensitive: false);

Set<String> _figures(String s) =>
    {for (final m in Fmt.amount.allMatches(s)) m[0]!};
List<String> _sentences(String s) =>
    s.split(RegExp(r'(?<=[.!?])\s+(?=\p{Lu}|[*\p{Sc}])|(?<=।)\s+', unicode: true)).where((x) => x.trim().isNotEmpty).toList();
String _key(String s) =>
    s.replaceFirst(_label, '').toLowerCase().replaceAll(RegExp(r'[^\p{L}\p{N}]', unicode: true), '');
bool _counts(String key) => key.length >= 12;
