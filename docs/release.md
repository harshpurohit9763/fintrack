# Releasing on Google Play

## 1. Signing key (once, you only)

Run this yourself and choose the password. Keep a copy of the file and the password
somewhere safe: they sign every later update.

```powershell
keytool -genkeypair -v -keystore "$HOME\fintrack-upload.jks" -alias upload -keyalg RSA -keysize 2048 -validity 10000
```

Then create `android/key.properties` (git ignores it):

```properties
storeFile=C:/Users/YOU/fintrack-upload.jks
storePassword=...
keyAlias=upload
keyPassword=...
```

A build with this key cannot update a phone that has the old debug-signed app. Make a
backup in Settings, uninstall, install the new one, then restore.

## 2. Products in Play Console

| Product id | Type | Suggested price |
|---|---|---|
| `fintrack_pro_monthly` | Subscription | ₹79 a month |
| `fintrack_pro_yearly` | Subscription, 14-day free trial offer | ₹599 a year |
| `fintrack_pro_lifetime` | One-time product | ₹1,499 |

The app shows whatever price Play Console has. Nothing is written in the code.

## 3. Build

Create `play.json` in the project folder (git ignores it):

```json
{ "PLAY": true, "SUPPORT_EMAIL": "your public support address" }
```

`PLAY` turns selling on. Without it everything is unlocked, for your own phone.
`SUPPORT_EMAIL` turns on "Report this answer" and "Contact support"; Google Play needs
the first one because the app has AI.

```powershell
flutter build appbundle --release --dart-define-from-file=play.json
```

Raise `version` in `pubspec.yaml` for every upload.

## 4. Play Console forms

| Form | Answer |
|---|---|
| Privacy policy | Publish [privacy-policy.md](privacy-policy.md) on a public page and give its link |
| Data safety | No data collected or shared by the app. Purchases are handled by Google Play. Check this against the form's wording when you fill it in |
| Financial features | Declare what the form lists for budgeting and loan tracking. The app gives no loans and moves no money |
| AI-generated content | Yes, text, made on the phone, with a report option |
| Ads | None |
| Testing | A new personal account needs a closed test with 12 testers for 14 days |

## 5. Test before going live

- Buy, cancel and restore with a licence tester account.
- Turn a repeating prepayment reminder on and wait for it.
- Install on a phone with less than 8 GB of memory and ask the example questions.

## 6. The AI model for store users

Google Play brings the model as AI packs, after the user asks for it in Chat. A pack
holds 1.5 GB at most, so the big model is cut in two and joined on the phone. Phones
with 4 to 6 GB of memory get a small model if you add one.

```powershell
dart run tool/make_ai_packs.dart C:/path/gemma-4-E2B-it.litertlm C:/path/small.litertlm
```

Then build the bundle with the packs in it:

```powershell
flutter build appbundle --release --dart-define-from-file=play.json --android-project-arg=aiPacks=true
```

Without `aiPacks` the app has no download code at all and the model is picked as a file.
The download itself can only be tested from a Play Console test track.

Fill in the AI pack section of the Data safety form the same way: nothing is collected.
