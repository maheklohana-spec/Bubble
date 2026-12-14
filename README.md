# Bubble

Someone's always with you.

Flutter safety app for Android and iOS. Development build. Do not depend on it for emergency response. No live service or delivery guarantee is included in this repository.

## Run on Android

Use Flutter 3.44.6 and Dart 3.12.2 or compatible, JDK 17+ and an Android SDK matching Flutter. From the directory containing pubspec.yaml run:

    flutter pub get
    flutter analyze
    flutter test
    flutter devices
    flutter run -d <android-device-id>

No cloud keys are needed for the local path. Finish onboarding, then choose **Preview dashboard** without entering credentials. The preview account forms only check local input. Use sample data for evaluation. If the cloud cannot initialize, the app uses this guest mode.

## What to try

- NCII Protection opens official resources and stores text-only notes in flutter_secure_storage. There is no media picker, cloud vault or automated report. No storage bucket is needed. Never save or forward intimate images of minors. Notes are not a forensic archive. No independent app lock is present. Guest notes and contacts are accessible to other users of the unlocked guest profile.
- Add a test number under Trusted Contacts. SOS Options opens the dialler or drafts a message. Review the recipient and body yourself. Do not send a real alert during tests. SMS apps vary, and a draft is not a receipt. SMS snapshots cannot be revoked.
- Walk With Me stores a timer deadline in SQLite and checks it in the foreground. It is not a background alarm. An SMS can include destination, ETA and optional current position. Fake Call is a visual simulation only.
- With cloud configuration, exchange account IDs privately in Twinning. Verify the ID independently. Both participants can end a session or unpair. Only the sender can explicitly publish a location point, and each new point replaces the last. No continuous background tracking. Previously seen data cannot be recalled. Check server state after a network failure.
- Activity shows requests and recipient acknowledgments. A queued row or FCM acceptance does not confirm receipt. Check Twinning for updates. Push requires external configuration. Notifications are generic. One registered device per account. Register again when tokens change.

## Cloud setup for a test environment

1. Use a fresh Supabase project. Review and apply supabase/migrations/20261214000100_safety.sql. Enable email auth. Set the recovery email template to include {{ .Token }} so the in-app recovery code flow can work. Configure your own confirmation URL for sign-up.
2. Launch with --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co and --dart-define=SUPABASE_PUBLISHABLE_KEY=sb_publishable_... . Only public client configuration belongs in a client. Never include admin credentials. Sessions use platform secure storage.
3. For push, configure the platform Firebase apps. Use the platform setup or provide FIREBASE_API_KEY, FIREBASE_APP_ID, FIREBASE_PROJECT_ID, FIREBASE_SENDER_ID via dart defines for public Firebase application settings. Configure APNs and capabilities on iOS. The Android app may need native default Firebase setup for background delivery. Keep FCM auto initialization and token handling under review before release.
4. Deploy supabase/functions/dispatch with the Supabase CLI. Its endpoint uses a dedicated x-bubble-dispatch secret check instead of a user JWT. Set DISPATCH_SECRET to a random high-entropy value (at least 32 characters) and FCM_SERVICE_ACCOUNT to restricted service account JSON in Edge Function secrets only. SUPABASE_SERVICE_ROLE_KEY must stay server-side. Enable FCM HTTP v1. Store the same dispatch secret in Vault under bubble_dispatch_secret and the complete HTTPS function URL under bubble_dispatch_url. Enable pg_cron and pg_net, then review and run supabase/schedule.sql. The worker polls once per minute. Expired walks can trigger an overdue notice within a 15-minute window. A stopped worker, token failure or network outage may prevent notices. There is no automatic resend for ambiguous outcomes. Session access expires via RLS even without cleanup. Deploy retention jobs to remove old rows.
5. Register through Profile on a test device. Use two separate test accounts and a third unrelated account to test access. No cloud resources are provisioned automatically.
6. Maps default to an external link. For embedded maps set BUBBLE_MAPS_KEY via the Android build environment or iOS Xcode build setting to a platform-restricted key, and enable --dart-define=ENABLE_MAPS=true only after native setup. iOS requires a Mac, Xcode, iOS 15+ and appropriate keychain capabilities.

## Release checks still required

- Test on real devices, including denial of permissions, airplane mode, app suspension, deletion, revocation, expired sessions, offline failures, SMS composition and accessibility. Use simulated alerts and consenting testers only.
- Check that unrelated accounts cannot read data, senders cannot accept their own requests, and unpairing removes sessions. Verify that no coordinates, notes or contact details are in push payloads or logs.
- Review Supabase rate limits, retention and abuse handling. Validate email recovery and FCM token rotation. Incident notes are local only. No Porcupine wake word or background monitoring is enabled.
- Replace provisional app.bubble.bubble identifiers before production registration. Configure production release signing separately. Never distribute a debug-signed release. Review permissions and privacy disclosures before any store submission.
- Backend and native builds need independent verification. Static analysis cannot prove successful delivery or safety.
