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
  static const repeats = 'Repeat every month';
  static const repeatsHint = 'You will be asked to confirm it each month.';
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
      'Answers come from Gemma 4 on this phone. The figures come from your own entries.';
  static const chatHint = 'Ask a question', send = 'Send', clearChat = 'Clear chat';
  static const prompts = [
    'Where did I overspend this month?',
    'How much could I save if I prepay 1 lakh?',
    'What if my home loan ROI goes to 9%?',
    'What will I still owe in December 2028?',
  ];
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
  static const widgetHint = 'Shows your next EMI and spending without unlocking the app';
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
  static const reminderTestTitle = 'Reminders are working';
  static const reminderTestBody = 'You will hear from FinTrack before each EMI.';
  static const widgetNoDue = 'No EMI due', widgetSpent = 'Spent this month';
  static String widgetDue(String n, String d) => '$n, $d';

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
