import 'package:supabase_flutter/supabase_flutter.dart';

import 'models.dart';

/// Ma'lumotlar bazasi bilan ishlash uchun yagona joy.
class Repo {
  static SupabaseClient get _db => Supabase.instance.client;

  static String? get currentUserId => _db.auth.currentUser?.id;

  // ---------- Kirish ----------
  static Future<void> signIn(String email, String password) =>
      _db.auth.signInWithPassword(email: email, password: password);

  /// Ro'yxatdan o'tish. Email tasdiqlash yoqilgan bo'lsa, sessiya bo'lmaydi
  /// va false qaytadi (foydalanuvchi pochtasini tekshirishi kerak).
  static Future<bool> signUp(String email, String password, String fullName) async {
    final res = await _db.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
    return res.session != null;
  }

  static Future<void> signOut() => _db.auth.signOut();

  // ---------- Profil ----------
  static Future<Profile> profile(String id) async {
    final row = await _db.from('profiles').select().eq('id', id).single();
    return Profile.fromMap(row);
  }

  static Future<Profile?> myProfile() async {
    final id = currentUserId;
    if (id == null) return null;
    return profile(id);
  }

  static Future<void> updateMyProfile(Profile p) async {
    await _db.from('profiles').update(p.toEditableMap()).eq('id', p.id);
  }

  static Future<List<Experience>> experiences(String profileId) async {
    final rows = await _db
        .from('experiences')
        .select()
        .eq('profile_id', profileId)
        .order('start_year', ascending: false);
    return rows.map(Experience.fromMap).toList();
  }

  static Future<void> addExperience(Map<String, dynamic> data) async {
    await _db.from('experiences').insert({...data, 'profile_id': currentUserId});
  }

  static Future<void> deleteExperience(String id) async {
    await _db.from('experiences').delete().eq('id', id);
  }

  static Future<List<Education>> educations(String profileId) async {
    final rows = await _db
        .from('educations')
        .select()
        .eq('profile_id', profileId)
        .order('start_year', ascending: false);
    return rows.map(Education.fromMap).toList();
  }

  static Future<void> addEducation(Map<String, dynamic> data) async {
    await _db.from('educations').insert({...data, 'profile_id': currentUserId});
  }

  static Future<void> deleteEducation(String id) async {
    await _db.from('educations').delete().eq('id', id);
  }

  // ---------- Qidiruv ----------
  static Future<List<Profile>> searchProfiles(String query, {bool mentorsOnly = false}) async {
    // Qidiruv filtri uchun xavfli belgilarni olib tashlaymiz.
    final q = query.replaceAll(RegExp(r'[,()%*\\]'), ' ').trim();
    var req = _db.from('profiles').select().neq('full_name', '');
    if (mentorsOnly) req = req.eq('open_to_mentoring', true);
    if (q.isNotEmpty) {
      req = req.or('full_name.ilike.%$q%,headline.ilike.%$q%,country.ilike.%$q%,'
          'city.ilike.%$q%,origin_region.ilike.%$q%');
    }
    final rows = await req.order('updated_at', ascending: false).limit(50);
    return rows.map(Profile.fromMap).toList();
  }

  // ---------- Lenta ----------
  static Future<List<Post>> posts() async {
    final rows = await _db
        .from('posts')
        .select('*, author:profiles(id, full_name, headline, country, city, is_verified)')
        .order('created_at', ascending: false)
        .limit(50);
    return rows.map(Post.fromMap).toList();
  }

  static Future<void> addPost(String body) async {
    await _db.from('posts').insert({'body': body, 'author_id': currentUserId});
  }

  static Future<void> deletePost(String id) async {
    await _db.from('posts').delete().eq('id', id);
  }

  // ---------- Imkoniyatlar ----------
  static Future<List<Opportunity>> opportunities() async {
    final rows = await _db.from('opportunities').select().order('created_at', ascending: false);
    return rows.map(Opportunity.fromMap).toList();
  }

  static Future<void> addOpportunity(Map<String, dynamic> data) async {
    await _db.from('opportunities').insert({...data, 'created_by': currentUserId});
  }

  static Future<void> deleteOpportunity(String id) async {
    await _db.from('opportunities').delete().eq('id', id);
  }
}

/// Xatolikni foydalanuvchiga tushunarli matnga aylantiradi.
String friendlyError(Object e) {
  if (e is AuthException) {
    final m = e.message.toLowerCase();
    if (m.contains('invalid login')) return 'Email yoki parol noto\'g\'ri.';
    if (m.contains('already registered')) return 'Bu email bilan allaqachon ro\'yxatdan o\'tilgan.';
    if (m.contains('email not confirmed')) return 'Avval pochtangizga kelgan havola orqali emailni tasdiqlang.';
    if (m.contains('password')) return 'Parol kamida 6 ta belgidan iborat bo\'lsin.';
    return e.message;
  }
  if (e is PostgrestException) return 'Ma\'lumotni saqlab bo\'lmadi: ${e.message}';
  return 'Xatolik yuz berdi. Internet aloqasini tekshiring.';
}
