import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/material.dart';

const secure = FlutterSecureStorage();
SupabaseClient? cloud;
bool get signedIn => cloud?.auth.currentUser != null;
String get scope => cloud?.auth.currentUser?.id ?? 'guest';

class SessionStore extends LocalStorage {
  final String key;
  const SessionStore(this.key);
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> hasAccessToken() => secure.containsKey(key: key);
  @override
  Future<String?> accessToken() => secure.read(key: key);
  @override
  Future<void> persistSession(String value) =>
      secure.write(key: key, value: value);
  @override
  Future<void> removePersistedSession() => secure.delete(key: key);
}

Future<void> initializeCloud() async {
  const url = String.fromEnvironment('SUPABASE_URL');
  const key = String.fromEnvironment('SUPABASE_PUBLISHABLE_KEY');
  if (!url.startsWith('https://') || !key.startsWith('sb_publishable_')) return;
  await Supabase.initialize(
    url: url,
    publishableKey: key,
    debug: false,
    authOptions: FlutterAuthClientOptions(
      localStorage: SessionStore('session_${Uri.parse(url).host}'),
      detectSessionInUri: false,
    ),
  );
  cloud = Supabase.instance.client;
}

Future<void> external(BuildContext context, Uri uri) async {
  try {
    if (await launchUrl(uri, mode: LaunchMode.externalApplication)) return;
  } catch (_) {}
  if (context.mounted) {
    message(context, 'Unable to open the external app. No action confirmed.');
  }
}

void message(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

Future<void> notifications(bool enable) async {
  final db = cloud!;
  final id = db.auth.currentUser!.id;
  if (!enable) {
    await db.from('devices').delete().eq('user_id', id);
    return;
  }
  if (Firebase.apps.isEmpty) {
    const key = String.fromEnvironment('FIREBASE_API_KEY');
    if (key.isEmpty) {
      await Firebase.initializeApp();
    } else {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: key,
          appId: String.fromEnvironment('FIREBASE_APP_ID'),
          messagingSenderId: String.fromEnvironment('FIREBASE_SENDER_ID'),
          projectId: String.fromEnvironment('FIREBASE_PROJECT_ID'),
        ),
      );
    }
  }
  final fcm = FirebaseMessaging.instance;
  final permission = await fcm.requestPermission();
  if (permission.authorizationStatus != AuthorizationStatus.authorized) {
    throw StateError('permission');
  }
  // HTTP v1 dispatch uses a legacy registration token, not an installation ID.
  // ignore: deprecated_member_use
  final token = await fcm.getToken();
  if (token == null || scope != id) throw StateError('token');
  await db.from('devices').upsert({'user_id': id, 'token': token});
}
