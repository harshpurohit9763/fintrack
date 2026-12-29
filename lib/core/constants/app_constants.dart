/// Every tunable number and key that is not visual. Visual sizes live in
/// core/theme/app_dimens.dart, words in core/constants/app_strings.dart.
abstract final class AppConstants {
  // Loan engine
  static const maxInstalments = 600;
  static const maxTenureMonths = 480;
  static const maxRate = 60.0;
  static const finalInstalmentTolerance = 1.25;
  static const tenureSliver = 0.02;

  // Reminders
  static const reminderChoices = [15, 7, 3, 1, 0];
  static const defaultReminderDays = [7, 3, 1, 0];
  static const defaultReminderHour = 9;
  static const defaultBillReminders = '1,0';
  static const defaultCardReminders = '3,1,0';
  static const reminderInstalmentsAhead = 12;
  static const billMonthsAhead = 3;
  static const maxScheduledReminders = 400;
  static const failureNotice = 900001;

  // Assets
  static const projectionYears = 3;
  static const projectionChoices = [3, 5, 10];

  // Papers. The limit keeps a backup small enough to make and to restore.
  static const papersMostBytes = 60000000;
  static const defaultPaperReminders = '15,3';

  // Backup reminder, in months. Zero is off.
  static const backupChoices = [0, 1, 3, 6];
  static const backupEvery = 1, backupNagDays = 7;

  // Goals and yearly costs
  static const emergencyMonths = [3, 6, 9, 12];
  static const yearlyFrom = 3;

  // Insights
  static const comparisonMonths = 3;
  static const spikeRatio = 1.25;
  static const spikeMinimumPaise = 50000;
  static const heavyEmiRatio = 0.4;
  static const budgetWarnRatio = 0.85;
  static const dueSoonDays = 7;

  // Entry help
  static const suggestionCount = 4;
  static const duplicateWindowDays = 7;
  static const familyMonths = 13;
  static const statementNearDays = 3, statementBillDays = 12, statementExpectedDays = 20;
  static const upcomingBillDays = 7;
  static const billAverageOf = 3;
  static const repeatChoices = [1, 2, 3, 6, 12];
  static const expectedMonthsAhead = 60;
  static const refreshPort = 'fintrack_refresh';

  // Income rules
  static const fullShare = 100.0;
  static const shareSlack = 1;
  static const shareTolerance = 0.001;
  static final emiWords = RegExp(r'\b(emis?|loans?)\b');

  // Planner
  static const plannerStart = 10000000;
  static const plannerStep = 1000000;
  static const repeatStart = 1000000;
  static const repeatStep = 50000;
  static const repeatMost = 10000000;
  static const prepayEvery = [1, 3, 6, 12];
  static const maxStepUp = 50.0;

  // Prepay or invest: only where the fields start, never advice
  static const investReturn = 10.0, investTax = 12.5;

  // Loan switch
  static const switchCharges = 1000000;
  static const switchBetterBy = 0.5;

  // Home loan tax, in paise. Section 24(b) and 80C of the 1961 Act, sections
  // 22 and 123 of the Income-tax Act 2025, which starts with April 2026.
  static const taxInterestLimit = 20000000, taxRepairLimit = 3000000;
  static const taxPrincipalLimit = 15000000;
  static const newTaxActYear = 2026;

  // Pro. Without PLAY=true this is the owner's own build and nothing is sold.
  static const sells = bool.fromEnvironment('PLAY');
  static const supportEmail = String.fromEnvironment('SUPPORT_EMAIL');
  static const proMonthly = 'fintrack_pro_monthly', proYearly = 'fintrack_pro_yearly';
  static const proLifetime = 'fintrack_pro_lifetime';
  static const proPlans = [proYearly, proMonthly, proLifetime];
  static const proKeyName = 'fintrack_pro';
  static const freeLoans = 1, freeCards = 1, freeAnswersADay = 5;
  static const freePapers = 3, freeStatements = 1;

  /// How long a subscription is trusted while Google Play cannot be reached.
  static const proGraceDays = 35;

  // Security
  static const dbFile = 'fintrack.db';
  static const dbKeyName = 'fintrack_db_key';
  static const dbKeyBytes = 32;
  static const backupMagic = 'FINTRACK1';
  static const backupIterations = 210000;
  static const minPassphrase = 8;
  static const relockAfter = Duration(seconds: 30);

  // Offline AI
  static const modelFile = 'gemma-4-E2B-it.litertlm';
  static const aiContextTokens = 4096, aiSmallTokens = 1024, aiPickTokens = 8;
  static const smallModelMost = 1200000000;
  static const aiMaxOutput = 900;
  static const aiHistoryMessages = 4;
  static const aiHistoryChars = 260;
  static const aiToolRounds = 4;
  static const aiTemperature = 0.3;
  static const aiTopK = 40;

  // Chat
  static const chatTitleChars = 60;
  static const followUps = 2, plainTop = 5;

  // Suggested income rules, by the icons of the built-in categories
  static const fixedIcons = {'bills', 'home'};
  static const dailyIcons = {'groceries', 'food', 'transport', 'health', 'education'};
  static const startingNeeds = 0.4, startingSavings = 20.0, tightShare = 5.0;
  static const minIncome = 100000;

  /// Paise an EMI may differ by before it counts as the bank's own.
  static const emiRounding = 200;
  static const chartBars = 6;
  static const planLoans = 4;
  static const planYears = [1, 3, 5];
  static const askMonthly = 500000;
  static const askOnce = 10000000;

  static const channel = 'app.fintrack/platform';
  static const toastDuration = Duration(milliseconds: 3200);
  static const quickToast = Duration(milliseconds: 1600);
}
