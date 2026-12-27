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
  static const reminderInstalmentsAhead = 12;
  static const maxScheduledReminders = 400;

  // Assets
  static const projectionYears = 3;
  static const projectionChoices = [3, 5, 10];

  // Insights
  static const comparisonMonths = 3;
  static const spikeRatio = 1.25;
  static const spikeMinimumPaise = 50000;
  static const heavyEmiRatio = 0.4;
  static const budgetWarnRatio = 0.85;
  static const dueSoonDays = 7;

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
  static const aiContextTokens = 4096;
  static const aiMaxOutput = 700;
  static const aiToolRounds = 4;
  static const aiTemperature = 0.3;
  static const aiTopK = 40;

  static const channel = 'app.fintrack/platform';
  static const toastDuration = Duration(milliseconds: 3200);
}
