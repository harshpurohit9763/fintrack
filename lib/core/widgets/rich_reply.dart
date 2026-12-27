import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Shows the simple formatting the AI writes: headings, bullets, numbered
/// lists, bold, italic and rules. Anything else is shown as plain text.
class RichReply extends StatelessWidget {
  const RichReply(this.text, {super.key});
  final String text;

  static final _heading = RegExp(r'^#{1,6}\s+(.*)$');
  static final _bullet = RegExp(r'^(\s*)(?:[*\-•+]\s+)+(.*)$');
  static final _number = RegExp(r'^(\s*)(\d{1,2})[.)]\s+(.*)$');
  static final _rule = RegExp(r'^\s*([-*_])\1{2,}\s*$');
  static final _tableRule = RegExp(r'^\s*\|?[\s:|\-]+\|[\s:|\-]*$');
  static final _inline =
      RegExp(r'\*\*(.+?)\*\*|__(.+?)__|`(.+?)`|(?<![*\w])\*(?!\s)([^*]+?)\*(?![*\w])');

  @override
  Widget build(BuildContext context) {
    final out = <Widget>[];
    var gap = false;
    void add(Widget w, [double space = AppDimens.xxs]) {
      if (out.isNotEmpty) out.add(SizedBox(height: gap ? AppDimens.sm : space));
      out.add(w);
      gap = false;
    }

    for (final line in text.trimRight().split('\n')) {
      if (line.trim().isEmpty) {
        gap = true;
        continue;
      }
      if (_rule.hasMatch(line) || _tableRule.hasMatch(line)) continue;
      final h = _heading.firstMatch(line);
      if (h != null) {
        gap = out.isNotEmpty;
        add(Text(_plain(h[1]!),
            style: context.t.strong
                .copyWith(color: context.c.primary, fontWeight: FontWeight.w700)));
        continue;
      }
      final b = _bullet.firstMatch(line), n = _number.firstMatch(line);
      if (b != null) {
        add(_item(context, b[1]!, null, b[2]!));
      } else if (n != null) {
        add(_item(context, n[1]!, '${n[2]}.', n[3]!));
      } else {
        add(Text.rich(_spans(context, line.trim())), AppDimens.xs);
      }
    }
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: out);
  }

  Widget _item(BuildContext context, String indent, String? mark, String text) => Padding(
        padding: EdgeInsets.only(left: indent.length >= 2 ? AppDimens.md : 0),
        child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
          if (mark == null)
            Padding(
              padding: const EdgeInsets.only(top: AppDimens.xs, right: AppDimens.xs),
              child: Container(
                  width: AppDimens.bullet,
                  height: AppDimens.bullet,
                  decoration: BoxDecoration(color: context.c.primary, shape: BoxShape.circle)),
            )
          else
            Padding(
              padding: const EdgeInsets.only(right: AppDimens.xs),
              child: Text(mark,
                  style: context.t.strong.copyWith(color: context.c.primary)),
            ),
          Expanded(child: Text.rich(_spans(context, text))),
        ]),
      );

  /// While a reply is still coming, its last ** has no partner yet.
  static String _plain(String s) => s.replaceAll('**', '').replaceAll('`', '');

  TextSpan _spans(BuildContext context, String s) {
    final spans = <TextSpan>[];
    var at = 0;
    for (final m in _inline.allMatches(s)) {
      if (m.start > at) spans.add(TextSpan(text: _plain(s.substring(at, m.start))));
      final bold = m[1] ?? m[2] ?? m[3];
      spans.add(bold != null
          ? TextSpan(text: _plain(bold), style: const TextStyle(fontWeight: FontWeight.w700))
          : TextSpan(text: m[4], style: const TextStyle(fontStyle: FontStyle.italic)));
      at = m.end;
    }
    if (at < s.length) spans.add(TextSpan(text: _plain(s.substring(at))));
    return TextSpan(style: context.t.body, children: spans);
  }
}
