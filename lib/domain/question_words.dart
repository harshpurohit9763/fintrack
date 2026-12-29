/// Words that tell what a question is about, for answering without the AI.
abstract final class QuestionWords {
  static RegExp _r(String s) => RegExp(s, caseSensitive: false);

  /// Paise. Smaller numbers in a question are counts, not money.
  static const leastAmount = 10000;

  static const months = ['jan', 'feb', 'mar', 'apr', 'may', 'jun', 'jul', 'aug', 'sep', 'oct', 'nov', 'dec'];
  static final month = _r(
      r'\b(jan(?:uary)?|feb(?:ruary)?|march|mar|apr(?:il)?|(?<=\b(?:in|by|of|for|during|last|next|till|until) )may|may(?= 20\d\d)|june?|july?|aug(?:ust)?|sept?(?:ember)?|oct(?:ober)?|nov(?:ember)?|dec(?:ember)?)\b\.?,?\s*(20\d\d)?');
  static final year = _r(r'\b(20\d\d)\b');
  static final after = _r(r'\b(?:in|after|next|over)\s+(\d{1,2})\s*(years?|yrs?|months?)\b');
  static final span = _r(r'\b\d{1,2}\s*(?:years?|yrs?|months?)\b');
  static final lastMonth = _r(r'\b(?:last|previous) month\b');
  static final lastMonths = _r(r'\b(\d{1,2})\s*months?\b');
  static final percent = _r(r'(\d{1,2}(?:\.\d+)?)\s*(?:%|per\s?cent\b)');

  static final people = _r(r'\b(?:owes? me|lent|lend|borrowed|who owes|i owe (?:to )?(?:people|friends?|anyone|someone))\b');
  static final move = _r(
      r'\b(?:switch(?:ing)?|refinanc(?:e|ing)|balance transfer|(?:transfer|move|shift)(?:ring|ing)? (?:my |the )?(?:\w+ )?loan|(?:another|other|new|different) bank)\b');
  static final invest = _r(
      r'\b(?:pre-?\s?pay\w*|loan|emi)\b.*\bor\b.*\binvest\w*|\binvest\w*\b.*\bor\b.*\b(?:pre-?\s?pay\w*|loan)\b|\binvest\w*\b.*\binstead\b');
  static final goals = _r(
      r'\b(?:goals?|emergency (?:fund|money)|rainy day|yearly costs?|(?:put|set|keep) aside)\b');
  static final debtFree = _r(r'\bdebt[\s-]?free\b|\ball (?:my |the )?loans? (?:end|finish|over|close)');
  static final loan = _r(r'\bloans?\b');
  static final loanish = _r(
      r'\b(?:loans?|emis?|roi|interest|owe|owed|outstanding|pending|tenure|principal|debts?|debt[\s-]?free|rate)\b');
  static final extra = _r(r'\b(?:pre-?\s?pay(?:ing|ment)?s?|part[\s-]?payment|extra|lump ?sum|pay off|close)\b');
  static final monthly = _r(r'\b(?:(?:every|each|per|a) month|monthly)\b');
  static final choosing = _r(r'\b(?:which|split|both|between|all|divide|either)\b');
  static final compare = _r(r'\b(?:compare|comparison|month by month|trend|last \d+ months|past \d+ months)\b');
  static final safe = _r(r'\b(?:safe(?:ly)?|guilt[\s-]?free|can i spend|left to spend|afford|money left)\b');
  static final dues = _r(r'\b(?:dues?|upcoming|coming up|bills?)\b');
  static final cards = _r(r'\bcredit\s?cards?\b|\bcard (?:bill|dues?)\b');
  static final assets = _r(r'\b(?:net ?worth|assets?|investments?|property|wealth)\b');
  static final spending = _r(
      r'\b(?:spen[dt]|spending|overspen[dt]|expenses?|where did|income|earn(?:ed)?|salary|saved?|savings?|budget|this month|last month)\b');
  static final over = _r(r'\b(?:overspen[dt]|over (?:my )?budget|too much)\b');
  static final earned = _r(r'\b(?:income|earn(?:ed)?|salary)\b');
  static final saved = _r(r'\b(?:saved?|savings?)\b');

  static final ends = _r(r'\b(?:ends?|ending|finish(?:ed)?|over|close[ds]?|debt[\s-]?free|how long|when will|tenure)\b');
  static final interest = _r(r'\binterest\b(?! rate)');
  static final emi = _r(r'\bemis?\b');
  static final rate = _r(r'\b(?:roi|interest rate|rate)\b');

  /// Any of the four above: the question is about one detail of a loan.
  static final detail = RegExp(
      [ends, interest, emi, rate].map((r) => r.pattern).join('|'), caseSensitive: false);
}
