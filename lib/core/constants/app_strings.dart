import '../../domain/milestones.dart';
import '../../domain/form_draft.dart';
import '../../domain/enums.dart';
import '../../domain/loan_switch.dart';
import '../../domain/pro_feature.dart';
import '../lang.dart';
import '../utils/format.dart';
import 'app_constants.dart';

/// Every word shown in the app.
abstract final class AppStrings {
  static String _t(String s, [List<Object?> args = const []]) => Lang.tr(s, args);

  static const app = 'FinTrack';

  // Common
  static String get cancel => _t('Cancel');
  static String get close => _t('Close');
  static String get back => _t('Back');
  static String get save => _t('Save');
  static String get delete => _t('Delete');
  static String get remove => _t('Remove');
  static String get edit => _t('Edit');
  static String get add => _t('Add');
  static String get stop => _t('Stop');
  static String get choose => _t('Choose');
  static String get chooseDate => _t('Choose a date');
  static String get useDate => _t('Use this date');
  static String get saved => _t('Saved');
  static String get seeAll => _t('See all');
  static String get settings => _t('Settings');
  static String get set => _t('Set');
  static String get optional => _t('Optional');

  // Tabs
  static String get home => _t('Home');
  static String get loans => _t('Loans');
  static String get money => _t('Money');
  static String get assets => _t('Assets');
  static String get chat => _t('Chat');

  // Home
  static String get left => _t('Left this month');
  static String get short => _t('Short this month');
  static String get goneOut => _t('Gone out this month');
  static String get emi => _t('EMI');
  static String get spent => _t('Spent');
  static String get income => _t('Income');
  static String get savedLabel => _t('Left');
  static String get nextDue => _t('Next EMI');
  static String get confirmTitle => _t('Did these happen?');
  static String get confirmYes => _t('Yes, add it');
  static String get confirmSkip => _t('Skip');
  static String get insights => _t('Worth knowing');
  static String get netWorth => _t('Net worth');
  static String get owned => _t('You own');
  static String get owed => _t('You owe');
  static String get repaidLabel => _t('repaid');
  static String get welcome => _t('Start with your numbers');
  static String get welcomeBody => _t('Add a loan, your income or an expense. Everything here comes from what you enter.');
  static String get addLoan => _t('Add loan');
  static String get addIncome => _t('Add income');
  static String get addExpense => _t('Add expense');
  static String get remindersOff => _t('Reminders are off');
  static String get remindersOffBody => _t('Allow notifications to hear about an EMI before it is due.');
  static String get allow => _t('Allow');
  static String incomeOf(String a) => _t('of {0} income', [a]);
  static String dueOn(String d) => _t('Due {0}', [d]);
  static String inDays(int n) => n == 0
      ? _t('Today')
      : n == 1
          ? _t('Tomorrow')
          : n < 0
              ? _t('{0} days late', [-n])
              : _t('In {0} days', [n]);

  static String get guiltFree => _t('Guilt-free to spend');
  static String get overBy => _t('Over for this month by');
  static String get comingUp => _t('Coming up');
  static String get paidAlready => _t('Already paid');
  static String get recordOther => _t('Different amount or date');
  static String perDay(String a, int days) => days == 1 ? _t('Today is the last day') : _t('{0} a day for {1} days', [a, days]);

  // Income split
  static String get splitTitle => _t('Income rules');
  static String get splitSettingsHint => _t('Decide where your income goes each month');
  static String get noRules => _t('Decide where your income goes');
  static String get noRulesBody => _t('Give each part a share, such as 40% for EMIs and 20% for savings. What is left is yours to spend without worry.');
  static String get setRules => _t('Set your rules');
  static String get addRule => _t('Add rule');
  static String get editRule => _t('Edit rule');
  static String get yourRules => _t('Your rules');
  static String get ruleName => _t('Name');
  static String get ruleNameHint => _t('For example, EMIs, Savings or Stocks');
  static String get ruleShare => _t('Share');
  static String get percentOfIncome => _t('% of income');
  static String shareLeft(String p) => _t('{0} is free to give out.', [p]);
  static String get ruleCovers => _t('What counts under this rule');
  static String get ruleCoversHint => _t('Optional. With nothing chosen, the money is kept aside.');
  static String get ruleCoversTaken => _t('Optional. With nothing chosen, the money is kept aside. Anything already in another rule is not shown.');
  static String get keptAside => _t('Kept aside');
  static String get splitNoIncome => _t('Add this month\'s income to see amounts.');
  static String get splitBase => _t('Shares are of all income added this month.');
  static String get monthIncome => _t('Income this month');
  static String ofIncome(String p) => _t('{0} of income', [p]);
  static String guiltFreeShare(String p) => _t('Guilt-free share, {0}', [p]);
  static String get outsideSpent => _t('Spent outside your rules');
  static String get outsideDue => _t('Bills and EMIs due outside your rules');
  static String get rulesOver => _t('Rules gone over');
  static String get stillDue => _t('Still due this month');
  static String get leftInRule => _t('Left in this rule');
  static String get overRule => _t('Over by');
  static String get coverFrom => _t('If it goes over, take from');
  static String get coverHint => _t('If that has nothing left, guilt-free money pays the rest.');
  static String get guiltFreeMoney => _t('Guilt-free money');
  static String get givenAway => _t('Used by other rules');
  static String coveredBy(String n) => _t('Paid by {0}', [n]);
  static String get fromGuiltFree => _t('Paid by guilt-free money');
  static String needsShare(String p) => _t('Usually needs about {0} of income.', [p]);
  static String changeShare(String p) => _t('Change to {0}', [p]);
  static String get deleteRule => _t('Delete this rule?');
  static String get deleteRuleBody => _t('Its share goes back to guilt-free money. No entries are deleted.');
  static String get errShare => _t('Enter a share above zero');
  static String errShareLeft(String p) => _t('Only {0} is free', [p]);
  static String insRuleOver(String n) => _t('{0} is over your rule', [n]);
  static String insRuleOverBody(String o, String p, String? by, bool short) =>
      _t('{0} above your {1} share. {2}', [o, p, by == null ? _t('It comes out of guilt-free money.') : short ? _t('{0} pays part, guilt-free money the rest.', [by]) : _t('{0} pays for it.', [by])]);

  static String get cardBillDue => _t('Card bill');

  // Loans
  static String get totalPending => _t('Total pending');
  static String get noLoans => _t('No loans yet');
  static String get noLoansBody => _t('Add a home, car, education, top-up or credit card EMI loan.');
  static String get closedLoans => _t('Fully repaid');
  static String get pendingToday => _t('Pending today');
  static String pendingAsOf(String d) => _t('Pending as of {0}', [d]);
  static String afterEmi(String d) => _t('After {0} EMI', [d]);
  static String get roi => _t('ROI');
  static String get payoff => _t('Ends');
  static String get emisLeft => _t('EMIs left');
  static String get lender => _t('Bank or lender');
  static String get borrowed => _t('Borrowed');
  static String get interestPaid => _t('Interest paid so far');
  static String get interestAhead => _t('Interest still to pay');
  static String get started => _t('Started');
  static String get preEmi => _t('Interest before EMIs began');
  static String get topUpOn => _t('Top-up on');
  static String get changeRoi => _t('Change ROI');
  static String get prepay => _t('Prepay');
  static String get correct => _t('Match bank balance');
  static String get exportPdf => _t('Save schedule as PDF');
  static String get editLoan => _t('Edit loan');
  static String get more => _t('More');
  static String get history => _t('Changes to this loan');
  static String get schedule => _t('Year by year');
  static String get balanceCurve => _t('Pending balance');
  static String get roiMark => _t('ROI change');
  static String get year => _t('Year');
  static String get paidInYear => _t('Total paid');
  static String get interestInYear => _t('Interest');
  static String get principalInYear => _t('Principal');
  static String get closingYear => _t('Pending at year end');
  static String get interestShort => _t('Interest');
  static String get principalShort => _t('Principal');
  static String get remaining => _t('Pending');
  static String get never => _t('Never at this EMI');
  static String get neverBody => _t('This EMI does not cover the interest, so the loan keeps growing. Raise the EMI or prepay.');
  static String get newEmi => _t('New EMI');
  static String get oldEmi => _t('Old EMI');
  static String get markPaid => _t('Mark as paid');
  static String get undoPaid => _t('Undo payment');
  static String get amountPaid => _t('Amount paid');
  static String get paidOn => _t('Paid on');
  static String get markedPaid => _t('EMI marked as paid');
  static String get dueLabel => _t('Due');
  static String get opening => _t('Pending before');
  static String get closing => _t('Pending after');
  static String get credits => _t('Prepaid or paid late before this EMI');
  static String get deleteLoan => _t('Delete this loan?');
  static String deleteLoanBody(String n) =>
      _t('{0}, its payments and its ROI history will be removed for good.', [n]);
  static String get deleteEvent => _t('Delete this change?');
  static String get deleteEventBody => _t('The loan will be recalculated as if it never happened.');
  static String get loanAdded => _t('Loan added');
  static String get loanUpdated => _t('Loan updated');
  static String get originalRate => _t('At the start');
  static String fromDate(String d) => _t('From {0}', [d]);
  static String emiMoved(String a, String b) => _t('EMI {0} to {1}', [a, b]);
  static String get emiSame => _t('EMI stayed the same');
  static String emiNumber(int n) => _t('EMI {0}', [n]);
  static String prepaidLine(String a) => _t('Prepaid {0}', [a]);
  static String correctedLine(String a) => _t('Balance set to {0}', [a]);
  static String get emiBucket => _t('Loan EMI');
  static String emiOf(String n, int i) => _t('{0}, EMI {1}', [n, i]);
  static String prepaymentOf(String n) => _t('{0}, prepayment', [n]);

  // Loan form
  static String get loanType => _t('Type of loan');
  static String get loanName => _t('Name for this loan');
  static String get loanNameHint => _t('Optional. Handy if you have two of the same type.');
  static String get loanAmount => _t('Loan amount');
  static String get roiYearly => _t('ROI when the loan started');
  static String get perYear => _t('% a year');
  static String get startedOn => _t('Loan start date');
  static String get firstEmiOn => _t('First EMI date');
  static String get firstEmiHint => _t('Later EMIs fall on the same day each month.');
  static String get tenure => _t('Tenure');
  static String get monthsUnit => _t('months');
  static String get endsOn => _t('Last EMI date');
  static String get endsHint => _t('Set the tenure or this date. Each fills the other.');
  static String get endsNeedsFirst => _t('Choose the first EMI date first.');
  static String get interestType => _t('How interest is charged');
  static String get reducing => _t('Reducing (compound)');
  static String get flat => _t('Simple (flat)');
  static String get reducingHint => _t('Interest on what is still pending. Most bank loans.');
  static String get flatHint => _t('Interest on the original amount for the whole tenure.');
  static String get restType => _t('Interest worked out');
  static String get restMonthly => _t('Monthly');
  static String get restDaily => _t('Daily');
  static String get restHint => _t('Your loan agreement says which. Monthly if it does not.');
  static String get yourEmi => _t('Monthly EMI');
  static String get emiPlaceholder => _t('Fill in amount, ROI and tenure');
  static String get emiDifferent => _t('My bank charges a different EMI');
  static String get bankEmi => _t('EMI your bank charges');
  static String get parentLoan => _t('Home loan it is on');
  static String pastTitle(int n) => n == 1 ? _t('1 EMI date has passed') : _t('{0} EMI dates have passed', [n]);
  static String get pastHint => _t('Were they all paid on time?');
  static String get pastAll => _t('All paid on time');
  static String get pastMe => _t('I will mark them');
  static String get remindMe => _t('Remind me');
  static String remindDay(int d) => d == 0
      ? _t('On the day')
      : d == 1
          ? _t('1 day before')
          : _t('{0} days before', [d]);

  // Loan events
  static String get newRoi => _t('New ROI');
  static String get effectiveFrom => _t('When did it change?');
  static String get effectiveHint => _t('The old ROI is used up to this date and the new one after it, even if it was months ago.');
  static String get whatChanged => _t('What did the bank change?');
  static String get prepayAmount => _t('Amount prepaid');
  static String get prepaidOn => _t('Date of prepayment');
  static String get whatDropped => _t('What should come down?');
  static String get bankBalance => _t('Principal pending as per bank');
  static String get balanceOn => _t('Balance as of');
  static String get balanceHint => _t('Copy it from your loan statement. The schedule continues from here.');
  static String effect(EmiEffect e) => switch (e) {
        EmiEffect.changeTenure => _t('Tenure'),
        EmiEffect.changeEmi => _t('EMI'),
        EmiEffect.customEmi => _t('Both, or a set EMI'),
      };
  static String effectBody(EmiEffect e) => switch (e) {
        EmiEffect.changeTenure => _t('EMI stays the same'),
        EmiEffect.changeEmi => _t('Tenure stays the same'),
        EmiEffect.customEmi => _t('Enter the EMI your bank gave you'),
      };
  static String preview(String emi, String end) => _t('EMI {0}, ends {1}', [emi, end]);
  static String previewInterest(String i) => _t('{0} interest still to pay', [i]);

  // Money
  static String get expense => _t('Expense');
  static String get all => _t('All');
  static String get received => _t('Received');
  static String get spentFilter => _t('Spent');
  static String get byCategory => _t('Where it went');
  static String get entries => _t('Entries');
  static String get search => _t('Search');
  static String get amount => _t('Amount');
  static String get description => _t('Description');
  static String get category => _t('Category');
  static String get date => _t('Date');
  static String get paidBy => _t('Paid by');
  static String get incomeType => _t('Type of income');
  static String get repeats => _t('Repeat');
  static String get repeatsHint => _t('You will be asked to confirm it each time.');
  static String get howOften => _t('How often');
  static String every(int months) => switch (months) {
        1 => _t('Every month'),
        12 => _t('Every year'),
        _ => _t('Every {0} months', [months]),
      };
  static String get varies => _t('Amount changes each time');
  static String get variesHint => _t('Uses the average of the last 3 until the real amount is in.');
  static String about(String a) => _t('About {0}', [a]);
  static String usually(String a) => _t('Usually about {0}.', [a]);
  static String get enterBill => _t('Enter amount');

  // Expected income
  static String get expectedIncome => _t('Expected income');
  static String get addExpected => _t('Add expected income');
  static String get notYet => _t('Not received yet');
  static String get notYetHint => _t('Saved as expected. It counts in your month only once you mark it as received.');
  static String get expectedOn => _t('Expected on');
  static String get newExpectedDate => _t('When do you expect it now?');
  static String get gotIt => _t('Received');
  static String get changeDate => _t('Change date');
  static String get incomeAdded => _t('Income added');
  static String get receivedTitle => _t('How much came in?');
  static String get receivedOn => _t('Received on');
  static String get noExpected => _t('Nothing expected');
  static String get noExpectedBody => _t('Add money you are waiting for, such as a reimbursement from your company.');
  static String get expectedNote => _t('Not counted in your income or budgets until it is received.');
  static String get totalExpected => _t('Total expected');
  static String movedTo(String d) => _t('Moved to {0}', [d]);
  static String ifReceived(String a) => _t('If it all comes, guilt-free becomes {0}.', [a]);

  // Bills
  static String get bills => _t('Bills');
  static String get addBill => _t('Add bill');
  static String get noBills => _t('No bills yet');
  static String get noBillsBody => _t('Add electricity, gas, water, WiFi or house tax with how often each one comes.');
  static String get billName => _t('Name');
  static String get billNameHint => _t('For example, Electricity or House tax');
  static String get usualAmount => _t('Usual amount');
  static String get usualAmountHint => _t('A rough figure is fine to start.');
  static String get billsMonthly => _t('Works out to, a month');
  static String get billsMonthlyHint => _t('Yearly and quarterly bills are spread evenly here.');
  static String get lastPaidOn => _t('Last paid on');
  static String get billDate => _t('Last bill date');
  static String get lastPaidHint => _t('Optional. The next date is counted from this.');
  static String get billDateHint => _t('Optional. When the bill was made. Used if there is no payment yet.');
  static String get billDateOnly => _t('Optional. When this bill was made.');
  static String get nextOnHint => _t('Worked out for you. Change it if the bill comes on another date.');
  static String nextIs(String d) => _t('next {0}', [d]);
  static String lastPaidLine(String d) => _t('Last paid {0}', [d]);
  static String billedLine(String d) => _t('Bill of {0}', [d]);
  static String get regular => _t('Other repeating entries');
  static String get nothingHere => _t('Nothing in this month');
  static String get nothingHereBody => _t('Add an expense or income to see where your money goes.');
  static String get noMatch => _t('No matching entries');
  static String get trend => _t('Last six months');
  static String get totalOut => _t('Total out');
  static String get inLabel => _t('In');
  static String get outLabel => _t('Out');
  static String get editEntry => _t('Edit entry');
  static String get previousMonth => _t('Previous month');
  static String get nextMonth => _t('Next month');
  static String get deleteEntry => _t('Delete this entry?');
  static String get deleteEntryBody => _t('It will be removed from every total.');
  static String get stopRepeat => _t('Stop repeating?');
  static String get stopRepeatBody => _t('Entries you already confirmed stay.');
  static String get others => _t('Other categories');
  static String ofBudget(String b) => _t('of {0} budget', [b]);

  static String get editRepeat => _t('Edit repeating entry');
  static String get nextOn => _t('Next date');
  static String get keepAmount => _t('Use this amount from now on');
  static String get duplicateTitle => _t('Already added?');
  static String get addAnyway => _t('Add anyway');
  static String duplicateBody(String what, String a, String d) =>
      _t('{0}, {1} on {2} is already there.', [what, a, d]);
  static String duplicateBill(String a, String d) => _t('A payment of {0} on {1} is already there.', [a, d]);
  static String duplicateEmi(String what) =>
      _t('This matches {0}. EMIs are counted from the loan, so this would count it twice.', [what]);
  static String get duplicatePrivate => _t('An entry like this one is already there.');
  static String get quickAdd => _t('Quick add');
  static String get bill => _t('Bill');
  static String get moreOptions => _t('Date and more options');
  static String get noneDue => _t('No bills due');
  static String get noneDueBody => _t('Bills show here from a week before they are due.');
  static String get property => _t('Which property?');

  // Cards
  static String get cards => _t('Credit cards');
  static String get addCard => _t('Add card');
  static String get editCard => _t('Edit card');
  static String get card => _t('Which card?');
  static String get whichCard => _t('Which card did you pay?');
  static String get noCards => _t('No cards yet');
  static String get noCardsBody => _t('Add a card to see what you owe. Purchases paid with it count as spending. Paying its bill does not, so nothing is counted twice.');
  static String get cardName => _t('Card name');
  static String get cardNameHint => _t('For example, HDFC Regalia');
  static String owedOn(String d) => _t('Owed on {0}', [d]);
  static String get owedHint => _t('Copy it from your bank app. Purchases dated before this day are taken as included.');
  static String get statementDay => _t('Statement day');
  static String get dueDay => _t('Payment due day');
  static String get statementHint => _t('The day of the month your bill is made.');
  static String dayOfMonth(int d) => _t('Day {0}', [d]);
  static String get owedNow => _t('Owed now');
  static String get billToPay => _t('Bill to pay');
  static String get sinceBill => _t('Since the last bill');
  static String get inCredit => _t('Paid extra');
  static String get payBill => _t('Record bill payment');
  static String get billPaid => _t('Bill payment recorded');
  static String get payBillHint => _t('This lowers what you owe. It is not counted as spending.');
  static String get purchases => _t('Purchases');
  static String get payments => _t('Payments');
  static String get nothingYet => _t('Nothing yet');
  static String get isCardBill => _t('Is this a card bill payment?');
  static String get yesCardBill => _t('Yes. Clear what I owe, not spending');
  static String get noCardBill => _t('No. Count it as spending');
  static String get deletePayment => _t('Delete this payment?');
  static String get deletePaymentBody => _t('The amount will be pending again.');
  static String get deleteCard => _t('Delete this card?');
  static String deleteCardBody(String n) =>
      _t('{0} and its bill payments will be removed. Purchases stay in your spending.', [n]);
  static String get errOpening => _t('Enter the amount, or 0');
  static String get errDay => _t('Choose a day');
  static String get errSameDay => _t('Must differ from the statement day');

  // Lent and borrowed
  static String get ious => _t('Lent and borrowed');
  static String get addIou => _t('Add');
  static String get editIou => _t('Edit');
  static String get lent => _t('I lent');
  static String get iBorrowed => _t('I borrowed');
  static String get person => _t('Person');
  static String get owedToYou => _t('Owed to you');
  static String get youOwe => _t('You owe');
  static String get noIous => _t('Nothing lent or borrowed');
  static String get noIousBody => _t('Keep track of money between you and other people. It is not counted as income or spending.');
  static String get expectedBy => _t('Expected back by');
  static String get repayBy => _t('Repay by');
  static String get noDate => _t('No date');
  static String get removeDate => _t('Remove date');
  static String get gotBack => _t('Record money received');
  static String get paidBack => _t('Record money repaid');
  static String get settled => _t('Settled');
  static String get fullAmount => _t('Full amount');
  static String get leftToSettle => _t('Still pending');
  static String get deleteIou => _t('Delete this record?');
  static String deleteIouBody(String n) => _t('The record for {0} and its payments will be removed.', [n]);
  static String errPaidMore(String a) => _t('{0} is already paid back', [a]);
  static String get errDueEarly => _t('Must be on or after the date');
  static String iouKind(IouKind k) => k == IouKind.lent ? lent : iBorrowed;

  // Planner
  static String get planner => _t('Prepayment planner');
  static String get plannerIntro => _t('If you prepay today');
  static String get plannerHint => _t('Nothing is saved until you record it. Ask your bank about prepayment charges first.');
  static String get bestChoice => _t('Saves the most');
  static String get interestSaved => _t('Interest saved');
  static String get endsEarlier => _t('Ends earlier by');
  static String get recordPrepay => _t('Record this prepayment');
  static String get closesLoan => _t('Closes the loan');
  static String get onlyNeeds => _t('Only needs');
  static String get loanFree => _t('No active loans to prepay');

  // Repeating prepayment
  static String get oneTime => _t('One time');
  static String get repeatingKind => _t('Repeating');
  static String get repeatPrepay => _t('Repeating prepayment');
  static String get editRepeatPrepay => _t('Edit repeating prepayment');
  static String get repeatPrepayBody => _t('Pay a fixed extra amount regularly and see how much interest it saves.');
  static String get alsoExtra => _t('I will also pay extra regularly');
  static String get alsoExtraHint => _t('See the interest it saves and when the loan would end.');
  static String get setUpPlan => _t('Set it up');
  static String get startPlan => _t('Start this plan');
  static String get extraEachTime => _t('Extra amount each time');
  static String get nextPayment => _t('Next extra payment on');
  static String get untilEnds => _t('Until the loan ends');
  static String get lastPayment => _t('Last extra payment on');
  static String get stepUp => _t('Raise it every year by');
  static String get stepUpHint => _t('Optional. Handy if your salary grows each year.');
  static String get remindExtra => _t('Remind me about the extra payment');
  static String get planHint => _t('Each payment changes the loan only after you confirm you made it. Ask your bank about prepayment charges first.');
  static String get savesInterest => _t('Interest you save');
  static String get endsWith => _t('Loan ends');
  static String get extraTotal => _t('Extra you pay in total');
  static String get fillPlan => _t('Fill in the amount to see what it saves.');
  static String get fillLoan => _t('Fill in the loan and the amount to see what it saves.');
  static String get onTopOfPlan => _t('On top of the extra payments you already plan.');
  static String planFor(String n) => _t('{0}, with your planned extra payments', [n]);
  static String get ifKeptUp => _t('If you keep it up');
  static String get withExtra => _t('With extra payments');
  static String get plannerRepeat => _t('If you pay this much extra');
  static String repeatLine(String a, int months) => '$a ${every(months).toLowerCase()}';
  static String stepUpLine(String p) => _t('Goes up {0} a year', [p]);
  static String untilLine(String d) => _t('Until {0}', [d]);
  static String paidSoFar(String a, int n) => n == 1 ? _t('{0} paid in 1 payment', [a]) : _t('{0} paid in {1} payments', [a, n]);
  static String get planFinished => _t('Finished');
  static String extraFor(String n) => _t('Extra payment on {0}', [n]);
  static String get repeatPrepaySaved => _t('Repeating prepayment saved');
  static String get prepayAdded => _t('Prepayment added to the loan');
  static String get stopPlan => _t('Stop this prepayment?');
  static String get stopPlanBody => _t('Payments you already confirmed stay.');
  static String errStepUp(String m) => _t('Enter 0 to {0}', [m]);
  static String get errAfterLoan => _t('The loan ends before this date');
  static String get errEndsEarly => _t('Must be on or after the next payment');

  // Property
  static String get unlinkLoan => _t('Remove loan link');
  static String get loanOnIt => _t('Loan on it');
  static String get noLoan => _t('No loan');
  static String get yourShare => _t('Your share');
  static String get rentMonth => _t('Rent this month');
  static String get rentYear => _t('Rent in the last 12 months');
  static String get emiMonth => _t('EMI each month');
  static String get yieldLabel => _t('Rent against value');
  static String get afterRent => _t('EMI left after rent');
  static String get rentOver => _t('Rent left after EMI');
  static String get noProperty => _t('No property chosen');
  static String unlinkedRent(int n) =>
      n == 1 ? _t('1 rent entry names no property.') : _t('{0} rent entries name no property.', [n]);
  static String get linkRent => _t('They are for this one');
  static String get projection => _t('What it could be worth');

  // Financial year
  static String get yearSummary => _t('Financial year summary');
  static String yearName(int y) => _t('FY {0}-{1}', [y, ((y + 1) % 100).toString().padLeft(2, '0')]);
  static String yearSpan(int y) => _t('April {0} to March {1}', [y, y + 1]);
  static String get interestPaidYear => _t('Interest paid');
  static String get principalPaidYear => _t('Principal paid');
  static String get loansPaid => _t('Loans');
  static String get rentReceived => _t('Rent received');
  static String get noneInYear => _t('None this year');
  static String get spentOutside => _t('Spent, not counting loans');
  static String get yearNote => _t('From EMIs you marked as paid. Check it against your bank certificate before filing tax.');
  static String get savePdf => _t('Save as PDF');
  static String get total => _t('Total');

  // Categories
  static String get categories => _t('Categories and budgets');
  static String get defaults => _t('Built in');
  static String get yours => _t('Yours');
  static String get addCategory => _t('Add category');
  static String get editCategory => _t('Edit category');
  static String get categoryName => _t('Name');
  static String get icon => _t('Icon');
  static String get budget => _t('Monthly budget');
  static String get budgetHint => _t('Leave empty for no budget.');
  static String get noBudget => _t('No budget');
  static String get noneYet => _t('You have not added any yet.');
  static String moveEntriesTo(String n) => _t('Move {0} entries to', [n]);
  static String categoryDeleted(String n) => _t('Deleted. Its entries are now in {0}.', [n]);

  // Assets
  static String get noAssets => _t('Nothing added yet');
  static String get noAssetsBody => _t('Add a property or investment to see what it could be worth in the coming years.');
  static String get addAsset => _t('Add asset');
  static String get editAsset => _t('Edit asset');
  static String get assetName => _t('Name');
  static String get assetNameHint => _t('For example, 1 RK home');
  static String get assetKind => _t('Type');
  static String get currentValue => _t('Value');
  static String get valuedOn => _t('Value as of');
  static String get growth => _t('Expected growth');
  static String get note => _t('Note');
  static String get worthNow => _t('Total value');
  static String get forecast => _t('Look ahead');
  static String yearsLabel(int n) => _t('{0} years', [n]);
  static String changesBy(double r) => r < 0
      ? _t('Falls {0} a year', [Fmt.rate(-r)])
      : _t('Grows {0} a year', [Fmt.rate(r)]);
  static String gain(int g) => '${g < 0 ? '−' : '+'}${Fmt.money(g.abs())}';
  static String inYears(int n, String v) => _t('{0} in {1} years', [v, n]);
  static String get deleteAsset => _t('Delete this asset?');
  static String deleteAssetBody(String n) => _t('{0} will be removed from your net worth.', [n]);

  // Chat
  static String get chatIntro => _t('Ask about your money');
  static String get chatIntroBody => _t('Answers are worked out on this phone, from your own entries. You can also add things here: "50 train, 20 Swiggy by UPI", "Add home loan 50 lakh at 8.3% for 20 years", or "Lent 500 to Rahul".');
  static String get chatHint => _t('Ask, or add anything');
  static String get send => _t('Send');
  static List<String> get prompts => [
    _t('Where did I overspend this month?'),
    _t('I can pay {0} extra every month. Which loan should get it?', [Fmt.money(1000000)]),
    _t('What if my home loan ROI goes to 9%?'),
    _t('What will I still owe in December 2028?'),
    _t('How much can I safely spend this month?'),
    askRules,
  ];
  static String get askRules => _t('Suggest income rules for me');
  static String get chatHistory => _t('Earlier chats');
  static String get newChat => _t('New chat');
  static String get noChats => _t('No chats yet');
  static String get noChatsBody => _t('Your questions and answers are kept here, encrypted on this phone.');
  static String deleteChats(int n) => n == 1 ? _t('Delete this chat?') : _t('Delete {0} chats?', [n]);
  static String deleteChatsBody(int n) => n == 1
      ? _t('Its messages go for good. Entries you added from it stay.')
      : _t('Their messages go for good. Entries you added from them stay.');
  static String get selectChats => _t('Select chats');
  static String get selectAll => _t('Select all');
  static String get selectNone => _t('Select none');
  static String selectedCount(int n) => n == 0 ? _t('Select chats') : _t('{0} selected', [n]);
  static String deleteCount(int n) => n == 0 ? _t('Delete') : _t('Delete {0}', [n]);

  // Follow-up questions. Each is answered by one of the lookups.
  static String get askNext => _t('Ask next');
  static String get tip => _t('Tip');
  static String get askOverspent => _t('Where did I overspend this month?');
  static String get askCompare => _t('Compare my last 3 months');
  static String get askSafe => _t('How much can I safely spend this month?');
  static String askExtra(String a) => _t('What if I pay {0} extra every month?', [a]);
  static String askOnce(String a) => _t('What if I prepay {0} once?', [a]);

  // Drawn below answers
  static String get asNow => _t('As it is now');
  static String get withPlan => _t('With this change');
  static String firstLoan(String n) => _t('{0} first', [n]);
  static String get splitEqually => _t('Split equally');
  static String afterYear(String a) => _t('After 1 year of {0} a month', [a]);
  static String get afterOneYear => _t('After 1 year');
  static String get inTheEnd => _t('By the time it is all repaid');
  static String get extraPaid => _t('Extra you paid');
  static String get pendingWithout => _t('Pending as it is now');
  static String get pendingWith => _t('Pending with this change');
  static String get savedByThen => _t('Interest saved by then');
  static String get extraInterest => _t('Extra interest');
  static String get insteadOf => _t('Instead of');
  static String get savedEachWay => _t('Interest saved in total, each way');
  static String get inAndOut => _t('Money in and out');

  // Forms opened from chat
  static String checkForms(int n) => n == 1
      ? _t('I filled in what you told me. Check it, add the rest and save.')
      : _t('I filled in what you told me. Open each one, check it and save.');
  static String get openForm => _t('Open form');
  static String formTitle(FormKind k) => switch (k) {
        FormKind.loan => addLoan,
        FormKind.asset => addAsset,
        FormKind.bill => addBill,
        FormKind.iou => ious,
        FormKind.card => addCard,
        FormKind.entry => _t('Add entry'),
        FormKind.prepay => prepay,
        FormKind.rate => changeRoi,
        FormKind.rules => _t('Suggested rules'),
      };
  static String get somethingElse => _t('Not one of these?');

  // Suggested income rules
  static String get askIncome => _t('How much do you earn in a month? Type the amount, such as 80,000.');
  static String get ruleEmis => _t('EMIs');
  static String get ruleBills => _t('Bills and rent');
  static String get ruleDaily => _t('Daily needs');
  static String get ruleSavings => _t('Savings');
  static String incomeTyped(String a) => _t('For an income of {0} a month:', [a]);
  static String Function(String) incomePast(int n) => (a) => n == 1
      ? _t('Last month you received {0}. For that income:', [a])
      : _t('You received {0} a month on average over the last {1} months with income. For that:', [a, n]);
  static String incomeRepeating(String a) => _t('Your repeating income is {0} a month. For that:', [a]);
  static String incomeNow(String a) => _t('You received {0} this month so far. For that:', [a]);
  static String incomeExpected(String a) => _t('You expect {0} this month. For that:', [a]);
  static String whyEmis(String a) => _t('your EMIs come to {0} a month.', [a]);
  static String whyEmisExtra(String a, String x) =>
      _t('your EMIs come to {0} a month, plus {1} of planned extra payments.', [a, x]);
  static String whyBills(String a) => _t('these usually cost you {0} a month.', [a]);
  static String whyDaily(String a) =>
      _t('food, groceries, transport, health and education usually cost you {0} a month.', [a]);
  static String get whyDailyGuess => _t('a starting share, as there is no spending to go by yet.');
  static String get whySavings => _t('kept aside before you spend the rest.');
  static String get whyTarget => _t('enough for your monthly saving target.');
  static String get rulesTight => _t('Very little is left over. A lower EMI or smaller bills would help most.');
  static String rulesNoRoom(String e, String b, String i) =>
      _t('EMIs of {0} and bills of {1} take up all of {2} a month, so there is nothing left to split. If you earn more than this, type your monthly income.', [e, b, i]);
  static String replacesRules(int n) =>
      n == 1 ? _t('Replaces your 1 rule.') : _t('Replaces your {0} rules.', [n]);
  static String get useRules => _t('Use these rules');
  static String get changeShares => _t('Change the shares');
  static String get rulesSaved => _t('Saved. You can change them any time in Settings, under Income rules.');
  static String get rulesAsked => _t('You can change any share before using them.');
  static String errShareOver(String p) => _t('The shares are {0} over 100%', [p]);

  // Entry cards
  static String checkCards(int n) => n == 1
      ? _t('Check this one. Tap it to change anything. Nothing is saved until you say it is correct.')
      : _t('Check these {0}. Tap a card to change anything. Nothing is saved until you say it is correct.', [n]);
  static String get allCorrect => _t('All correct, add them');
  static String get oneCorrect => _t('Correct, add it');
  static String get discardCards => _t('Discard');
  static String get correctOne => _t('Correct');
  static String get added => _t('Added');
  static String get notAdded => _t('Not added');
  static String get editDraft => _t('Check the details');
  static String get cardType => _t('Type');
  static String get needsChoice => _t('Tap to choose what is missing');
  static String get looksAdded => _t('This may already be there');
  static String get cardBillEntry => _t('Card bill');
  static String get cardBillFor => _t('Card bill payment');
  static String get notSpending => _t('Lowers what you owe. Not counted as spending.');
  static String get whichLoan => _t('Which loan?');
  static String get noOpenEmi => _t('This loan has no EMI left to pay');
  static String marksEmi(int n, String d) => _t('Marks EMI {0} as paid, due {1}.', [n, d]);
  static String emiDiffers(String a) => _t('The EMI is {0}.', [a]);
  static String addedCount(int n) => n == 1 ? _t('Added.') : _t('Added all {0}.', [n]);
  static String addedSome(int n, int left) => _t('Added {0}. {1} still need something chosen.', [n, left]);
  static String get nothingAdded => _t('Something is missing on these cards. Tap one to fix it.');

  static String get loadingModel => _t('Waking up the assistant. The first time can take a minute.');
  static String get thinking => _t('Looking at your figures');
  static String get noAnswer => _t('No answer came back. Try asking it another way.');
  static String get chatFailed => _t('The assistant stopped. It may be short on memory: close other apps and try again.');
  static String get modelMissing => _t('Want the AI to answer?');
  static String modelMissingBody(AiSize s, bool delivers) => switch ((s, delivers)) {
        (AiSize.full, true) =>
          _t('Chat already answers the usual questions. For anything else, Google Play can bring the AI model to this phone (2.5 GB). It then works without internet.'),
        (AiSize.small, true) =>
          _t('Google Play can bring a small AI model to this phone. It helps chat understand questions asked in other words, and works without internet.'),
        (AiSize.full, false) =>
          _t('Chat already answers the usual questions. For anything else, copy gemma-4-E2B-it.litertlm (2.5 GB) to this phone, then choose it here. You can delete your copy afterwards.'),
        (AiSize.small, false) =>
          _t('This phone has the memory for a small model. Copy a .litertlm file of up to 1.2 GB to it, then choose it here. It helps chat understand questions asked in other words.'),
      };
  static String get getModel => _t('Get it from Google Play');
  static String get modelNotFetched => _t('Google Play did not bring the model. Check the connection and the free space, then try again.');
  static String get chooseFile => _t('Choose the model file');
  static String get addModel => _t('Add the AI model');
  static String get copying => _t('Copying the model');
  static String get copyingBody => _t('Keep the app open until this finishes.');
  static String get modelAdded => _t('Model added');
  static String get modelFailed => _t('That file could not be used.');
  static String get noInsights => _t('Nothing needs your attention right now.');
  static String get removeModel => _t('Remove the AI model?');
  static String get removeModelBody => _t('This frees the space it takes. Chat still answers the usual questions without it.');

  // Answers the app words itself, without the AI
  static String get plainNoLoan => _t('You have not added a loan yet. Add one here, such as "Add home loan 50 lakh at 8.3% for 20 years".');
  static String get plainUnknown => _t('I did not understand that one. I can answer questions about your loans, spending, dues, safe-to-spend money and net worth. Try one of these.');
  static String get plainAskRate => _t('Which ROI are you offered? Ask it like this: "Should I switch my home loan to 7.9%?"');
  static String plainEnds(Object? n, String e) => _t('Your {0} ends in **{1}**.', [n, e]);
  static String plainEndsShort(String e) => _t('Ends in {0}', [e]);
  static String plainInterest(Object? n, String i) => _t('Interest still to pay on your {0} is **{1}**.', [n, i]);
  static String plainEmi(Object? n, String e) => _t('The next EMI on your {0} is **{1}**.', [n, e]);
  static String plainNextEmi(String e) => _t('Next EMI: {0}', [e]);
  static String plainRate(Object? n, String r) => _t('The ROI on your {0} is **{1}**.', [n, r]);
  static String plainPending(Object? n, String p) => _t('**{0}** is pending on your {1}.', [p, n]);
  static String plainPendingShort(String p) => _t('Pending today: {0}', [p]);
  static String plainTotal(String t) => _t('You owe **{0}** on your loans in total.', [t]);
  static String plainRepaid(String p, String i) =>
      _t('Until then you repay {0} of the loan and pay {1} in interest.', [p, i]);
  static String get plainCharges => _t('Ask your bank about prepayment charges first.');
  static String plainOnce(String a, String n) => _t('If you prepay **{0}** on your {1} today:', [a, n]);
  static String get plainKeepEmi => _t('EMI stays, loan ends earlier');
  static String get plainKeepEnd => _t('End date stays, EMI drops');
  static String plainNewRate(String n, String r) => _t('If the ROI on your {0} becomes **{1}**:', [n, r]);
  static String get plainTenureMoves => _t('EMI stays, tenure changes');
  static String get plainEmiMoves => _t('Tenure stays, EMI changes');
  static String get plainNoCharges => _t('No charges are counted yet. Add them to the question, or open Loans, then Loan switch check.');
  static String plainEmptyMonth(String m) => _t('Nothing is recorded for {0} yet.', [m]);
  static String plainCategory(String a, String c, String m) => _t('You spent **{0}** on {1} in {2}.', [a, c, m]);
  static String plainBudget(String b) => _t('Your budget for it is {0} a month.', [b]);
  static String plainNotOver(String m) => _t('You are within every budget in {0}. Your largest spends:', [m]);
  static String get plainNoBudgets => _t('You have no budgets yet, so I cannot tell what is too much. Your largest spends:');
  static String plainOver(String m) => _t('You went over budget here in {0}:', [m]);
  static String plainOverLine(String c, String o, String b) => _t('**{0}:** {1} over your budget of {2}', [c, o, b]);
  static String plainEarned(String a, String m) => _t('You received **{0}** in {1}. Where it went:', [a, m]);
  static String plainSaved(String a, String m) => _t('You kept **{0}** in {1}. Where the rest went:', [a, m]);
  static String plainShort(String a, String m) => _t('You spent **{0}** more than you received in {1}. Where it went:', [a, m]);
  static String plainSpent(String a, String m) => _t('**{0}** went out in {1}, EMIs included. The largest parts:', [a, m]);
  static String plainMonth(String m, String i, String s, String e, String k) =>
      _t('**{0}:** received {1}, spent {2}, EMIs {3}, left {4}', [m, i, s, e, k]);
  static String get plainNoRules => _t('Set your income rules first, then I can say what is safe to spend. Ask "Suggest income rules for me".');
  static String get plainNoIncome => _t('Add this month\'s income first, then I can say what is safe to spend.');
  static String plainOverspent(String a) => _t('Nothing is left to spend freely: you are **{0}** over this month.', [a]);
  static String plainSafe(String a, String d) =>
      _t('You can safely spend **{0}** more this month, about {1} a day.', [a, d]);
  static String plainDues(String e, String b) =>
      _t('Still to pay this month: **{0}** in EMIs and **{1}** in repeating bills.', [e, b]);
  static String plainDue(String n, String a, String d) => _t('{0}: {1}, due {2}', [n, a, d]);
  static String get plainNoCards => _t('You have not added a credit card yet.');
  static String plainCard(String n, String o, String? b, String d) => b == null
      ? _t('**{0}:** {1} owed in total, no bill to pay now', [n, o])
      : _t('**{0}:** {1} owed in total, bill of {2} due {3}', [n, o, b, d]);
  static String get plainNoPeople => _t('Nobody owes you money, and you owe nobody.');
  static String plainNetWorth(String n) => _t('Your net worth is **{0}**.', [n]);
  static String plainOwed(String a) => _t('Loans to repay: {0}', [a]);
  static String answersUsed(int n) =>
      _t('You have used today\'s {0} free AI answers. The questions below still work, and adding things here is always free. Pro has no daily limit.', [n]);
  static String get report => _t('Report this answer');
  static String get reportSubject => _t('FinTrack AI answer');
  static String reportBody(String t) => _t('What is wrong with this answer?\n\n\n---\n{0}', [t]);

  // Loan switch check
  static String get switchTitle => _t('Loan switch check');
  static String get switchBody => _t('See if a lower ROI is worth what the move costs. It works for another bank, or for a lower ROI from your own.');
  static String get switchNoFit => _t('There is no loan to compare. It needs a loan with reducing interest that is still being repaid.');
  static String get roiNow => _t('ROI now');
  static String get roiOffered => _t('ROI offered');
  static String get switchCharges => _t('Charges for the move');
  static String get switchChargesHint => _t('Everything you pay once: processing, legal, valuation, stamp duty and any closing charge.');
  static String get switchKeep => _t('After the move');
  static String get newTenure => _t('New tenure');
  static String get monthsWord => _t('months');
  static String keeps(SwitchKeep k) => switch (k) {
        SwitchKeep.emi => _t('Same EMI'),
        SwitchKeep.endDate => _t('Same end date'),
        SwitchKeep.newTenure => _t('New tenure'),
      };
  static String get worthIt => _t('Saves money');
  static String get notWorthIt => _t('Costs you more');
  static String get switchNet => _t('You save after charges');
  static String get switchCosts => _t('It costs you extra');
  static String get recoveredIn => _t('Charges recovered in');
  static String nowThen(String a, String b) => a == b ? a : '$a → $b';
  static String get switchNoPlans => _t('The extra payments you plan are not part of this comparison.');
  static String get switchHint => _t('Ask your own bank for a lower ROI first: it usually costs less than moving. Get all charges in writing. A longer tenure lowers the EMI but can cost more in the end.');
  static String switchYes(String n, String r, String a) =>
      _t('Moving your {0} to {1} saves you {2} in all, after charges.', [n, r, a]);
  static String switchNo(String n, String r) => _t('Moving your {0} to {1} does not save you money.', [n, r]);

  // Home loan tax
  static String get taxTitle => _t('Home loan tax');
  static String get taxUse => _t('Your home is');
  static String get livedIn => _t('Lived in');
  static String get rentedOut => _t('Rented out');
  static String get taxOfPaid => _t('Paid in the year');
  static String get taxCounts => _t('Counts for tax');
  static String get interestWord => _t('Interest');
  static String get principalWord => _t('Principal');
  static String taxPaid(String a) => _t('of {0} paid', [a]);
  static List<String> taxNotes(int year, bool letOut, bool topUp) => [
        taxSections(year >= AppConstants.newTaxActYear),
        taxLimits(Fmt.money(AppConstants.taxInterestLimit), Fmt.money(AppConstants.taxPrincipalLimit),
            letOut),
        if (topUp && !letOut) taxTopUp(Fmt.money(AppConstants.taxRepairLimit)),
        taxNote,
      ];
  static String taxSections(bool newAct) => newAct
      ? _t('Interest is section 22 and principal is section 123 of the Income-tax Act 2025 (earlier 24(b) and 80C).')
      : _t('Interest is section 24(b) and principal is section 80C.');
  static String taxLimits(String i, String p, bool letOut) => letOut
      ? _t('A rented home has no limit on interest, but a loss can be set off only in part, and in the new regime not at all. Principal counts in the old tax regime only, up to {0} with your other 80C savings.', [p])
      : _t('Old tax regime only. Up to {0} of interest, and up to {1} of principal together with your other 80C savings. The full interest limit needs the home finished within 5 years of the loan.', [i, p]);
  static String taxTopUp(String a) =>
      _t('Top-up loans are counted as used for home repairs: up to {0} of interest and no principal.', [a]);
  static String get taxNote => _t('For your whole loan. Joint owners each claim their own share. Match it with the certificate from your bank before you file. This is a summary, not tax advice.');
  static String get seeWithPro => _t('See it with Pro');

  // Pro
  static String get pro => _t('FinTrack Pro');
  static String get proTitle => _t('Finish your loans sooner');
  static String get proBody => _t('Pro helps you find where your loan money is saved, and keeps the plan going.');
  static String get proActive => _t('Pro is on');
  static String get proOn => _t('Pro is on. Thank you!');
  static String proActiveBody(bool forever) =>
      forever ? _t('You own it for good.') : _t('Your subscription is managed by Google Play.');
  static String get proIncludes => _t('What Pro adds');
  /// One for each of the page's icons.
  static List<(String, String)> get proList => <(String, String)>[
    (_t('All your loans'), _t('{0} active loan is free', [AppConstants.freeLoans])),
    (_t('Repeating prepayments'), _t('Plan, get reminded and track what you saved')),
    (_t('Loan switch check'), _t('A lower ROI against what the move costs')),
    (_t('PDF, Excel and home loan tax report'), _t('For your records and tax filing')),
    (_t('All your credit cards'), _t('{0} card is free', [AppConstants.freeCards])),
    (
      _t('No daily limit on AI answers'),
      _t('{0} a day are free, on phones that can run the AI', [AppConstants.freeAnswersADay])
    ),
    (_t('Prepay or invest'), _t('Which one leaves you with more money')),
    (_t('All your papers'), _t('{0} loan papers or warranties are free', [AppConstants.freePapers])),
    (_t('Every bank statement'), _t('{0} statement is free', [AppConstants.freeStatements])),
    (_t('Family sharing'), _t('See the home\'s money together, by file')),
  ];
  static String proNeeded(ProFeature f) => switch (f) {
        ProFeature.loans => _t('One active loan is free. Pro lets you add all of them and compare which to pay first.'),
        ProFeature.repeatPrepay => _t('Pro keeps this plan going: reminders, tracking and the interest you saved.'),
        ProFeature.loanSwitch => _t('Pro checks if a lower ROI is worth what the move costs.'),
        ProFeature.reports => _t('Pro makes PDF and Excel reports and works out your home loan tax figures.'),
        ProFeature.cards => _t('One credit card is free. Pro lets you add all of them.'),
        ProFeature.invest => _t('Pro compares paying the loan early with investing the same money.'),
        ProFeature.papers => _t('{0} papers are free. Pro keeps all of them, encrypted on this phone.', [AppConstants.freePapers]),
        ProFeature.statements => _t('{0} bank statement is free. Pro lets you add every one.', [AppConstants.freeStatements]),
        ProFeature.family => _t('Pro lets your family see the home\'s money together, without any account or internet.'),
        ProFeature.chat => _t('Pro has no daily limit on AI answers.'),
      };
  static String get plansLoading => _t('Asking Google Play for the prices');
  static String get playUnreachable => _t('Google Play did not answer. Check that the Play Store works and you are signed in, then try again.');
  static String get tryAgain => _t('Try again');
  static String get buy => _t('Buy');
  static String get restoreBuy => _t('Already bought it? Restore');
  static String get nothingToRestore => _t('No purchase was found on this Google account.');
  static String get buyFailed => _t('The purchase did not go through. You were not charged by FinTrack.');
  static String get buyPending => _t('Payment is pending. Pro turns on once Google Play confirms it.');
  static String get manage => _t('Manage in Google Play');

  // Goals
  static String get goals => _t('Savings goals');
  static String get addGoal => _t('Add a goal');
  static String get editGoal => _t('Edit goal');
  static String get goalsHint => _t('Emergency fund and things you save for');
  static String get savedInGoals => _t('Saved in your goals');
  static String get emergencyFund => _t('Emergency fund');
  static String get goalsNote => _t('Still your money, so it is never counted as spending. It is not part of net worth either: if it sits in a deposit you added as an asset, it would count twice.');
  static String get emergencyBody => _t('Money for a bad month, so a job loss or a hospital bill does not stop your EMIs. Add your EMIs and spending first, and the app works out how much you need.');
  static String emergencyNeed(String month, int n, String total) =>
      _t('Your usual month costs {0}, EMIs included. Start with {1} months of it: {2}.', [month, n, total]);
  static String get startFund => _t('Start the fund');
  static String get noGoals => _t('No goals yet');
  static String get noGoalsBody => _t('Save for a phone, a trip or a prepayment, and see when you get there.');
  static String get goalReached => _t('Reached');
  static String get goalNoTarget => _t('Add some spending to work out the target.');
  static String goalOf(String a) => _t('of {0}', [a]);
  static String goalLate(String a) => _t('The date has passed. {0} is still to save.', [a]);
  static String goalPerMonth(String a, String by) => _t('Save {0} a month to get there by {1}.', [a, by]);
  static String goalAtPace(String d) => _t('At this pace you get there in {0}.', [d]);
  static String goalDone(String n) => _t('{0}: you got there!', [n]);
  static String get addToGoal => _t('Put money in');
  static String get takeFromGoal => _t('Take money out');
  static String get addToGoalHint => _t('Move the money in your bank yourself. The app only keeps count.');
  static String get takeFromGoalHint => _t('If you spend it, add the expense as usual.');
  static String get goalTarget => _t('Target');
  static String get covers => _t('Covers');
  static String get goalBy => _t('Get there by');
  static String monthsOfCosts(int n) => _t('{0} months of costs', [n]);
  static String get alreadySaved => _t('Already saved');
  static String get ownAmount => _t('Own amount');
  static String get goalName => _t('What is it for?');
  static String get goalNameHint => _t('For example, new phone');
  static String get howBig => _t('How big');
  static String fundIs(String a) => _t('That is {0} now. It follows your usual costs.', [a]);
  static String goalKind(GoalKind k) =>
      k == GoalKind.emergency ? _t('Emergency fund') : _t('Something else');
  static String get deleteGoal => _t('Delete this goal?');
  static String get deleteMove => _t('Delete this one?');
  static String get deleteGoalBody => _t('Its history goes too. The money itself is not touched.');
  static String get putInGoals => _t('Put into goals');
  static String get tookFromGoals => _t('Taken from goals');

  // Debt-free
  static String get debtFree => _t('Debt-free date');
  static String get debtFreeIn => _t('All loans end in');
  static String get milestones => _t('Milestones');
  static String get milestoneDone => _t('Done');
  static String get sooner => _t('Get there sooner');
  static String get debtFreeStuck => _t('One loan does not end as it is. Its EMI is below the interest.');
  static String timeLeft(String t) => _t('{0} to go', [t]);
  static String nextMilestone(String m, String d) => _t('Next: {0}, {1}', [m, d]);
  static String get debtFreePlanned => _t('Counts your loans, with the extra payments you plan. Card bills and money you borrowed from people are not in it.');
  static String get debtFreeNote => _t('Counts your loans as they are now. Card bills and money you borrowed from people are not in it.');
  static String milestone(MilestoneKind k, String loan) => switch (k) {
        MilestoneKind.quarter => _t('A quarter paid back'),
        MilestoneKind.half => _t('Half paid back'),
        MilestoneKind.threeQuarters => _t('Three quarters paid back'),
        MilestoneKind.tipping => _t('{0}: EMIs pay more loan than interest', [loan]),
        MilestoneKind.loanClosed => _t('{0} is over', [loan]),
        MilestoneKind.debtFree => _t('Debt-free'),
      };

  // Papers
  static String get papers => _t('Papers and warranties');
  static String get addPaper => _t('Add a paper');
  static String get editPaper => _t('Edit paper');
  static String get papersHint => _t('Loan papers, policies, warranty cards');
  static String get noPapers => _t('No papers yet');
  static String get noPapersBody => _t('Take a photo of a loan paper, a policy or a warranty card. It is stored encrypted inside this app only, not in your gallery.');
  static String get paperName => _t('What is it?');
  static String get paperNameHint => _t('For example, fridge warranty');
  static String get paperType => _t('Type');
  static String get paperExpires => _t('Valid until');
  static String get paperFor => _t('Belongs to');
  static String get nothingLinked => _t('Nothing');
  static String get pages => _t('Pages');
  static String get takePhoto => _t('Take a photo');
  static String get fromFiles => _t('From files');
  static String get saveCopy => _t('Save a copy');
  static String get errPages => _t('Add at least one photo or PDF');
  static String get paperRead => _t('This file could not be read. Try a photo or a smaller PDF.');
  static String get papersFull => _t('There is no room for more. Delete papers you no longer need first.');
  static String get expired => _t('Expired');
  static String get deletePaper => _t('Delete this paper?');
  static String get deletePaperBody => _t('Its pages are deleted from the app for good.');
  static String papersSize(String mb) => _t('{0} MB used. Papers are part of your backups.', [mb]);
  static String pagesCount(int n) => n == 1 ? _t('1 page') : _t('{0} pages', [n]);
  static String validUntil(String d) => _t('Valid until {0}', [d]);
  static String pageOf(int n, int of) => _t('Page {0} of {1}', [n, of]);
  static String paperKind(PaperKind k) => switch (k) {
        PaperKind.loan => _t('Loan paper'),
        PaperKind.insurance => _t('Insurance'),
        PaperKind.warranty => _t('Warranty'),
        PaperKind.bill => _t('Bill or receipt'),
        PaperKind.identity => _t('Identity'),
        PaperKind.other => _t('Other'),
      };
  static String paperReminder(String n, int d) =>
      d == 0 ? _t('{0} ends today', [n]) : d == 1 ? _t('{0} ends tomorrow', [n]) : _t('{0} ends in {1} days', [n, d]);
  static String paperReminderBody(String d) => _t('Valid until {0}. Renew or claim it before then.', [d]);

  // Backup reminder
  static String get backupReminder => _t('Time for a backup');
  static String get backupReminderBody => _t('Your data is only on this phone. Save a backup file so a lost phone does not lose it.');
  static String get backupRemindLabel => _t('Remind me to back up');
  static String lastBackupOn(String? d) => d == null ? _t('No backup yet') : _t('Last backup {0}', [d]);
  static String backupEveryLabel(int n) =>
      n == 0 ? _t('Never') : n == 1 ? _t('Every month') : _t('Every {0} months', [n]);

  // Prepay or invest
  static String get investTitle => _t('Prepay or invest?');
  static String get investBody => _t('You have extra money. Should it go into the loan, or into an investment? Both are compared on the day the loan would have ended.');
  static String get extraMonthly => _t('Extra money every month');
  static String get extraOnce => _t('Extra money now');
  static String get expectedReturn => _t('Return you expect from investing');
  static String get expectedReturnHint => _t('Your own guess. Try a low one too.');
  static String get taxOnGains => _t('Tax on the gains');
  static String get bothSame => _t('Both come out the same');
  static String prepayWins(String a) => _t('Prepaying leaves you {0} better off', [a]);
  static String investWins(String a, String r) =>
      _t('Investing leaves you {0} better off, if it really earns {1} a year', [a, r]);
  static String breakEven(String r) =>
      _t('Investing has to earn more than {0} every year to beat your loan.', [r]);
  static String inHandBy(String d) => _t('Money in hand by {0}, loan over either way', [d]);
  static String get ifPrepay => _t('If you prepay');
  static String get ifInvest => _t('If you invest');
  static String get sureOrNot => _t('What you save on the loan is certain while its ROI stays. What an investment earns is not.');
  static String get askInvestAmount => _t('How much extra money is it, and is it once or every month?');
  static String ifReturn(String r, String tax) =>
      _t('This counts a return of {0} a year with {1} tax on the gains. Loans, Prepay or invest lets you change both.', [r, tax]);
  static String get fundFirst => _t('Before either, fill your emergency fund.');
  static String get investNote => _t('After prepaying ends the loan, the EMI you no longer pay is counted as invested too, so the comparison is fair. Bank charges for prepaying and income tax benefits on the loan are not counted. This is arithmetic, not investment advice.');

  static String plainGoal(String n, String saved, String? of) =>
      of == null ? _t('{0}: {1} saved', [n, saved]) : _t('{0}: {1} saved of {2}', [n, saved, of]);
  static String plainGoalMonth(String line, String month) => _t('{0}, needs {1} a month', [line, month]);
  static String get plainNoGoals => _t('You have no savings goals yet. Add one under Money, Savings goals.');
  static String plainAside(String a) => _t('Put {0} aside each month for your yearly costs:', [a]);
  static String plainDebtFree(String d) => _t('All your loans end by **{0}**.', [d]);

  // Yearly costs
  static String get yearlyCosts => _t('Yearly costs');
  static String get addCost => _t('Add a cost');
  static String get setAsideMonthly => _t('Put aside each month');
  static String get commonCosts => _t('Common ones');
  static String inAYear(String a) => _t('{0} in a year', [a]);
  static String get saveForThese => _t('Save for these in a goal');
  static String haveReady(String a) => _t('Have {0} ready by now', [a]);
  static String get yearlyBody => _t('Insurance, school fees, car service: they come once in a while and hurt that month. Add them here and see what to put aside each month instead.');
  static String get yearlyNote => _t('These are your repeating bills that come every 3 months or less often. You get a reminder, and they count as spending only when you pay.');
  static List<(String, int)> get yearlyIdeas => <(String, int)>[
    (_t('Health insurance'), 12),
    (_t('Life insurance'), 12),
    (_t('Car insurance'), 12),
    (_t('School fees'), 3),
    (_t('Car service'), 6),
    (_t('Property tax'), 12),
    (_t('Society maintenance'), 12),
  ];

  // Your plan
  static String get yourPlan => _t('Your plan');
  static String get planFree => _t('Free');
  static String get changePlan => _t('Change your plan');
  static String get planFreeBody => _t('Loans, spending, bills, goals, reminders and backups are free for good.');
  static String get planOwn => _t('Everything is on');
  static String get planOwnBody => _t('This is your own build of the app. Nothing is sold in it.');
  static String get planRenews => _t('Renews by itself until you cancel.');
  static String get planEnds => _t('Cancelled. Pro stays on until the paid time ends.');
  static String get planForGood => _t('You own it for good. Nothing more to pay.');
  static String get seePlans => _t('See Pro plans');
  static String get whatYouUse => _t('What you use');
  static String get switchTo => _t('Switch');
  static String usedOf(int n, int max) => _t('{0} of {1}', [n, max]);
  static String usedAll(int n) => _t('{0}, no limit', [n]);
  static String get activeLoansLabel => _t('Active loans');
  static String get aiToday => _t('AI answers today');
  static String get papersLabel => _t('Papers');
  static String get statementsLabel => _t('Bank statements');
  static String get toYearly => _t('Starts now. You pay for the year, and the days left on your monthly plan are added to it.');
  static String get toMonthly => _t('Starts when your paid year ends. Nothing to pay today.');
  static String get toLifetime => _t('Pay once. Your subscription does not stop by itself, so cancel it in Google Play right after.');
  static String get cancelOld => _t('You own Pro for good, but your subscription is still renewing. Cancel it so you do not pay twice.');
  static String get cancelIt => _t('Cancel the subscription');
  static String get changeStarted => _t('Your plan will change. Google Play sends the details by email.');
  static String startTrial(int d) => _t('Try free for {0} days', [d]);
  static String planName(String id) => id.endsWith(_t('yearly'))
      ? _t('Yearly')
      : id.endsWith(_t('monthly'))
          ? _t('Monthly')
          : _t('Lifetime');
  static String planLine(String id, String p, int trial) {
    if (id.endsWith(_t('lifetime'))) return _t('Pay once, keep it for good.');
    final every = id.endsWith(_t('yearly')) ? _t('year') : _t('month');
    return trial > 0
        ? _t('Free for {0} days, then {1} every {2} until you cancel.', [trial, p, every])
        : _t('{0} every {1} until you cancel.', [p, every]);
  }
  static String get proFine => _t('Google Play takes the payment. You can cancel any time in the Play Store and keep Pro until the paid time ends. Everything you entered stays yours and stays open without Pro, and so do backups.');

  // About
  static String get aboutApp => _t('About');
  static String get privacyPolicy => _t('Privacy policy');
  static String get licences => _t('Open-source licences');
  static String get contact => _t('Contact support');
  static String get noMailApp => _t('No email app was found on this phone.');
  static String versionLine(String v) => _t('Version {0}', [v]);
  static String get errorTitle => _t('This part could not be shown. Your data is safe.');
  static List<(String, String)> get privacySections => <(String, String)>[
    (
      _t('In short'),
      _t('FinTrack keeps everything on your phone. It has no internet permission, no account, no ads and no tracking. We never receive your data.')
    ),
    (
      _t('What is stored'),
      _t('Only what you enter or choose to add: loans, expenses, income, bills, goals, assets, money lent, papers, statement entries and your chats. It is kept encrypted on your phone. The key is protected by Android.')
    ),
    (
      _t('What it never reads'),
      _t('FinTrack does not read your messages, emails, contacts, location or other apps. It opens a statement, photo or file only when you pick it, and the phone\'s own camera app takes the photos.')
    ),
    (
      _t('The AI'),
      _t('If your phone can run it, the AI model works on the phone itself. Your questions are not sent anywhere. In the Google Play version, Google Play delivers the model.')
    ),
    (
      _t('Files you make'),
      _t('Backups and family files are encrypted with a password you choose. PDF, Excel and CSV files are not encrypted. They go only where you choose to save them.')
    ),
    (
      _t('Permissions'),
      _t('Notifications for reminders, starting after a reboot so reminders keep working, and fingerprint or face for the app lock. All of these are handled by your phone.')
    ),
    (
      _t('Buying Pro'),
      _t('If you buy Pro, Google Play handles the payment under its own privacy policy. FinTrack only learns from the Play Store app whether Pro is active.')
    ),
    (
      _t('Writing to us'),
      _t('If you email us or report an AI answer, we receive what is in that email and use it only to reply and fix the problem.')
    ),
    (
      _t('Deleting your data'),
      _t('Delete any item in the app, or uninstall FinTrack to remove everything. Backups you saved elsewhere are yours to delete.')
    ),
  ];

  // Settings
  static String get appearance => _t('Appearance');
  static String get system => _t('Phone');
  static String get lightMode => _t('Light');
  static String get darkMode => _t('Dark');
  static String get privacy => _t('Privacy');
  static String get appLock => _t('App lock');
  static String get appLockHint => _t('Fingerprint, face or phone PIN');
  static String get hideScreen => _t('Block screenshots');
  static String get hideScreenHint => _t('Also hides the app in recent apps');
  static String get reminders => _t('Reminders');
  static String get reminderTime => _t('Reminder time');
  static String get testReminder => _t('Send a test reminder');
  static String get batteryHint => _t('If reminders stop on Xiaomi, Oppo, Vivo or Huawei, set FinTrack to no battery restrictions in phone settings.');
  static String get savings => _t('Savings');
  static String get savingTarget => _t('Monthly saving target');
  static String get notSet => _t('Not set');
  static String get repeating => _t('Repeating entries');
  static String get widget => _t('Home screen widget');
  static String get widgetHint => _t('Shows what you can spend and what is due next, and lets you add entries, without unlocking the app');
  static String get data => _t('Your data');
  static String get backup => _t('Back up');
  static String get restore => _t('Restore a backup');
  static String get backupHint => _t('An encrypted file you keep. Without one, a lost phone means lost data.');
  static String get exportCsv => _t('Export entries as CSV');
  static String get exportCsvHint => _t('Not encrypted. Anyone with the file can read it.');
  static String get passphrase => _t('Passphrase');
  static String get passphraseAgain => _t('Passphrase again');
  static String get passphraseHint => _t('It cannot be recovered. Write it down somewhere safe.');
  static String get showText => _t('Show passphrase');
  static String get hideText => _t('Hide passphrase');
  static String get createBackup => _t('Create backup');
  static String get restoreConfirm => _t('Replace everything?');
  static String get restoreBody => _t('All data on this phone will be replaced by the backup.');
  static String get replace => _t('Replace');
  static String get restored => _t('Backup restored');
  static String get fileSaved => _t('File saved');
  static String get fileNotSaved => _t('The file was not saved. Try again.');
  static String get pickAgain => _t('Your phone closed FinTrack while you chose a file. Choose it again.');
  static String get backupFailed => _t('The backup could not be saved.');
  static String get restoreFailed => _t('Wrong passphrase, or not a FinTrack backup. Nothing was changed.');
  static String get exportFailed => _t('The file could not be saved.');
  static String get lockUnavailable => _t('Set a screen lock on your phone first.');
  static String get remindersBlocked => _t('Notifications are blocked. Allow them in phone settings.');
  static String get aiModel => _t('AI model');
  static String get offline => _t('No internet permission. Nothing leaves this phone.');
  static String get lockedTitle => _t('FinTrack is locked');
  static String get unlock => _t('Unlock');
  static String get unlockReason => _t('Unlock FinTrack');
  static String get startupFailed => _t('Your data could not be opened');
  static String get startupFailedBody => _t('FinTrack could not start. Your data has not been changed. Restart the phone and try again. Do not clear the app data unless you have a backup.');
  static String get startupNoKey => _t('The key that unlocks it is unavailable. Restart the phone and try again. Do not clear the app data unless you have a backup.');

  // Errors
  static String get errFix => _t('Check the marked fields');
  static String get errDate => _t('Choose a date');
  static String get errAmount => _t('Enter an amount above zero');
  static String get errRate => _t('Enter a rate from 0 to 60');
  static String get errTenure => _t('Enter 1 to 480 months');
  static String get errCategory => _t('Choose one');
  static String get errLender => _t('Enter the bank or lender');
  static String get errFirstEmi => _t('Must be after the loan start date');
  static String get errName => _t('Enter a name');
  static String get errEmi => _t('Enter the EMI');
  static String get errEffect => _t('Choose what changed');
  static String get errPast => _t('Choose one');
  static String get errCategoryExists => _t('That name is already used');
  static String get errRateSameDay => _t('There is already an ROI change on this date');
  static String get errMismatch => _t('The passphrases do not match');
  static String errPassphrase(int n) => _t('Use at least {0} characters', [n]);
  static String errEmiLow(String i) => _t('Must be more than the monthly interest of {0}', [i]);
  static String errTooMuch(String p) => _t('Only {0} is pending', [p]);

  // Insights
  static String insCardLate(String n) => _t('{0} bill is late', [n]);
  static String insCardLateBody(String a, String d) => _t('{0} was due on {1}.', [a, d]);
  static String insOverdue(String n) => _t('{0} is overdue', [n]);
  static String insOverdueBody(int n) =>
      n == 1 ? _t('One EMI is not marked as paid.') : _t('{0} EMIs are not marked as paid.', [n]);
  static String insNeverEnds(String n) => _t('{0} is growing', [n]);
  static String get insNeverEndsBody => _t('The EMI is smaller than the monthly interest.');
  static String insOver(String n) => _t('{0} is over budget', [n]);
  static String insOverBody(String o, String b) => _t('{0} above your {1} limit.', [o, b]);
  static String insNear(String n) => _t('{0} is close to its limit', [n]);
  static String insNearBody(String l) => _t('{0} left for this month.', [l]);
  static String insSpike(String n) => _t('{0} is higher than usual', [n]);
  static String insSpikeBody(String a, String avg, int m) =>
      m == 1
          ? _t('{0} so far, against {1} last month.', [a, avg])
          : _t('{0} so far, against {1} on average over the last {2} months.', [a, avg, m]);
  static String insHeavyEmi(String p) => _t('EMIs take {0} of your income', [p]);
  static String get insHeavyEmiBody => _t('Prepaying or a longer tenure would ease the monthly load.');
  static String get insNegative => _t('You spent more than you earned');
  static String insNegativeBody(String a) => _t('{0} more has gone out than came in this month.', [a]);
  static String get insOnTarget => _t('Saving target met');
  static String insOnTargetBody(String s, String t) => _t('{0} left, against a target of {1}.', [s, t]);
  static String insShort(String a) => _t('{0} short of your saving target', [a]);
  static String insShortBody(String s, String t) => _t('{0} left so far, target {1}.', [s, t]);
  static String get insNoIncome => _t('No income added this month');
  static String get insNoIncomeBody => _t('Add your salary or rent to see what you can save.');

  // Reminders and widget
  static String get reminderChannel => _t('EMI reminders');
  static String reminderTitle(String n, int d) => d == 0
      ? _t('{0} EMI is due today', [n])
      : d == 1
          ? _t('{0} EMI is due tomorrow', [n])
          : _t('{0} EMI is due in {1} days', [n, d]);
  static String reminderBody(String a, String d) => _t('Keep {0} ready in your account for {1}.', [a, d]);
  static String get billChannel => _t('Bills and cards');
  static String _when(int d) => d == 0
      ? _t('today')
      : d == 1
          ? _t('tomorrow')
          : _t('in {0} days', [d]);
  static String billReminder(String n, int d) => _t('{0} is due {1}', [n, _when(d)]);
  static String billReminderBody(String a) => _t('{0}. Open FinTrack to confirm it once it is paid.', [a]);
  static String cardReminder(String n, int d) => _t('{0} bill is due {1}', [n, _when(d)]);
  static String cardReminderBody(String a) => _t('{0} to pay.', [a]);
  static String get cardReminderLater => _t('Check your statement for the amount.');
  static String lentReminder(String n, int d) => _t('{0} should pay you back {1}', [n, _when(d)]);
  static String prepayReminder(String n, int d) => _t('Extra payment on {0} is due {1}', [n, _when(d)]);
  static String prepayReminderBody(String a) => _t('{0}. Open FinTrack to confirm it once you have paid.', [a]);
  static String incomeReminder(String n, int d) => d == 0 ? _t('Did {0} come in?', [n]) : _t('{0} is expected {1}', [n, _when(d)]);
  static String incomeReminderBody(String a) => _t('{0}. Open FinTrack to mark it as received or move the date.', [a]);
  static String borrowedReminder(String n, int d) => _t('Repay {0} {1}', [n, _when(d)]);
  static String get actionFailed => _t('EMI not marked as paid');
  static String get actionFailedBody => _t('Open FinTrack and mark it there.');
  static String get reminderTestTitle => _t('Reminders are working');
  static String get reminderTestBody => _t('You will hear from FinTrack before each EMI.');
  static String widgetDue(String n, String d) => _t('{0}, due {1}', [n, d]);
  static String widgetLate(String n, String d) => _t('{0}, was due {1}', [n, d]);

  // Bank statements
  static String get statementsHint => _t('Add many entries from a file, with no repeats');
  static String get statementsBody => _t('Pick a statement you downloaded from your bank: PDF, Excel or CSV. It is read on this phone, checked against the balance your bank printed, and compared with everything already here.');
  static String get statementsPromise => _t('Nothing is saved until you have looked at it, and a whole statement can be taken back.');
  static String get chooseStatement => _t('Choose a statement');
  static String get statementOf => _t('Statement of');
  static String get bankAccount => _t('Bank account');
  static String get statementPassword => _t('Password of the file');
  static String get statementPasswordHint => _t('Banks often use your birth date, PAN or customer number. It is used once and not kept.');
  static String get openStatement => _t('Open statement');
  static String get chooseOther => _t('Choose another file');
  static String get earlierStatements => _t('Added before');
  static String get takeBack => _t('Take back');
  static String get undoStatement => _t('Take back this statement?');
  static String get undoStatementBody => _t('Every entry it added is removed, and bills and plans it settled are open again. What you typed yourself stays.');
  static String get entryName => _t('Name');
  static String get useThis => _t('Use this');
  static String get checkStatement => _t('Check the statement');
  static String statementName(String? card, DateTime from, DateTime to) =>
      _t('{0}, {1} to {2}', [card ?? bankAccount, Fmt.day(from), Fmt.day(to)]);
  static String statementCounts(int added, int same) => _t('{0} added, {1} already here', [added, same]);
  static String statementSaved(int n) => n == 1 ? _t('1 entry added') : _t('{0} entries added', [n]);
  static String get statementNotSaved => _t('The statement could not be saved. Nothing was added.');
  static String addsUp(String from, String to) =>
      _t('Every line adds up with the balance your bank printed, from {0} to {1}.', [from, to]);
  static String notAddsUp(int n) =>
      n == 1
          ? _t('1 line does not add up with the balance your bank printed. It is left out until you decide.')
          : _t('{0} lines do not add up with the balance your bank printed. They are left out until you decide.', [n]);
  static String get noBalance => _t('This statement has no running balance, so the amounts could not be checked. Look through them before you save.');
  static String unreadLines(int n) =>
      n == 1 ? _t('1 line could not be read. Add it by hand.') : _t('{0} lines could not be read. Add them by hand.', [n]);
  static String get toCheck => _t('Please check');
  static String get newLines => _t('New');
  static String get alreadyHere => _t('Already here');
  static String get leftOut => _t('Left out');
  static String get allKnown => _t('Everything in this statement is already here.');
  static String saveLines(int n) => n == 1 ? _t('Save 1 line') : _t('Save {0} lines', [n]);
  static String get nothingToSave => _t('Nothing new to save');
  static String addAs(String c) => _t('Adds as {0}', [c]);
  static String get rowSeen => _t('In a statement you added before');
  static String rowCounted(String w) => w.isEmpty ? _t('Already here') : _t('Already here as {0}', [w]);
  static String rowBill(String n) => _t('Marks {0} as paid', [n]);
  static String rowExpected(String n) => _t('Marks {0} as received', [n]);
  static String rowPrepay(String n) => _t('Extra payment on {0}', [n]);
  static String rowCard(String n) => _t('Payment to {0}, not counted as spending', [n]);
  static String get rowCash => _t('Cash taken out. Add what you spend it on yourself.');
  static String get rowTransfer => _t('Moved between your own accounts');
  static String get rowRefund => _t('Money back on the card');
  static String get rowUnsure => _t('Does not add up with the balance');
  static String get cardPaymentLabel => _t('a card payment');
  static String rowEmi(String n, int no) => _t('EMI {0} of {1}', [no, n]);
  static String rowExtra(String n) => _t('an extra payment on {0}', [n]);
  static String get bankText => _t('What the bank wrote');
  static String get whatToDo => _t('What to do with it');
  static String get addAsEntry => _t('Add as an entry');
  static String get payCard => _t('Payment of a credit card');
  static String get itIsHere => _t('It is already here');
  static String get leaveIt => _t('Leave it out');
  static String statementProblem(StatementProblem p) => switch (p) {
        StatementProblem.password =>
          _t('This file has a password. Open it once in Excel, save it without the password, or use the PDF.'),
        StatementProblem.wrongPassword => _t('That password does not open this file.'),
        StatementProblem.scanned =>
          _t('This PDF is a picture without text. Download the statement from your bank instead of scanning it.'),
        StatementProblem.noTable =>
          _t('No list of transactions was found in this file. Try the Excel or CSV one from your bank.'),
        StatementProblem.broken => _t('This file could not be read. Try another format from your bank.'),
      };

  // Worked answers: whole sentences, so a small model cannot mix up figures
  static String saidBalance(String month, String a, String n, bool ahead) => ahead
      ? _t('At the end of {0}, {1} will be pending on {2}.', [month, a, n])
      : _t('At the end of {0}, {1} was pending on {2}.', [month, a, n]);
  static String saidAfterYears(int years, String d, String paid, bool all, String now, String was, String saved) =>
      '${years == 1 ? _t('After 1 year ({0}): extra paid {1}.', [d, paid]) : _t('After {0} years ({1}): extra paid {2}.', [years, d, paid])} '
      '${all ? _t('Pending on all loans together {0} instead of {1}.', [now, was]) : _t('Pending {0} instead of {1}.', [now, was])} '
      '${_t('Interest saved by then {0}.', [saved])}';
  static String saidSplit(String a) => _t('Split {0} equally between the loans every month.', [a]);
  static String saidFirst(String a, String first, String d, String then, String second) => _t(
      'Put the whole {0} on {1} every month and nothing extra on the other for now. It is repaid in {2}. Then pay {3} extra a month ({0} plus the {1} EMI you no longer pay) on {4}.',
      [a, first, d, then, second]);
  static String saidWhy(String n, String r, String r2, String n2) => _t(
      '{0} charges {1}, more than {2} on {3}, so the same money saves more there.', [n, r, r2, n2]);
  static String saidWay(String n, String a) => _t('{0}: saves {1} interest in total', [n, a]);
  static String saidTotal(String a) => _t('In total: interest saved {0}.', [a]);
  static String saidEnds(String n, String d, String was) => _t('{0} ends {1} instead of {2}.', [n, d, was]);
  static String get saidNever => _t('never at this EMI');
  static String saidWithPlan(String was, String now) =>
      _t('{0} without the planned extra payments, or {1} with them', [was, now]);
  static String saidEmiDue(String a, String d) => _t('{0} due {1}', [a, d]);
  static String saidNeverAt(String a) => _t('At an EMI of {0} the loan would never end.', [a]);
  static String saidEmi(String a, String? was) =>
      was == null ? _t('EMI stays {0}.', [a]) : _t('EMI becomes {0} instead of {1}.', [a, was]);
  static String saidLoanEnds(String d) => _t('The loan ends {0}.', [d]);
  static String saidStillEnds(String d) => _t('The loan still ends {0}.', [d]);
  static String saidEndsMoved(String d, String was) => _t('The loan ends {0} instead of {1}.', [d, was]);
  static String saidYear(String d, String a, String was) =>
      _t('After 1 year ({0}) pending is {1} instead of {2}.', [d, a, was]);
  static String saidSaves(String a) => _t('Over the whole loan, not one year, this saves {0} interest.', [a]);
  static String saidCosts(String a) =>
      _t('Over the whole loan this costs {0} MORE interest. Nothing is saved.', [a]);
  static String saidBounds(String a) => _t('Amount must be between zero and {0}.', [a]);
  static String saidRate(String a, String b) => _t('ROI goes from {0} to {1}.', [a, b]);
  static String get saidRateNever => _t('At the same EMI the loan would never end.');
  static String saidRateSaves(String a) =>
      _t('Interest saved over the whole loan is {0}, before charges.', [a]);
  static String saidRateCosts(String a) => _t('The loan costs {0} MORE interest.', [a]);
  static String saidCharges(String a) => _t('Charges are {0}.', [a]);
  static String saidRecovered(String t) => _t('The charges are recovered after {0}.', [t]);
  static String saidSameEmi(String d, String was) =>
      _t('With the same EMI the loan ends {0} instead of {1}.', [d, was]);
  static String saidBill(String n, String a, String often, String d) =>
      _t('{0}: {1}, {2}, next {3}', [n, a, often, d]);
  static String saidOwes(String n, String a) => _t('{0} owes you {1}', [n, a]);
  static String saidYouOwe(String n, String a) => _t('You owe {0} {1}', [n, a]);

  static String get widgetOld => _t('Open FinTrack to see this month');

  // Units
  static String get yearUnit => _t('yr');
  static String get monthUnit => _t('mo');

  // Language and currency
  static String get languageAndCurrency => _t('Language and currency');
  static String get language => _t('Language');
  static String get phoneLanguage => _t('Same as the phone');
  static String get currency => _t('Currency');
  static String get currencyHint => _t('Changes the sign only. Amounts are not converted.');
  static String get chatLanguageHint =>
      _t('Chat understands the questions it offers in every language. Things you type yourself are read best in English.');
  static String get pdfEnglish => _t('PDF reports are made in English, as they cannot draw this script.');

  // Welcome
  static String get skip => _t('Skip');
  static String get getStarted => _t('Get started');
  static String get goOn => _t('Continue');
  static String stepOf(int n, int of) => _t('Step {0} of {1}', [n, of]);
  static String get welcomeLoan => _t('Finish your loans sooner');
  static String get welcomeLoanBody => _t('See what every extra rupee does to your loan, and keep the rest of your money in one place.');
  static String samplePending(String a) => _t('{0} pending', [a]);
  static String get plannedEnd => _t('Planned end');
  static String get yourEnd => _t('Your end');
  static String get welcomeExtra => _t('Try a small extra');
  static String get extraEveryMonth => _t('Extra every month');
  static String get endsSooner => _t('Ends sooner by');
  static String sampleLoan(String a, String r, int y) => _t('Example: a loan of {0} at {1} for {2} years.', [a, r, y]);
  static String get welcomeSafe => _t('Know what is safe to spend');
  static String get safeThisMonth => _t('safe to spend this month');
  static String get welcomeSafeBody => _t('EMIs, bills and savings come out first. What is left is yours to enjoy.');
  static List<String> get sampleParts => [_t('EMIs'), _t('Bills'), _t('Savings'), _t('Spent')];
  static String get welcomePrivate => _t('It stays on this phone');
  static List<String> get privateFacts => [
    _t('No internet permission'),
    _t('Stored in an encrypted database'),
    _t('Never reads your messages or email'),
  ];
  static String get welcomeChat => _t('Type it the way you say it');
  static String get welcomeChatBody => _t('Add things or ask about your money. Try one:');
  static List<({String amount, String chip, String line, String typed})> get asks => [
    (chip: _t('Add lunch'), typed: _t('250 lunch by UPI'), line: _t('Food, today, by UPI'), amount: Fmt.money(25000)),
    (
      chip: _t('Add a loan'),
      typed: _t('Add home loan 50 lakh at 8.5%'),
      line: _t('Home loan form, filled in'),
      amount: Fmt.money(500000000)
    ),
    (
      chip: _t('Ask a question'),
      typed: _t('Which bills are due soon?'),
      line: _t('Home loan EMI, due in 4 days'),
      amount: Fmt.money(4339100)
    ),
  ];
  static String get welcomeStart => _t('Where do you want to start?');
  static String get startLoan => _t('Add my loan');
  static String get startLoanHint => _t('About a minute');
  static String get startSpending => _t('Track my spending');
  static String get startSpendingHint => _t('Start with your income');
  static String get startIncome => _t('Add my income');
  static String get startFile => _t('Choose the file');
  static String get startRestoreHint => _t('From your old phone');

  // Family
  static String get family => _t('Family');
  static String get familyHint => _t('See the money of the home together');
  static String get familyTitle => _t('One view of the home');
  static String get familyBody => _t('Each person keeps their own FinTrack. Save a file with your totals, hand it to them in any way you like, and add theirs here. A loan you both entered is counted once.');
  static String get familyPrivate => _t('The file is locked with a password you choose together. It holds totals only: no single entries, notes, papers or chats.');
  static String get me => _t('You');
  static String get shareMine => _t('Share my totals');
  static String get addFamily => _t('Add a family file');
  static String get homeWorth => _t('Net worth of the home');
  static String get homeOwned => _t('Owned');
  static String get homeOwed => _t('Owed');
  static String get homeEmis => _t('Next EMIs, all loans');
  static String get homeOut => _t('Spent, EMIs included');
  static String get homeSaved => _t('Left over');
  static String get jointOnce => _t('A loan with two names on it was found in both files and is counted once.');
  static String get familyMembers => _t('Family files');
  static String get familyNewer => _t('These figures do not change on their own. A newer file from the same person replaces the old one.');
  static String asOfFile(String d) => _t('As of {0}', [d]);
  static String removeFamily(String n) => _t('Remove {0}?', [n]);
  static String get removeFamilyBody => _t('Only the copy on this phone is removed.');
  static String get yourName => _t('Your name');
  static String get errFamilyName => _t('Enter the name they will see');
  static String get whatToShare => _t('What goes into the file');
  static String familyPart(FamilyPart p) => switch (p) {
        FamilyPart.loans => _t('Loans and EMIs'),
        FamilyPart.months => _t('Income and spending, month by month'),
        FamilyPart.worth => _t('What you own and owe in total'),
      };
  static String get familyPass => _t('Password for the file');
  static String get familyPassHint => _t('Tell it to them yourself, not in the same message as the file.');
  static String get familyPassAsk => _t('The one they chose when they made the file.');
  static String get saveFamilyFile => _t('Save the file');
  static String get familyFailed => _t('The file could not be made.');
  static String get familyOwn => _t('This is your own file.');
  static String get familyOlder => _t('You already have a newer file from this person.');
  static String get familyNotRead => _t('The password is wrong, or this is not a family file.');
  static String familyAdded(String n) => _t('{0} was added', [n]);

  // Files
  static String get exportExcel => _t('Export to Excel');
  static String get exportExcelHint => _t('Entries, months, loans and EMI plans. Not encrypted.');
  static List<String> get xlEntries => [_t('Date'), _t('Type'), _t('Category'), _t('Description'), _t('Amount')];
  static String get xlMonths => _t('Months');
  static List<String> get xlMonthHead => [_t('Month'), _t('Income'), _t('Spent'), _t('EMIs'), _t('Left over')];
  static List<String> get xlLoanHead => [
    _t('Loan'), _t('Lender'), _t('Type'), _t('Amount taken'), _t('Pending'), _t('ROI %'), _t('Next EMI'), _t('Ends')
  ];
  static List<String> get xlAssetHead => [_t('Asset'), _t('Type'), _t('Value')];
  static const csvHeader = 'Date,Type,Category,Description,Amount';
  static List<String> get scheduleHeader => [
    _t('No.'), _t('Due'), _t('ROI'), _t('Paid'), _t('Interest'), _t('Principal'), _t('Pending'), _t('Status')
  ];

  // Enum labels
  static String loanCategory(LoanCategory c) => switch (c) {
        LoanCategory.home => _t('Home loan'),
        LoanCategory.topUp => _t('Top-up loan'),
        LoanCategory.car => _t('Car loan'),
        LoanCategory.education => _t('Education loan'),
        LoanCategory.personal => _t('Personal loan'),
        LoanCategory.creditCard => _t('Credit card EMI'),
        LoanCategory.gold => _t('Gold loan'),
        LoanCategory.other => _t('Other loan'),
      };
  static String method(InterestMethod m) => m == InterestMethod.reducing ? reducing : flat;
  static String rest(InterestRest r) => r == InterestRest.monthly ? restMonthly : restDaily;
  static String kind(EntryKind k) => k == EntryKind.expense ? expense : income;
  static String status(EmiStatus s) => switch (s) {
        EmiStatus.paid => _t('Paid'),
        EmiStatus.paidLate => _t('Paid late'),
        EmiStatus.overdue => _t('Overdue'),
        EmiStatus.pending => _t('Pending'),
        EmiStatus.upcoming => _t('Upcoming'),
      };
  static String mode(PaymentMode m) => switch (m) {
        PaymentMode.upi => _t('UPI'),
        PaymentMode.cash => _t('Cash'),
        PaymentMode.debitCard => _t('Debit card'),
        PaymentMode.creditCard => _t('Credit card'),
        PaymentMode.netBanking => _t('Net banking'),
        PaymentMode.other => _t('Other'),
      };
  static String assetType(AssetType t) => switch (t) {
        AssetType.property => _t('Property'),
        AssetType.gold => _t('Gold'),
        AssetType.fixedDeposit => _t('Fixed deposit'),
        AssetType.mutualFund => _t('Mutual fund'),
        AssetType.stocks => _t('Stocks'),
        AssetType.vehicle => _t('Vehicle'),
        AssetType.other => _t('Other'),
      };
}
