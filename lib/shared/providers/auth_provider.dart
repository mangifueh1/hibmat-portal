import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../core/config/supabase_config.dart';

class AuthState {
  final Session? session;
  final Map<String, dynamic>? profile;
  const AuthState({this.session, this.profile});
}

final authProvider = StreamProvider<AuthState>((ref) async* {
  final client = SupabaseConfig.client;
  Future<AuthState> load() async {
    final session = client.auth.currentSession;
    if (session == null) return const AuthState();
    final profile = await client
        .from('profiles')
        .select('*, faculties(name,code), departments(name,code)')
        .eq('id', session.user.id)
        .maybeSingle();
    return AuthState(session: session, profile: profile);
  }

  yield await load();
  await for (final event in client.auth.onAuthStateChange) {
    if (event.event == AuthChangeEvent.signedOut) {
      yield const AuthState();
    } else {
      yield await load();
    }
  }
});
