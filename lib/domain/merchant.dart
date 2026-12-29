/// Finds who was paid in the text a bank prints, such as
/// "UPI/DR/612345678901/SWIGGY/YESB/swiggy@ybl/Payment".
abstract final class Merchant {
  static final _noise = RegExp(
      r'^(?:upi|neft|imps|rtgs|ach|nach|ecs|pos|atm|atw|nwd|mmt|bil|billpay|ib|mb|inb|cms|si|'
      r'ft|tpt|p2p|p2m|p2a|dr|cr|d|c|db|to|by|from|for|of|via|the|and|ref|no|txn|trf|transfer|'
      r'payment|payments?|paid|pay|collect|request|debit|credit|card|ecom|pur|purchase|online|'
      r'others?|na|null|self|bank|mandate|autopay|auto|inr|rs|int|'
      r'sbin|hdfc|icic|utib|kkbk|yesb|punb|barb|cnrb|ubin|idib|ioba|idfb|indb|fdrl|airp|pytm|axis)$',
      caseSensitive: false);
  static final _apart = RegExp(r'[/|:*_]+|-+|\s{2,}');

  static String name(String text) {
    String clean(String p) => p
        .split(RegExp(r'\s+'))
        .where((w) =>
            !_noise.hasMatch(w) &&
            !RegExp(r'\d{4,}|^[x*\d#.,]+$', caseSensitive: false).hasMatch(w) &&
            !RegExp(r'^[A-Z]{4}0').hasMatch(w))
        .join(' ')
        .replaceAll(RegExp(r"[^\p{L}\p{N}&.' ]", unicode: true), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final parts = [
      for (final p in text.split(_apart))
        if (!p.contains('@')) clean(p)
    ].where((p) => RegExp(r'\p{L}{2,}', unicode: true).hasMatch(p)).toList();
    var best = parts.firstOrNull ?? '';
    if (best.isEmpty) {
      // Only a UPI address is left to go by.
      best = clean(RegExp(r'([\w.-]+)@').firstMatch(text)?[1]?.replaceAll(RegExp(r'[.\d_-]+'), ' ') ?? '');
    }
    if (best.isEmpty) best = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (best.length > 40) best = best.substring(0, 40).trim();
    return best
        .split(' ')
        .map((w) => w.length > 1 && w == w.toUpperCase() ? w[0] + w.substring(1).toLowerCase() : w)
        .join(' ');
  }

  static String key(String text) => name(text).toLowerCase();
}
