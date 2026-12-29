import 'enums.dart';

/// Words the chat uses to tell which form a message is about.
abstract final class FormWords {
  static RegExp _r(String s) => RegExp(s, caseSensitive: false);

  static const _add = r'(?:add|create|new|set\s?up|record|register|enter|save|start|put|note|log|make|open)';
  static final startsAdd = _r('^\\s*$_add\\b');
  static final polite = _r(
      r"^\s*(?:hey|hi|hello|ok|okay|so|please|pls|kindly|can you|could you|will you|would you|can i|could i|may i|"
      r"i want to|i want you to|i wanna|i need to|i would like to|i'd like to|let me|let's|help me(?: to)?|just|also|now)\b[\s,]*");
  static final courtesy = _r(r'^\s*(?:hey|hi|hello|ok|okay|so|please|pls|kindly|just|also)\b[\s,]*');
  static final asking = _r(
      r"\?\s*$|^\s*(?:what|what's|how|which|when|where|why|who|should|would|could|can|will|is|are|do|does|did|am|if|"
      r"show|tell|compare|explain|calculate|suggest|help)\b|"
      r'\b(?:what (?:if|happens|will|would)|if i|should i|how (?:much|many|long)|'
      r'(?:want|planning|plan|going|thinking|like|wish) (?:to|of) (?:take|taking|get|getting|buy|buying|borrow|prepay|pay))\b');

  static final rules = [
    _r(r'\b(?:suggest|generate|make|create|give|build|plan|set\s?up|prepare|recommend|need|want|add|design|propose)\b.*\brules?\b'),
    _r(r'\b(?:split|divide|distribute|allocate)\b.{0,20}\b(?:salary|income|earnings)\b'),
    _r(r'\b(?:salary|income)\b.{0,12}\b(?:split|division|allocation|plan)\b'),
  ];

  static final loan = _r(r'\bloans?\b');
  static final took = _r(r"\b(?:took|taken|take|got|have|has|availed|sanctioned|disbursed)\b");
  static final emi = _r(r'\bemis?\b');
  static final paid = _r(r'\b(?:paid|pay|paying|spent)\b');
  static final loanTypes = <(RegExp, LoanCategory)>[
    (_r(r'\btop[\s-]?up\b|\brenovation\b'), LoanCategory.topUp),
    (_r(r'\b(?:home|house|housing|flat|property|mortgage)\b'), LoanCategory.home),
    (_r(r'\b(?:car|vehicle|bike|two[\s-]?wheeler|scooter|auto)\b'), LoanCategory.car),
    (_r(r'\b(?:education|student|study)\b'), LoanCategory.education),
    (_r(r'\bpersonal\b'), LoanCategory.personal),
    (_r(r'\bcredit\s?card\b'), LoanCategory.creditCard),
    (_r(r'\bgold\b'), LoanCategory.gold),
    (_r(r'\b(?:other|business|consumer)\b'), LoanCategory.other),
  ];
  static final flat =
      _r(r'\b(?:flat (?:rate|interest)|simple interest|flat basis)\b');

  static final banks = <(RegExp, String)>[
    (_r(r'\bhdfc(?: bank)?\b'), 'HDFC Bank'),
    (_r(r'\b(?:sbi|state bank(?: of india)?)\b'), 'SBI'),
    (_r(r'\bicici(?: bank)?\b'), 'ICICI Bank'),
    (_r(r'\baxis(?: bank)?\b'), 'Axis Bank'),
    (_r(r'\bkotak(?: mahindra)?(?: bank)?\b'), 'Kotak Mahindra Bank'),
    (_r(r'\b(?:pnb|punjab national bank)\b'), 'PNB'),
    (_r(r'\b(?:bob|bank of baroda)\b'), 'Bank of Baroda'),
    (_r(r'\bbank of india\b'), 'Bank of India'),
    (_r(r'\bcanara(?: bank)?\b'), 'Canara Bank'),
    (_r(r'\bunion bank(?: of india)?\b'), 'Union Bank'),
    (_r(r'\bidfc(?: first)?(?: bank)?\b'), 'IDFC First Bank'),
    (_r(r'\bidbi(?: bank)?\b'), 'IDBI Bank'),
    (_r(r'\byes bank\b'), 'Yes Bank'),
    (_r(r'\bindusind(?: bank)?\b'), 'IndusInd Bank'),
    (_r(r'\bfederal bank\b'), 'Federal Bank'),
    (_r(r'\bbajaj(?: finserv| finance| housing finance)?\b'), 'Bajaj Finserv'),
    (_r(r'\blic(?: housing(?: finance)?| hfl)?\b'), 'LIC Housing Finance'),
    (_r(r'\btata capital\b'), 'Tata Capital'),
    (_r(r'\baditya birla(?: capital)?\b'), 'Aditya Birla Capital'),
    (_r(r'\bmuthoot(?: finance)?\b'), 'Muthoot Finance'),
    (_r(r'\bmanappuram\b'), 'Manappuram Finance'),
  ];

  static final iou = _r(r'\b(?:lent|loaned|borrowed|udhaa?r|owes? me|i owe)\b');
  static final borrowed = _r(r'\b(?:i owe|i borrowed|borrowed)\b');
  static final fromMe = _r(r'\bfrom me\b');

  static final prepaid =
      _r(r'\b(?:pre-?paid|part[\s-]?payment|pre-?pay(?:ment)?|paid (?:an? )?extra)\b');
  static final notLoanPrepaid = _r(r'\b(?:recharge|sim|mobile|phone|plan|card)\b');
  static final rateWord = _r(r'\b(?:roi|interest rate|rate of interest|rate)\b');
  static final changed = _r(
      r'\b(?:changed?|became|increased|raised|reduced|decreased|is now|now|went|cut|dropped|revised|updated?|hiked)\b');

  static final newCard = _r(
      '\\b(?:$_add|got|have|took)\\s+(?:(?!by\\b|via\\b|using\\b|with\\b|on\\b)[a-z]+\\s+){0,4}?credit\\s?card\\b(?!\\s*(?:bill|payment|dues?))');
  static final cardNoise =
      _r('\\b(?:$_add|got|have|took|a|an|my|the|i|credit|card|named|called|name)\\b');

  static final assetWord = _r(r'\b(?:assets?|investments?)\b');
  static final worth = _r(r'\b(?:worth|value|valued|valuation|costs?|price)\b');
  static final owning = _r("^\\s*(?:$_add|i (?:own|have|hold|bought)|my)\\b");
  static final notAsset = _r(
      r'\b(?:tax|rent|maintenance|wash|service|insurance|repair|cleaning|emi|parking|fuel|petrol|bill|sip)\b');
  static final assets = <(RegExp, AssetType)>[
    (_r(r'\b(?:mutual funds?|elss|index funds?)\b'), AssetType.mutualFund),
    (_r(r'\b(?:fd|fixed deposits?|recurring deposits?|ppf|epf|nps)\b'), AssetType.fixedDeposit),
    (_r(r'\b(?:stocks?|shares?|equity)\b'), AssetType.stocks),
    (_r(r'\b(?:gold|silver|jewell?ery)\b'), AssetType.gold),
    (_r(r'\b(?:property|flat|house|apartment|plot|land|shop|villa|home)\b'), AssetType.property),
    (_r(r'\b(?:car|bike|scooter|scooty|vehicle)\b'), AssetType.vehicle),
  ];

  /// Also bought in daily life, so these need their value said.
  static final everyday = _r(r'\b(?:car|bike|scooter|scooty|vehicle|flat|house|home|shop|gold|silver|jewell?ery)\b');

  static final every = <(RegExp, int)>[
    (_r(r'\b(?:half[\s-]?yearly|every (?:6|six) months?|twice a year)\b'), 6),
    (_r(r'\b(?:quarterly|every (?:3|three) months?|(?:every|each|per) quarter)\b'), 3),
    (_r(r'\b(?:every (?:2|two) months?|every other month|alternate months?|bi-?monthly)\b'), 2),
    (_r(r'\b(?:yearly|annual(?:ly)?|(?:every|each|per|a) year|once a year|every 12 months)\b'), 12),
    (_r(r'\b(?:monthly|(?:every|each|per|a) month|every 1 month)\b'), 1),
  ];
  static final repeating = _r(r'\b(?:recurring|repeating|repeats?|subscription)\b');
  static final billish = _r(
      r'\b(?:bills?|subscription|rent|insurance|premium|maintenance|sip|recharge|wifi|broadband|electricity|tax|fees?|recurring|repeating|netflix|spotify)\b');
  static final blankBill = _r(r'\b(?:bills?|reminder|recurring (?:entry|expense|payment)|repeating (?:entry|expense|payment))\s*$');
  static final income = _r(r'\b(?:salary|stipend|wages|income|rent (?:received|from))\b');
  static final blankEntry = _r(
      '^\\s*$_add\\s+(?:an?\\s+|my\\s+|new\\s+|some\\s+)*(expenses?|spending|income|salary|entry|entries|transactions?)\\W*\$');
  static final coming =
      _r(r'\b(?:expecting|expected|will (?:get|receive|come|be credited)|to receive|is coming)\b');

  /// Lines that add to the loan or asset named just above them.
  static final detail = _r(
      r'\b(?:rate|roi|interest|tenure|emi|amount|start(?:ed|s|ing)?|first|bank|lender|years?|months?|value|growth|grows|due|'
      r'statement|name|type|principal|date|person|return|flat|reducing)\b|%');

  static final nameNoise = _r(
      '\\b(?:$_add|i|we|my|our|a|an|the|own|have|has|hold|bought|asset|assets|investment|investments|is|are|was|of|in|'
      r'worth|value|valued|valuation|costs?|price|named|called|name|growing|grows?|growth|at|by|for|rs|inr|rupees?|'
      r'recurring|repeating|repeats?|reminder|due|next|last|on|paid|from|to|and|with|each|every|per|amount|as|current|currently|about|around|yearly|now|expense)\b');
  static const notPerson = {
    'a', 'an', 'the', 'my', 'some', 'money', 'rs', 'inr', 'rupees', 'rupee', 'cash', 'to', 'from', 'for',
    'on', 'at', 'by', 'in', 'of', 'me', 'i', 'and', 'yesterday', 'today', 'as', 'due', 'back', 'will', 'who',
    'he', 'she', 'they', 'loan', 'amount', 'via', 'upi', 'return', 'returned', 'returning', 'with', 'lakh', 'k',
  };
}
