import 'package:supabase_flutter/supabase_flutter.dart';

const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

/// Build with --dart-define=SUPABASE_URL=... --dart-define=SUPABASE_ANON_KEY=...
bool get backendConfigured => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

SupabaseClient get db => Supabase.instance.client;
String get userId => db.auth.currentUser!.id;
String get userName =>
    db.auth.currentUser!.userMetadata?['full_name'] as String? ??
    db.auth.currentUser!.email!.split('@').first;
