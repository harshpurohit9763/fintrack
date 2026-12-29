import 'enums.dart';

/// Words the chat uses to read entries. Keys are the icons of the built-in
/// categories, which never change.
abstract final class EntryWords {
  static const categories = <String, List<String>>{
    'groceries': [
      'grocery', 'groceries', 'vegetable', 'vegetables', 'sabzi', 'fruit', 'fruits', 'milk',
      'kirana', 'ration', 'bigbasket', 'blinkit', 'zepto', 'instamart', 'dmart', 'eggs', 'atta',
    ],
    'food': [
      'swiggy', 'zomato', 'food', 'lunch', 'dinner', 'breakfast', 'snack', 'snacks', 'tea',
      'chai', 'coffee', 'restaurant', 'hotel food', 'pizza', 'burger', 'biryani', 'vada pav',
      'juice', 'ice cream', 'dominos', 'mcdonalds', 'kfc', 'starbucks', 'cake', 'sweets', 'cafe',
    ],
    'transport': [
      'train', 'local', 'metro', 'bus', 'auto', 'rickshaw', 'taxi', 'cab', 'uber', 'ola',
      'rapido', 'petrol', 'diesel', 'fuel', 'cng', 'parking', 'toll', 'fastag', 'bike service',
    ],
    'travel': ['flight', 'trip', 'vacation', 'holiday', 'resort', 'oyo', 'makemytrip', 'visa'],
    'home': ['house rent', 'room rent', 'flat rent', 'pg rent', 'rent'],
    'bills': [
      'electricity', 'light bill', 'water bill', 'gas bill', 'gas cylinder', 'wifi', 'internet',
      'broadband', 'recharge', 'mobile bill', 'phone bill', 'maintenance', 'house tax',
      'property tax', 'insurance', 'dth', 'bill',
    ],
    'shopping': [
      'amazon', 'flipkart', 'myntra', 'ajio', 'meesho', 'nykaa', 'clothes', 'shoes', 'shirt',
      'shopping', 'jeans', 'dress',
    ],
    'health': [
      'medicine', 'medicines', 'doctor', 'hospital', 'pharmacy', 'chemist', 'gym', 'dentist',
      'apollo', 'pharmeasy', 'test report', 'clinic',
    ],
    'entertainment': [
      'movie', 'netflix', 'hotstar', 'prime video', 'spotify', 'youtube', 'game', 'concert',
      'bookmyshow', 'party',
    ],
    'education': ['school', 'college', 'course', 'tuition', 'books', 'book', 'udemy', 'exam fee'],
    'card': ['credit card'],
  };

  static const income = <String, List<String>>{
    'salary': ['salary', 'stipend', 'wages'],
    'rent': ['rent received', 'rent from', 'received rent', 'got rent', 'tenant'],
    'oneTime': [
      'received', 'refund', 'reimbursement', 'reimbursed', 'cashback', 'bonus', 'freelance',
      'credited', 'earned', 'income', 'sold', 'dividend', 'gift from', 'interest received',
      'got paid',
    ],
  };

  static final modes = <(RegExp, PaymentMode)>[
    (RegExp(r'\b(credit\s*card|cc)\b', caseSensitive: false), PaymentMode.creditCard),
    (RegExp(r'\b(debit\s*card|atm card)\b', caseSensitive: false), PaymentMode.debitCard),
    (
      RegExp(r'\b(upi|g\s?pay|google pay|phone\s?pe|paytm|bhim)\b', caseSensitive: false),
      PaymentMode.upi
    ),
    (RegExp(r'\b(net\s*banking|neft|imps|rtgs|bank transfer)\b', caseSensitive: false),
        PaymentMode.netBanking),
    (RegExp(r'\b(cash)\b', caseSensitive: false), PaymentMode.cash),
  ];

  static final emi = RegExp(r'\b(emis?|loan (payment|instal?lment))\b', caseSensitive: false);
  static final loanFee = RegExp(r'\b(fees?|charges?|processing|stamp|file)\b', caseSensitive: false);
  static final cardBill = RegExp(
      r'\b(credit\s*card|card)\s+(bill|payment|dues?)\b|\bbill of\b.*\bcard\b',
      caseSensitive: false);

  static final billWord = RegExp(r'\b(bill|dues?)\b', caseSensitive: false);

  /// Signs that a message with amounts asks something instead of listing
  /// what was spent.
  static final asking = RegExp(
      r"\?|\b(what|what's|how|which|should|would|could|why|if i|if my|(can|will|do|did|am|shall) (i|you|we|my)|"
      r'suggest|advice|compare|calculate|prepay|pre payment|prepayment|per month|a month|monthly|'
      r'expect|expecting|expected|budget)\b|^\s*(tell|show|explain|give|help)\b',
      caseSensitive: false);

  static final agreeing = RegExp(
      r"^\W*((yes|yep|yeah|ok|okay|haan|ha|sure|perfect)\b\W*)*"
      r"((it'?s |its |all |they are |everything is |that'?s |this is |looks? |the data is )*"
      r'(all )?(correct|right|good|fine|ok|okay)\b\W*)?'
      r'((please |just |and |now )*(add|save|confirm)\b( (it|them|all|these|this|everything|of|the|entries|data|now|please|in)\b)*)?\W*$',
      caseSensitive: false);

  /// Numbers before these are counts, not money.
  static const counted =
      r'(?:x|tickets?|kgs?|kilos?|g|gm|grams?|lit(?:er|re)s?|ltr|pcs?|pieces?|packets?|plates?|cups?|'
      r'people|persons?|days?|months?|years?|times|nos?|dozen|km|items?)';

  /// Taken off both ends of a description.
  static const filler = {
    'i', 'we', 'have', 'has', 'had', 'add', 'added', 'spent', 'spend', 'paid', 'pay', 'paying',
    'bought', 'buy', 'gave', 'give', 'took', 'take', 'for', 'on', 'as', 'to', 'of', 'at', 'in',
    'by', 'via', 'using', 'through', 'with', 'from', 'the', 'my', 'a', 'an', 'was', 'were', 'is',
    'are', 'also', 'and', 'then', 'rs', 'inr', 'rupees', 'rupee', 'today', 'worth', 'it', 'all',
    'expense', 'expenses', 'entry', 'cost', 'costs', 'costed', 'date', 'dated', 'got', 'plus', 'please',
    'these', 'this', 'done', 'mode', 'payment', 'back',
  };
}
