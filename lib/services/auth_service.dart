import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/entities.dart';
import '../models/enums.dart';
import 'backend_config.dart';

class AuthResult {
  final bool success;
  final String message;
  final AppUser? user;

  const AuthResult({
    required this.success,
    required this.message,
    this.user,
  });
}

/// Layanan Autentikasi JWT berbasis Supabase Auth + tabel `profiles`.
class AuthService {
  SupabaseClient? get _client => BackendConfig.clientOrNull;

  bool get isRemoteEnabled => _client != null;

  bool get hasActiveSession => _client?.auth.currentSession != null;

  String? get currentJwt => _client?.auth.currentSession?.accessToken;

  Future<AppUser?> loadSignedInProfile() async {
    final client = _client;
    final authUser = client?.auth.currentUser;
    if (client == null || authUser == null) return null;

    try {
      final row = await client
          .from('profiles')
          .select('id, display_name, email, role')
          .eq('id', authUser.id)
          .maybeSingle();

      if (row == null) {
        return AppUser(
          id: authUser.id,
          displayName:
              (authUser.userMetadata?['display_name'] as String?) ??
                  (authUser.email?.split('@').first ?? 'Pendaki'),
          email: authUser.email ?? '-',
          role: UserRole.pendaki,
        );
      }

      return AppUser(
        id: row['id'] as String,
        displayName: row['display_name'] as String? ?? 'Pendaki',
        email: row['email'] as String? ?? (authUser.email ?? '-'),
        role: _parseRole(row['role'] as String?),
      );
    } catch (_) {
      return null;
    }
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final client = _client;
    if (client == null) {
      return const AuthResult(
        success: false,
        message:
            'Backend Supabase belum dikonfigurasi (--dart-define=SUPABASE_URL & SUPABASE_ANON_KEY).',
      );
    }

    try {
      await client.auth.signInWithPassword(
        email: email.trim(),
        password: password,
      );
      final profile = await loadSignedInProfile();
      return AuthResult(
        success: profile != null,
        message: profile != null
            ? 'Login JWT berhasil sebagai ${profile.displayName} (${profile.role.label}).'
            : 'Login berhasil, tetapi profil gagal dimuat.',
        user: profile,
      );
    } on AuthException catch (e) {
      return AuthResult(success: false, message: e.message);
    } catch (e) {
      return AuthResult(success: false, message: 'Gagal login: $e');
    }
  }

  Future<AuthResult> signUp({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final client = _client;
    if (client == null) {
      return const AuthResult(
        success: false,
        message:
            'Backend Supabase belum dikonfigurasi (--dart-define=SUPABASE_URL & SUPABASE_ANON_KEY).',
      );
    }

    try {
      final res = await client.auth.signUp(
        email: email.trim(),
        password: password,
        data: {'display_name': displayName.trim()},
      );
      if (res.session == null) {
        return const AuthResult(
          success: true,
          message:
              'Registrasi berhasil. Silakan verifikasi email sebelum masuk.',
        );
      }
      final profile = await loadSignedInProfile();
      return AuthResult(
        success: true,
        message: 'Akun pendaki berhasil dibuat dan masuk.',
        user: profile,
      );
    } on AuthException catch (e) {
      return AuthResult(success: false, message: e.message);
    } catch (e) {
      return AuthResult(success: false, message: 'Gagal daftar: $e');
    }
  }

  Future<void> signOut() async {
    await _client?.auth.signOut();
  }

  static UserRole _parseRole(String? raw) {
    return UserRole.values.firstWhere(
      (r) => r.name == raw,
      orElse: () => UserRole.pendaki,
    );
  }
}
