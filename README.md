# FinTrack

A private, fully offline finance tracker for Android. Loans, prepayments, daily
spending, bills, cards, budgets and net worth, with a chat that answers from your
own entries.

- **Offline.** The app has no internet permission. Nothing leaves the phone.
- **Encrypted.** Data sits in an encrypted database; the key is protected by Android.
- **One source of truth.** Only what the user types in or picks, such as a bank statement
  file. No messages, email or other apps.
- **10 languages, 27 currencies.** English, Hindi, Marathi, Gujarati, Bengali, Tamil,
  Spanish, French, Portuguese and German. Words are in `assets/lang`, keyed by the English text.
- **AI on the phone.** Gemma 4 E2B on phones with about 8 GB of memory. Other phones get
  the same questions answered by the app itself, without a model.

## Run and test

| Task | Command |
|---|---|
| Run | `flutter run` |
| Check | `flutter analyze` |
| Test | `flutter test` |
| Test with the real model | `FINTRACK_AI=1 flutter test test/ai_model_test.dart` |
| Build for your own phone, everything unlocked | `flutter build apk --release --target-platform android-arm64` |
| Build for Google Play | see [docs/release.md](docs/release.md) |

## Layout

| Folder | Holds |
|---|---|
| `lib/domain` | Plain maths and rules: loan engine, prepayments, loan switch, tax |
| `lib/data` | Encrypted database and repository |
| `lib/controllers` | State; `FinanceStore` derives every figure |
| `lib/services` | AI, reports, backup, reminders, Google Play |
| `lib/ui` | Screens |
| `lib/core` | Theme, shared widgets, all words and constants |
