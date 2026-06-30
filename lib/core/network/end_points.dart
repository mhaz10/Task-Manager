abstract class EndPoints {
  // ── Supabase Base URLs ──────────────────────────────────────
  static const String supabaseUrl = 'https://huwmmxefubzjxcejovdm.supabase.co';
  static const String supabaseAnonKey = 'sb_publishable_tmE3got__X8tceM6QLgtVw_MRZViuC5';

  // REST API base
  static const String baseUrl = '$supabaseUrl/rest/v1/';

  // Auth base (different path)
  static const String authBaseUrl = '$supabaseUrl/auth/v1/';

  // ── Auth Endpoints ──────────────────────────────────────────
  static const String register = '${authBaseUrl}signup';
  static const String login = '${authBaseUrl}token?grant_type=password';
  static const String logout = '${authBaseUrl}logout';
  static const String refreshToken = '${authBaseUrl}token?grant_type=refresh_token';
  static const String getAuthUser = '${authBaseUrl}user';

  // ── Profile Endpoints ───────────────────────────────────────
  static const String profiles = 'profiles';

  // ── Projects Endpoints ──────────────────────────────────────
  static const String projects = 'projects';

  // ── Tasks Endpoints ─────────────────────────────────────────
  static const String tasks = 'tasks';
}
