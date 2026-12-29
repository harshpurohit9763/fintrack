import '../../domain/form_draft.dart';
import '../../domain/enums.dart';

/// Every word shown in the app.
abstract final class AppStrings {
  static const app = 'FinTrack';

  // Common
  static const cancel = 'Cancel', close = 'Close', back = 'Back', save = 'Save';
  static const delete = 'Delete', remove = 'Remove', edit = 'Edit', add = 'Add', stop = 'Stop';
  static const choose = 'Choose', chooseDate = 'Choose a date', useDate = 'Use this date';
  static const saved = 'Saved', seeAll = 'See all', settings = 'Settings', set = 'Set';
  static const optional = 'Optional';

  // Tabs
  static const home = 'Home', loans = 'Loans', money = 'Money', assets = 'Assets', chat = 'Chat';

  // Home
  static const left = 'Left this month', short = 'Short this month';
  static const goneOut = 'Gone out this month';
  static const emi = 'EMI', spent = 'Spent', income = 'Income', savedLabel = 'Left';
  static const nextDue = 'Next EMI', confirmTitle = 'Did these happen?';
  static const confirmYes = 'Yes, add it', confirmSkip = 'Skip';
  static const insights = 'Worth knowing', netWorth = 'Net worth';
  static const owned = 'You own', owed = 'You owe', repaidLabel = 'repaid';
  static const welcome = 'Start with your numbers';
  static const welcomeBody =
      'Add a loan, your income or an expense. Everything here comes from what you enter.';
  static const addLoan = 'Add loan', addIncome = 'Add income', addExpense = 'Add expense';
  static const remindersOff = 'Reminders are off';
  static const remindersOffBody = 'Allow notifications to hear about an EMI before it is due.';
  static const allow = 'Allow';
  static String incomeOf(String a) => 'of $a income';
  static String dueOn(String d) => 'Due $d';
  static String inDays(int n) => n == 0
      ? 'Today'
      : n == 1
          ? 'Tomorrow'
          : n < 0
              ? '${-n} days late'
              : 'In $n days';

  static const guiltFree = 'Guilt-free to spend';
  static const overBy = 'Over for this month by';
  static const comingUp = 'Coming up';
  static const paidAlready = 'Already paid', recordOther = 'Different amount or date';
  static String perDay(String a, int days) => days == 1 ? 'Today is the last day' : '$a a day for $days days';

  // Income split
  static const splitTitle = 'Income rules';
  static const splitSettingsHint = 'Decide where your income goes each month';
  static const noRules = 'Decide where your income goes';
  static const noRulesBody =
      'Give each part a share, such as 40% for EMIs and 20% for savings. '
      'What is left is yours to spend without worry.';
  static const setRules = 'Set your rules';
  static const addRule = 'Add rule', editRule = 'Edit rule', yourRules = 'Your rules';
  static const ruleName = 'Name', ruleNameHint = 'For example, EMIs, Savings or Stocks';
  static const ruleShare = 'Share', percentOfIncome = '% of income';
  static String shareLeft(String p) => '$p is free to give out.';
  static const ruleCovers = 'What counts under this rule';
  static const ruleCoversHint = 'Optional. With nothing chosen, the money is kept aside.';
  static const ruleCoversTaken =
      'Optional. With nothing chosen, the money is kept aside. '
      'Anything already in another rule is not shown.';
  static const keptAside = 'Kept aside';
  static const splitNoIncome = 'Add this month\'s income to see amounts.';
  static const splitBase = 'Shares are of all income added this month.';
  static const monthIncome = 'Income this month';
  static String ofIncome(String p) => '$p of income';
  static String guiltFreeShare(String p) => 'Guilt-free share, $p';
  static const outsideSpent = 'Spent outside your rules';
  static const outsideDue = 'Bills and EMIs due outside your rules';
  static const rulesOver = 'Rules gone over';
  static const stillDue = 'Still due this month';
  static const leftInRule = 'Left in this rule', overRule = 'Over by';
  static const coverFrom = 'If it goes over, take from';
  static const coverHint = 'If that has nothing left, guilt-free money pays the rest.';
  static const guiltFreeMoney = 'Guilt-free money';
  static const givenAway = 'Used by other rules';
  static String coveredBy(String n) => 'Paid by $n';
  static const fromGuiltFree = 'Paid by guilt-free money';
  static String needsShare(String p) => 'Usually needs about $p of income.';
  static String changeShare(String p) => 'Change to $p';
  static const deleteRule = 'Delete this rule?';
  static const deleteRuleBody = 'Its share goes back to guilt-free money. No entries are deleted.';
  static const errShare = 'Enter a share above zero';
  static String errShareLeft(String p) => 'Only $p is free';
  static String insRuleOver(String n) => '$n is over your rule';
  static String insRuleOverBody(String o, String p, String? by, bool short) =>
      '$o above your $p share. '
      '${by == null ? 'It comes out of guilt-free money.' : short ? '$by pays part, guilt-free money the rest.' : '$by pays for it.'}';

  static const cardBillDue = 'Card bill';

  // Loans
  static const totalPending = 'Total pending';
  static const noLoans = 'No loans yet';
  static const noLoansBody = 'Add a home, car, education, top-up or credit card EMI loan.';
  static const closedLoans = 'Fully repaid';
  static const pendingToday = 'Pending today';
  static String pendingAsOf(String d) => 'Pending as of $d';
  static String afterEmi(String d) => 'After $d EMI';
  static const roi = 'ROI', payoff = 'Ends', emisLeft = 'EMIs left', lender = 'Bank or lender';
  static const borrowed = 'Borrowed', interestPaid = 'Interest paid so far';
  static const interestAhead = 'Interest still to pay', started = 'Started';
  static const preEmi = 'Interest before EMIs began';
  static const topUpOn = 'Top-up on';
  static const changeRoi = 'Change ROI', prepay = 'Prepay', correct = 'Match bank balance';
  static const exportPdf = 'Save schedule as PDF', editLoan = 'Edit loan', more = 'More';
  static const history = 'Changes to this loan', schedule = 'Year by year';
  static const balanceCurve = 'Pending balance', roiMark = 'ROI change';
  static const year = 'Year', paidInYear = 'Total paid', interestInYear = 'Interest';
  static const principalInYear = 'Principal', closingYear = 'Pending at year end';
  static const interestShort = 'Interest', principalShort = 'Principal', remaining = 'Pending';
  static const never = 'Never at this EMI';
  static const neverBody = 'This EMI does not cover the interest, so the loan keeps growing. '
      'Raise the EMI or prepay.';
  static const newEmi = 'New EMI', oldEmi = 'Old EMI';
  static const markPaid = 'Mark as paid', undoPaid = 'Undo payment', amountPaid = 'Amount paid';
  static const paidOn = 'Paid on', markedPaid = 'EMI marked as paid';
  static const dueLabel = 'Due', opening = 'Pending before', closing = 'Pending after';
  static const credits = 'Prepaid or paid late before this EMI';
  static const deleteLoan = 'Delete this loan?';
  static String deleteLoanBody(String n) =>
      '$n, its payments and its ROI history will be removed for good.';
  static const deleteEvent = 'Delete this change?';
  static const deleteEventBody = 'The loan will be recalculated as if it never happened.';
  static const loanAdded = 'Loan added', loanUpdated = 'Loan updated';
  static const originalRate = 'At the start';
  static String fromDate(String d) => 'From $d';
  static String emiMoved(String a, String b) => 'EMI $a to $b';
  static const emiSame = 'EMI stayed the same';
  static String emiNumber(int n) => 'EMI $n';
  static String prepaidLine(String a) => 'Prepaid $a';
  static String correctedLine(String a) => 'Balance set to $a';
  static const emiBucket = 'Loan EMI';
  static String emiOf(String n, int i) => '$n, EMI $i';
  static String prepaymentOf(String n) => '$n, prepayment';

  // Loan form
  static const loanType = 'Type of loan', loanName = 'Name for this loan';
  static const loanNameHint = 'Optional. Handy if you have two of the same type.';
  static const loanAmount = 'Loan amount', roiYearly = 'ROI when the loan started';
  static const perYear = '% a year', startedOn = 'Loan start date', firstEmiOn = 'First EMI date';
  static const firstEmiHint = 'Later EMIs fall on the same day each month.';
  static const tenure = 'Tenure', monthsUnit = 'months', endsOn = 'Last EMI date';
  static const endsHint = 'Set the tenure or this date. Each fills the other.';
  static const endsNeedsFirst = 'Choose the first EMI date first.';
  static const interestType = 'How interest is charged';
  static const reducing = 'Reducing (compound)', flat = 'Simple (flat)';
  static const reducingHint = 'Interest on what is still pending. Most bank loans.';
  static const flatHint = 'Interest on the original amount for the whole tenure.';
  static const restType = 'Interest worked out';
  static const restMonthly = 'Monthly', restDaily = 'Daily';
  static const restHint = 'Your loan agreement says which. Monthly if it does not.';
  static const yourEmi = 'Monthly EMI', emiPlaceholder = 'Fill in amount, ROI and tenure';
  static const emiDifferent = 'My bank charges a different EMI';
  static const bankEmi = 'EMI your bank charges';
  static const parentLoan = 'Home loan it is on';
  static String pastTitle(int n) => n == 1 ? '1 EMI date has passed' : '$n EMI dates have passed';
  static const pastHint = 'Were they all paid on time?';
  static const pastAll = 'All paid on time', pastMe = 'I will mark them';
  static const remindMe = 'Remind me';
  static String remindDay(int d) => d == 0
      ? 'On the day'
      : d == 1
          ? '1 day before'
          : '$d days before';

  // Loan events
  static const newRoi = 'New ROI', effectiveFrom = 'When did it change?';
  static const effectiveHint =
      'The old ROI is used up to this date and the new one after it, even if it was months ago.';
  static const whatChanged = 'What did the bank change?';
  static const prepayAmount = 'Amount prepaid', prepaidOn = 'Date of prepayment';
  static const whatDropped = 'What should come down?';
  static const bankBalance = 'Principal pending as per bank';
  static const balanceOn = 'Balance as of';
  static const balanceHint = 'Copy it from your loan statement. The schedule continues from here.';
  static String effect(EmiEffect e) => switch (e) {
        EmiEffect.changeTenure => 'Tenure',
        EmiEffect.changeEmi => 'EMI',
        EmiEffect.customEmi => 'Both, or a set EMI',
      };
  static String effectBody(EmiEffect e) => switch (e) {
        EmiEffect.changeTenure => 'EMI stays the same',
        EmiEffect.changeEmi => 'Tenure stays the same',
        EmiEffect.customEmi => 'Enter the EMI your bank gave you',
      };
  static String preview(String emi, String end) => 'EMI $emi, ends $end';
  static String previewInterest(String i) => '$i interest still to pay';

  // Money
  static const expense = 'Expense', all = 'All', received = 'Received', spentFilter = 'Spent';
  static const byCategory = 'Where it went', entries = 'Entries', search = 'Search';
  static const amount = 'Amount', description = 'Description', category = 'Category';
  static const date = 'Date', paidBy = 'Paid by', incomeType = 'Type of income';
  static const repeats = 'Repeat';
  static const repeatsHint = 'You will be asked to confirm it each time.';
  static const howOften = 'How often';
  static String every(int months) => switch (months) {
        1 => 'Every month',
        12 => 'Every year',
        _ => 'Every $months months',
      };
  static const varies = 'Amount changes each time';
  static const variesHint = 'Uses the average of the last 3 until the real amount is in.';
  static String about(String a) => 'About $a';
  static String usually(String a) => 'Usually about $a.';
  static const enterBill = 'Enter amount';

  // Expected income
  static const expectedIncome = 'Expected income', addExpected = 'Add expected income';
  static const notYet = 'Not received yet';
  static const notYetHint =
      'Saved as expected. It counts in your month only once you mark it as received.';
  static const expectedOn = 'Expected on', newExpectedDate = 'When do you expect it now?';
  static const gotIt = 'Received', changeDate = 'Change date', incomeAdded = 'Income added';
  static const receivedTitle = 'How much came in?', receivedOn = 'Received on';
  static const noExpected = 'Nothing expected';
  static const noExpectedBody =
      'Add money you are waiting for, such as a reimbursement from your company.';
  static const expectedNote = 'Not counted in your income or budgets until it is received.';
  static const totalExpected = 'Total expected';
  static String movedTo(String d) => 'Moved to $d';
  static String ifReceived(String a) => 'If it all comes, guilt-free becomes $a.';

  // Bills
  static const bills = 'Bills', addBill = 'Add bill', noBills = 'No bills yet';
  static const noBillsBody =
      'Add electricity, gas, water, WiFi or house tax with how often each one comes.';
  static const billName = 'Name', billNameHint = 'For example, Electricity or House tax';
  static const usualAmount = 'Usual amount', usualAmountHint = 'A rough figure is fine to start.';
  static const billsMonthly = 'Works out to, a month';
  static const billsMonthlyHint = 'Yearly and quarterly bills are spread evenly here.';
  static const lastPaidOn = 'Last paid on', billDate = 'Last bill date';
  static const lastPaidHint = 'Optional. The next date is counted from this.';
  static const billDateHint = 'Optional. When the bill was made. Used if there is no payment yet.';
  static const billDateOnly = 'Optional. When this bill was made.';
  static const nextOnHint = 'Worked out for you. Change it if the bill comes on another date.';
  static String nextIs(String d) => 'next $d';
  static String lastPaidLine(String d) => 'Last paid $d';
  static String billedLine(String d) => 'Bill of $d';
  static const regular = 'Other repeating entries';
  static const nothingHere = 'Nothing in this month';
  static const nothingHereBody = 'Add an expense or income to see where your money goes.';
  static const noMatch = 'No matching entries';
  static const trend = 'Last six months', totalOut = 'Total out';
  static const inLabel = 'In', outLabel = 'Out';
  static const editEntry = 'Edit entry', previousMonth = 'Previous month', nextMonth = 'Next month';
  static const deleteEntry = 'Delete this entry?';
  static const deleteEntryBody = 'It will be removed from every total.';
  static const stopRepeat = 'Stop repeating?';
  static const stopRepeatBody = 'Entries you already confirmed stay.';
  static const others = 'Other categories';
  static String ofBudget(String b) => 'of $b budget';

  static const editRepeat = 'Edit repeating entry', nextOn = 'Next date';
  static const keepAmount = 'Use this amount from now on';
  static const duplicateTitle = 'Already added?', addAnyway = 'Add anyway';
  static String duplicateBody(String what, String a, String d) =>
      '$what, $a on $d is already there.';
  static String duplicateBill(String a, String d) => 'A payment of $a on $d is already there.';
  static String duplicateEmi(String what) =>
      'This matches $what. EMIs are counted from the loan, so this would count it twice.';
  static const duplicatePrivate = 'An entry like this one is already there.';
  static const quickAdd = 'Quick add', bill = 'Bill';
  static const moreOptions = 'Date and more options';
  static const noneDue = 'No bills due';
  static const noneDueBody = 'Bills show here from a week before they are due.';
  static const property = 'Which property?';

  // Cards
  static const cards = 'Credit cards', addCard = 'Add card', editCard = 'Edit card';
  static const card = 'Which card?', whichCard = 'Which card did you pay?';
  static const noCards = 'No cards yet';
  static const noCardsBody =
      'Add a card to see what you owe. Purchases paid with it count as spending. '
      'Paying its bill does not, so nothing is counted twice.';
  static const cardName = 'Card name', cardNameHint = 'For example, HDFC Regalia';
  static String owedOn(String d) => 'Owed on $d';
  static const owedHint =
      'Copy it from your bank app. Purchases dated before this day are taken as included.';
  static const statementDay = 'Statement day', dueDay = 'Payment due day';
  static const statementHint = 'The day of the month your bill is made.';
  static String dayOfMonth(int d) => 'Day $d';
  static const owedNow = 'Owed now', billToPay = 'Bill to pay', sinceBill = 'Since the last bill';
  static const inCredit = 'Paid extra';
  static const payBill = 'Record bill payment', billPaid = 'Bill payment recorded';
  static const payBillHint = 'This lowers what you owe. It is not counted as spending.';
  static const purchases = 'Purchases', payments = 'Payments', nothingYet = 'Nothing yet';
  static const isCardBill = 'Is this a card bill payment?';
  static const yesCardBill = 'Yes. Clear what I owe, not spending';
  static const noCardBill = 'No. Count it as spending';
  static const deletePayment = 'Delete this payment?';
  static const deletePaymentBody = 'The amount will be pending again.';
  static const deleteCard = 'Delete this card?';
  static String deleteCardBody(String n) =>
      '$n and its bill payments will be removed. Purchases stay in your spending.';
  static const errOpening = 'Enter the amount, or 0', errDay = 'Choose a day';
  static const errSameDay = 'Must differ from the statement day';

  // Lent and borrowed
  static const ious = 'Lent and borrowed', addIou = 'Add', editIou = 'Edit';
  static const lent = 'I lent', iBorrowed = 'I borrowed', person = 'Person';
  static const owedToYou = 'Owed to you', youOwe = 'You owe';
  static const noIous = 'Nothing lent or borrowed';
  static const noIousBody =
      'Keep track of money between you and other people. It is not counted as income or spending.';
  static const expectedBy = 'Expected back by', repayBy = 'Repay by', noDate = 'No date';
  static const removeDate = 'Remove date';
  static const gotBack = 'Record money received', paidBack = 'Record money repaid';
  static const settled = 'Settled', fullAmount = 'Full amount', leftToSettle = 'Still pending';
  static const deleteIou = 'Delete this record?';
  static String deleteIouBody(String n) => 'The record for $n and its payments will be removed.';
  static String errPaidMore(String a) => '$a is already paid back';
  static const errDueEarly = 'Must be on or after the date';
  static String iouKind(IouKind k) => k == IouKind.lent ? lent : iBorrowed;

  // Planner
  static const planner = 'Prepayment planner';
  static const plannerIntro = 'If you prepay today';
  static const plannerHint =
      'Nothing is saved until you record it. Ask your bank about prepayment charges first.';
  static const bestChoice = 'Saves the most', interestSaved = 'Interest saved';
  static const endsEarlier = 'Ends earlier by', recordPrepay = 'Record this prepayment';
  static const closesLoan = 'Closes the loan', onlyNeeds = 'Only needs';
  static const loanFree = 'No active loans to prepay';

  // Repeating prepayment
  static const oneTime = 'One time', repeatingKind = 'Repeating';
  static const repeatPrepay = 'Repeating prepayment';
  static const editRepeatPrepay = 'Edit repeating prepayment';
  static const repeatPrepayBody =
      'Pay a fixed extra amount regularly and see how much interest it saves.';
  static const alsoExtra = 'I will also pay extra regularly';
  static const alsoExtraHint = 'See the interest it saves and when the loan would end.';
  static const setUpPlan = 'Set it up', startPlan = 'Start this plan';
  static const extraEachTime = 'Extra amount each time', nextPayment = 'Next extra payment on';
  static const untilEnds = 'Until the loan ends', lastPayment = 'Last extra payment on';
  static const stepUp = 'Raise it every year by';
  static const stepUpHint = 'Optional. Handy if your salary grows each year.';
  static const remindExtra = 'Remind me about the extra payment';
  static const planHint = 'Each payment changes the loan only after you confirm you made it. '
      'Ask your bank about prepayment charges first.';
  static const savesInterest = 'Interest you save', endsWith = 'Loan ends';
  static const extraTotal = 'Extra you pay in total', fillPlan = 'Fill in the amount to see what it saves.';
  static const fillLoan = 'Fill in the loan and the amount to see what it saves.';
  static const onTopOfPlan = 'On top of the extra payments you already plan.';
  static String planFor(String n) => '$n, with your planned extra payments';
  static const ifKeptUp = 'If you keep it up', withExtra = 'With extra payments';
  static const plannerRepeat = 'If you pay this much extra';
  static String repeatLine(String a, int months) => '$a ${every(months).toLowerCase()}';
  static String stepUpLine(String p) => 'Goes up $p a year';
  static String untilLine(String d) => 'Until $d';
  static String paidSoFar(String a, int n) => n == 1 ? '$a paid in 1 payment' : '$a paid in $n payments';
  static const planFinished = 'Finished';
  static String extraFor(String n) => 'Extra payment on $n';
  static const repeatPrepaySaved = 'Repeating prepayment saved';
  static const prepayAdded = 'Prepayment added to the loan';
  static const stopPlan = 'Stop this prepayment?', stopPlanBody = 'Payments you already confirmed stay.';
  static String errStepUp(String m) => 'Enter 0 to $m';
  static const errAfterLoan = 'The loan ends before this date';
  static const errEndsEarly = 'Must be on or after the next payment';

  // Property
  static const unlinkLoan = 'Remove loan link';
  static const loanOnIt = 'Loan on it', noLoan = 'No loan', yourShare = 'Your share';
  static const rentMonth = 'Rent this month', rentYear = 'Rent in the last 12 months';
  static const emiMonth = 'EMI each month', yieldLabel = 'Rent against value';
  static const afterRent = 'EMI left after rent', rentOver = 'Rent left after EMI';
  static const noProperty = 'No property chosen';
  static String unlinkedRent(int n) =>
      n == 1 ? '1 rent entry names no property.' : '$n rent entries name no property.';
  static const linkRent = 'They are for this one', projection = 'What it could be worth';

  // Financial year
  static const yearSummary = 'Financial year summary';
  static String yearName(int y) => 'FY $y-${((y + 1) % 100).toString().padLeft(2, '0')}';
  static String yearSpan(int y) => 'April $y to March ${y + 1}';
  static const interestPaidYear = 'Interest paid', principalPaidYear = 'Principal paid';
  static const loansPaid = 'Loans', rentReceived = 'Rent received', noneInYear = 'None this year';
  static const spentOutside = 'Spent, not counting loans';
  static const yearNote =
      'From EMIs you marked as paid. Check it against your bank certificate before filing tax.';
  static const savePdf = 'Save as PDF', total = 'Total';

  // Categories
  static const categories = 'Categories and budgets';
  static const defaults = 'Built in', yours = 'Yours', addCategory = 'Add category';
  static const editCategory = 'Edit category', categoryName = 'Name', icon = 'Icon';
  static const budget = 'Monthly budget', budgetHint = 'Leave empty for no budget.';
  static const noBudget = 'No budget', noneYet = 'You have not added any yet.';
  static String moveEntriesTo(String n) => 'Move $n entries to';
  static String categoryDeleted(String n) => 'Deleted. Its entries are now in $n.';

  // Assets
  static const noAssets = 'Nothing added yet';
  static const noAssetsBody =
      'Add a property or investment to see what it could be worth in the coming years.';
  static const addAsset = 'Add asset', editAsset = 'Edit asset', assetName = 'Name';
  static const assetNameHint = 'For example, 1 RK home';
  static const assetKind = 'Type', currentValue = 'Value', valuedOn = 'Value as of';
  static const growth = 'Expected growth', note = 'Note', worthNow = 'Total value';
  static const forecast = 'Look ahead';
  static String yearsLabel(int n) => '$n years';
  static String growsBy(String r) => 'Grows $r a year';
  static String gain(String g) => '+$g';
  static String inYears(int n, String v) => '$v in $n years';
  static const deleteAsset = 'Delete this asset?';
  static String deleteAssetBody(String n) => '$n will be removed from your net worth.';

  // Chat
  static const chatIntro = 'Ask about your money';
  static const chatIntroBody =
      'Answers are worked out on this phone, from your own entries. '
      'You can also add things here: "50 train, 20 Swiggy by UPI", '
      '"Add home loan 50 lakh at 8.3% for 20 years", or "Lent 500 to Rahul".';
  static const chatHint = 'Ask, or add anything', send = 'Send';
  static const prompts = [
    'Where did I overspend this month?',
    'I can pay ₹10,000 extra every month. Which loan should get it?',
    'What if my home loan ROI goes to 9%?',
    'What will I still owe in December 2028?',
    askRules,
  ];
  static const askRules = 'Suggest income rules for me';
  static const chatHistory = 'Earlier chats', newChat = 'New chat', noChats = 'No chats yet';
  static const noChatsBody = 'Your questions and answers are kept here, encrypted on this phone.';
  static const deleteChat = 'Delete this chat?';
  static const deleteChatBody = 'Its messages go for good. Entries you added from it stay.';

  // Follow-up questions. Each is answered by one of the lookups.
  static const askNext = 'Ask next';
  static const askOverspent = 'Where did I overspend this month?';
  static const askCompare = 'Compare my last 3 months';
  static const askSafe = 'How much can I safely spend this month?';
  static String askExtra(String a) => 'What if I pay $a extra every month?';
  static String askOnce(String a) => 'What if I prepay $a once?';

  // Drawn below answers
  static const asNow = 'As it is now', withPlan = 'With this change';
  static String firstLoan(String n) => '$n first';
  static const splitEqually = 'Split equally';
  static String afterYear(String a) => 'After 1 year of $a a month';
  static const afterOneYear = 'After 1 year', inTheEnd = 'By the time it is all repaid';
  static const extraPaid = 'Extra you paid', pendingWithout = 'Pending as it is now';
  static const pendingWith = 'Pending with this change', savedByThen = 'Interest saved by then';
  static const extraInterest = 'Extra interest', insteadOf = 'Instead of';
  static const savedEachWay = 'Interest saved in total, each way', inAndOut = 'Money in and out';

  // Forms opened from chat
  static String checkForms(int n) => n == 1
      ? 'I filled in what you told me. Check it, add the rest and save.'
      : 'I filled in what you told me. Open each one, check it and save.';
  static const openForm = 'Open form';
  static String formTitle(FormKind k) => switch (k) {
        FormKind.loan => addLoan,
        FormKind.asset => addAsset,
        FormKind.bill => addBill,
        FormKind.iou => ious,
        FormKind.card => addCard,
        FormKind.entry => 'Add entry',
        FormKind.prepay => prepay,
        FormKind.rate => changeRoi,
        FormKind.rules => 'Suggested rules',
      };
  static const somethingElse = 'Not one of these?';

  // Suggested income rules
  static const askIncome = 'How much do you earn in a month? Type the amount, such as 80,000.';
  static const ruleEmis = 'EMIs', ruleBills = 'Bills and rent', ruleDaily = 'Daily needs';
  static const ruleSavings = 'Savings';
  static String incomeTyped(String a) => 'For an income of $a a month:';
  static String Function(String) incomePast(int n) => (a) => n == 1
      ? 'Last month you received $a. For that income:'
      : 'You received $a a month on average over the last $n months with income. For that:';
  static String incomeRepeating(String a) => 'Your repeating income is $a a month. For that:';
  static String incomeNow(String a) => 'You received $a this month so far. For that:';
  static String incomeExpected(String a) => 'You expect $a this month. For that:';
  static String whyEmis(String a) => 'your EMIs come to $a a month.';
  static String whyEmisExtra(String a, String x) =>
      'your EMIs come to $a a month, plus $x of planned extra payments.';
  static String whyBills(String a) => 'these usually cost you $a a month.';
  static String whyDaily(String a) =>
      'food, groceries, transport, health and education usually cost you $a a month.';
  static const whyDailyGuess = 'a starting share, as there is no spending to go by yet.';
  static const whySavings = 'kept aside before you spend the rest.';
  static const whyTarget = 'enough for your monthly saving target.';
  static const rulesTight = 'Very little is left over. A lower EMI or smaller bills would help most.';
  static String rulesNoRoom(String e, String b, String i) =>
      'EMIs of $e and bills of $b take up all of $i a month, so there is nothing left to split. '
      'If you earn more than this, type your monthly income.';
  static String replacesRules(int n) =>
      n == 1 ? 'Replaces your 1 rule.' : 'Replaces your $n rules.';
  static const useRules = 'Use these rules', changeShares = 'Change the shares';
  static const rulesSaved = 'Saved. You can change them any time in Settings, under Income rules.';
  static const rulesAsked = 'You can change any share before using them.';
  static String errShareOver(String p) => 'The shares are $p over 100%';

  // Entry cards
  static String checkCards(int n) => n == 1
      ? 'Check this one. Tap it to change anything. Nothing is saved until you say it is correct.'
      : 'Check these $n. Tap a card to change anything. Nothing is saved until you say it is correct.';
  static const allCorrect = 'All correct, add them', oneCorrect = 'Correct, add it';
  static const discardCards = 'Discard', correctOne = 'Correct', added = 'Added';
  static const notAdded = 'Not added', editDraft = 'Check the details', cardType = 'Type';
  static const needsChoice = 'Tap to choose what is missing', looksAdded = 'This may already be there';
  static const cardBillEntry = 'Card bill', cardBillFor = 'Card bill payment';
  static const notSpending = 'Lowers what you owe. Not counted as spending.';
  static const whichLoan = 'Which loan?', noOpenEmi = 'This loan has no EMI left to pay';
  static String marksEmi(int n, String d) => 'Marks EMI $n as paid, due $d.';
  static String emiDiffers(String a) => 'The EMI is $a.';
  static String addedCount(int n) => n == 1 ? 'Added.' : 'Added all $n.';
  static String addedSome(int n, int left) => 'Added $n. $left still need something chosen.';
  static const nothingAdded = 'Something is missing on these cards. Tap one to fix it.';

  static const loadingModel = 'Waking up the assistant. The first time can take a minute.';
  static const thinking = 'Looking at your figures';
  static const noAnswer = 'No answer came back. Try asking it another way.';
  static const chatFailed =
      'The assistant stopped. It may be short on memory: close other apps and try again.';
  static const modelMissing = 'Add the AI model';
  static const modelMissingBody =
      'Copy gemma-4-E2B-it.litertlm (2.5 GB) to this phone, then choose it here. '
      'You can delete your copy afterwards.';
  static const chooseFile = 'Choose the model file';
  static const copying = 'Copying the model';
  static const copyingBody = 'Keep the app open until this finishes.';
  static const modelAdded = 'Model added', modelFailed = 'That file could not be used.';
  static const unsupported = 'Chat needs a different phone';
  static const unsupportedBody =
      'The AI model needs a 64-bit ARM phone. The insights below work without it.';
  static const noInsights = 'Nothing needs your attention right now.';
  static const removeModel = 'Remove the AI model?';
  static const removeModelBody = 'This frees 2.5 GB. Chat stops until you add it again.';

  // Settings
  static const appearance = 'Appearance', system = 'Phone', lightMode = 'Light', darkMode = 'Dark';
  static const privacy = 'Privacy', appLock = 'App lock';
  static const appLockHint = 'Fingerprint, face or phone PIN';
  static const hideScreen = 'Block screenshots';
  static const hideScreenHint = 'Also hides the app in recent apps';
  static const reminders = 'Reminders', reminderTime = 'Reminder time';
  static const testReminder = 'Send a test reminder';
  static const batteryHint =
      'If reminders stop on Xiaomi, Oppo, Vivo or Huawei, set FinTrack to no battery restrictions '
      'in phone settings.';
  static const savings = 'Savings', savingTarget = 'Monthly saving target';
  static const notSet = 'Not set', repeating = 'Repeating entries';
  static const widget = 'Home screen widget';
  static const widgetHint = 'Shows what you can spend and what is due next, and lets you add entries, without unlocking the app';
  static const data = 'Your data', backup = 'Back up', restore = 'Restore a backup';
  static const backupHint = 'An encrypted file you keep. Without one, a lost phone means lost data.';
  static const exportCsv = 'Export entries as CSV';
  static const exportCsvHint = 'Not encrypted. Anyone with the file can read it.';
  static const passphrase = 'Passphrase', passphraseAgain = 'Passphrase again';
  static const passphraseHint = 'It cannot be recovered. Write it down somewhere safe.';
  static const showText = 'Show passphrase', hideText = 'Hide passphrase';
  static const createBackup = 'Create backup';
  static const restoreConfirm = 'Replace everything?';
  static const restoreBody = 'All data on this phone will be replaced by the backup.';
  static const replace = 'Replace', restored = 'Backup restored', fileSaved = 'File saved';
  static const fileNotSaved = 'The file was not saved. Try again.';
  static const pickAgain = 'Your phone closed FinTrack while you chose a file. Choose it again.';
  static const backupFailed = 'The backup could not be saved.';
  static const restoreFailed = 'Wrong passphrase, or not a FinTrack backup. Nothing was changed.';
  static const exportFailed = 'The file could not be saved.';
  static const lockUnavailable = 'Set a screen lock on your phone first.';
  static const remindersBlocked = 'Notifications are blocked. Allow them in phone settings.';
  static const aiModel = 'AI model', offline = 'No internet permission. Nothing leaves this phone.';
  static const lockedTitle = 'FinTrack is locked', unlock = 'Unlock';
  static const unlockReason = 'Unlock FinTrack';
  static const startupFailed = 'Your data could not be opened';
  static const startupFailedBody =
      'FinTrack could not start. Your data has not been changed. Restart the phone and try again. '
      'Do not clear the app data unless you have a backup.';
  static const startupNoKey =
      'The key that unlocks it is unavailable. Restart the phone and try again. '
      'Do not clear the app data unless you have a backup.';

  // Errors
  static const errFix = 'Check the marked fields';
  static const errDate = 'Choose a date', errAmount = 'Enter an amount above zero';
  static const errRate = 'Enter a rate from 0 to 60', errTenure = 'Enter 1 to 480 months';
  static const errCategory = 'Choose one', errLender = 'Enter the bank or lender';
  static const errFirstEmi = 'Must be after the loan start date', errName = 'Enter a name';
  static const errEmi = 'Enter the EMI', errEffect = 'Choose what changed';
  static const errPast = 'Choose one', errCategoryExists = 'That name is already used';
  static const errRateSameDay = 'There is already an ROI change on this date';
  static const errMismatch = 'The passphrases do not match';
  static String errPassphrase(int n) => 'Use at least $n characters';
  static String errEmiLow(String i) => 'Must be more than the monthly interest of $i';
  static String errTooMuch(String p) => 'Only $p is pending';

  // Insights
  static String insCardLate(String n) => '$n bill is late';
  static String insCardLateBody(String a, String d) => '$a was due on $d.';
  static String insOverdue(String n) => '$n is overdue';
  static String insOverdueBody(int n) =>
      n == 1 ? 'One EMI is not marked as paid.' : '$n EMIs are not marked as paid.';
  static String insNeverEnds(String n) => '$n is growing';
  static const insNeverEndsBody = 'The EMI is smaller than the monthly interest.';
  static String insOver(String n) => '$n is over budget';
  static String insOverBody(String o, String b) => '$o above your $b limit.';
  static String insNear(String n) => '$n is close to its limit';
  static String insNearBody(String l) => '$l left for this month.';
  static String insSpike(String n) => '$n is higher than usual';
  static String insSpikeBody(String a, String avg, int m) =>
      '$a so far, against $avg on average over ${m == 1 ? 'the last month' : 'the last $m months'}.';
  static String insHeavyEmi(String p) => 'EMIs take $p of your income';
  static const insHeavyEmiBody = 'Prepaying or a longer tenure would ease the monthly load.';
  static const insNegative = 'You spent more than you earned';
  static String insNegativeBody(String a) => '$a more has gone out than came in this month.';
  static const insOnTarget = 'Saving target met';
  static String insOnTargetBody(String s, String t) => '$s left, against a target of $t.';
  static String insShort(String a) => '$a short of your saving target';
  static String insShortBody(String s, String t) => '$s left so far, target $t.';
  static const insNoIncome = 'No income added this month';
  static const insNoIncomeBody = 'Add your salary or rent to see what you can save.';

  // Reminders and widget
  static const reminderChannel = 'EMI reminders';
  static String reminderTitle(String n, int d) => d == 0
      ? '$n EMI is due today'
      : d == 1
          ? '$n EMI is due tomorrow'
          : '$n EMI is due in $d days';
  static String reminderBody(String a, String d) => 'Keep $a ready in your account for $d.';
  static const billChannel = 'Bills and cards';
  static String _when(int d) => d == 0
      ? 'today'
      : d == 1
          ? 'tomorrow'
          : 'in $d days';
  static String billReminder(String n, int d) => '$n is due ${_when(d)}';
  static String billReminderBody(String a) => '$a. Open FinTrack to confirm it once it is paid.';
  static String cardReminder(String n, int d) => '$n bill is due ${_when(d)}';
  static String cardReminderBody(String a) => '$a to pay.';
  static const cardReminderLater = 'Check your statement for the amount.';
  static String lentReminder(String n, int d) => '$n should pay you back ${_when(d)}';
  static String prepayReminder(String n, int d) => 'Extra payment on $n is due ${_when(d)}';
  static String prepayReminderBody(String a) => '$a. Open FinTrack to confirm it once you have paid.';
  static String incomeReminder(String n, int d) => d == 0 ? 'Did $n come in?' : '$n is expected ${_when(d)}';
  static String incomeReminderBody(String a) => '$a. Open FinTrack to mark it as received or move the date.';
  static String borrowedReminder(String n, int d) => 'Repay $n ${_when(d)}';
  static const actionFailed = 'EMI not marked as paid';
  static const actionFailedBody = 'Open FinTrack and mark it there.';
  static const reminderTestTitle = 'Reminders are working';
  static const reminderTestBody = 'You will hear from FinTrack before each EMI.';
  static String widgetDue(String n, String d) => '$n, due $d';
  static String widgetLate(String n, String d) => '$n, was due $d';

  // Files
  static const csvHeader = 'Date,Type,Category,Description,Amount';
  static const scheduleHeader = [
    'No.', 'Due', 'ROI', 'Paid', 'Interest', 'Principal', 'Pending', 'Status'
  ];

  // Enum labels
  static String loanCategory(LoanCategory c) => switch (c) {
        LoanCategory.home => 'Home loan',
        LoanCategory.topUp => 'Top-up loan',
        LoanCategory.car => 'Car loan',
        LoanCategory.education => 'Education loan',
        LoanCategory.personal => 'Personal loan',
        LoanCategory.creditCard => 'Credit card EMI',
        LoanCategory.gold => 'Gold loan',
        LoanCategory.other => 'Other loan',
      };
  static String method(InterestMethod m) => m == InterestMethod.reducing ? reducing : flat;
  static String rest(InterestRest r) => r == InterestRest.monthly ? restMonthly : restDaily;
  static String kind(EntryKind k) => k == EntryKind.expense ? expense : income;
  static String status(EmiStatus s) => switch (s) {
        EmiStatus.paid => 'Paid',
        EmiStatus.paidLate => 'Paid late',
        EmiStatus.overdue => 'Overdue',
        EmiStatus.pending => 'Pending',
        EmiStatus.upcoming => 'Upcoming',
      };
  static String mode(PaymentMode m) => switch (m) {
        PaymentMode.upi => 'UPI',
        PaymentMode.cash => 'Cash',
        PaymentMode.debitCard => 'Debit card',
        PaymentMode.creditCard => 'Credit card',
        PaymentMode.netBanking => 'Net banking',
        PaymentMode.other => 'Other',
      };
  static String assetType(AssetType t) => switch (t) {
        AssetType.property => 'Property',
        AssetType.gold => 'Gold',
        AssetType.fixedDeposit => 'Fixed deposit',
        AssetType.mutualFund => 'Mutual fund',
        AssetType.stocks => 'Stocks',
        AssetType.vehicle => 'Vehicle',
        AssetType.other => 'Other',
      };
}
