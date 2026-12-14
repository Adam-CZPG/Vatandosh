/// Ma'lumotlar bazasidagi jadvallarga mos modellar.

List<String> _strings(dynamic v) =>
    v is List ? v.map((e) => e.toString()).toList() : <String>[];

String _str(dynamic v) => v?.toString() ?? '';

int? _int(dynamic v) => v is int ? v : int.tryParse(_str(v));

class Profile {
  final String id;
  final String fullName;
  final String headline;
  final String about;
  final String country;
  final String city;
  final String originRegion;
  final List<String> skills;
  final List<String> languages;
  final bool openToMentoring;
  final bool openToConsulting;
  final bool openToReturn;
  final bool isVerified;
  final bool isAdmin;

  const Profile({
    required this.id,
    this.fullName = '',
    this.headline = '',
    this.about = '',
    this.country = '',
    this.city = '',
    this.originRegion = '',
    this.skills = const [],
    this.languages = const [],
    this.openToMentoring = false,
    this.openToConsulting = false,
    this.openToReturn = false,
    this.isVerified = false,
    this.isAdmin = false,
  });

  factory Profile.fromMap(Map<String, dynamic> m) => Profile(
        id: _str(m['id']),
        fullName: _str(m['full_name']),
        headline: _str(m['headline']),
        about: _str(m['about']),
        country: _str(m['country']),
        city: _str(m['city']),
        originRegion: _str(m['origin_region']),
        skills: _strings(m['skills']),
        languages: _strings(m['languages']),
        openToMentoring: m['open_to_mentoring'] == true,
        openToConsulting: m['open_to_consulting'] == true,
        openToReturn: m['open_to_return'] == true,
        isVerified: m['is_verified'] == true,
        isAdmin: m['is_admin'] == true,
      );

  /// Faqat foydalanuvchi o'zi o'zgartira oladigan maydonlar.
  Map<String, dynamic> toEditableMap() => {
        'full_name': fullName,
        'headline': headline,
        'about': about,
        'country': country,
        'city': city,
        'origin_region': originRegion,
        'skills': skills,
        'languages': languages,
        'open_to_mentoring': openToMentoring,
        'open_to_consulting': openToConsulting,
        'open_to_return': openToReturn,
      };

  String get displayName => fullName.isEmpty ? 'Ismsiz a\'zo' : fullName;

  String get location => [city, country].where((s) => s.isNotEmpty).join(', ');

  bool get isEmpty => fullName.isEmpty && headline.isEmpty;

  List<String> get badges => [
        if (openToMentoring) 'Mentorlikka tayyor',
        if (openToConsulting) 'Konsultatsiya beraman',
        if (openToReturn) 'Vatanga qaytishni ko\'rib chiqaman',
      ];
}

class Experience {
  final String id;
  final String title;
  final String company;
  final String location;
  final int startYear;
  final int? endYear;
  final String description;

  const Experience({
    required this.id,
    required this.title,
    required this.company,
    this.location = '',
    required this.startYear,
    this.endYear,
    this.description = '',
  });

  factory Experience.fromMap(Map<String, dynamic> m) => Experience(
        id: _str(m['id']),
        title: _str(m['title']),
        company: _str(m['company']),
        location: _str(m['location']),
        startYear: _int(m['start_year']) ?? 0,
        endYear: _int(m['end_year']),
        description: _str(m['description']),
      );

  String get period => '$startYear — ${endYear?.toString() ?? 'hozir'}';
}

class Education {
  final String id;
  final String school;
  final String degree;
  final String field;
  final int? startYear;
  final int? endYear;

  const Education({
    required this.id,
    required this.school,
    this.degree = '',
    this.field = '',
    this.startYear,
    this.endYear,
  });

  factory Education.fromMap(Map<String, dynamic> m) => Education(
        id: _str(m['id']),
        school: _str(m['school']),
        degree: _str(m['degree']),
        field: _str(m['field']),
        startYear: _int(m['start_year']),
        endYear: _int(m['end_year']),
      );

  String get subtitle {
    final parts = [degree, field].where((s) => s.isNotEmpty).join(', ');
    final years = startYear == null ? '' : ' ($startYear — ${endYear ?? 'hozir'})';
    return '$parts$years'.trim();
  }
}

class Post {
  final String id;
  final String authorId;
  final String body;
  final DateTime createdAt;
  final Profile? author;

  const Post({
    required this.id,
    required this.authorId,
    required this.body,
    required this.createdAt,
    this.author,
  });

  factory Post.fromMap(Map<String, dynamic> m) {
    final a = m['author'];
    return Post(
      id: _str(m['id']),
      authorId: _str(m['author_id']),
      body: _str(m['body']),
      createdAt: DateTime.tryParse(_str(m['created_at']))?.toLocal() ?? DateTime.now(),
      author: a is Map<String, dynamic> ? Profile.fromMap(a) : null,
    );
  }
}

class Opportunity {
  final String id;
  final String kind;
  final String title;
  final String organization;
  final String location;
  final String description;
  final String contact;
  final DateTime? deadline;

  const Opportunity({
    required this.id,
    required this.kind,
    required this.title,
    this.organization = '',
    this.location = '',
    this.description = '',
    this.contact = '',
    this.deadline,
  });

  factory Opportunity.fromMap(Map<String, dynamic> m) => Opportunity(
        id: _str(m['id']),
        kind: _str(m['kind']),
        title: _str(m['title']),
        organization: _str(m['organization']),
        location: _str(m['location']),
        description: _str(m['description']),
        contact: _str(m['contact']),
        deadline: DateTime.tryParse(_str(m['deadline'])),
      );

  static const kindLabels = {
    'job': 'ISH O\'RNI',
    'mentorship': 'MENTORLIK',
    'project': 'LOYIHA',
  };

  String get kindLabel => kindLabels[kind] ?? kind.toUpperCase();
}

/// "Bir necha kun oldin" ko'rinishidagi vaqt.
String timeAgo(DateTime t) {
  final d = DateTime.now().difference(t);
  if (d.inMinutes < 1) return 'hozirgina';
  if (d.inMinutes < 60) return '${d.inMinutes} daqiqa oldin';
  if (d.inHours < 24) return '${d.inHours} soat oldin';
  if (d.inDays < 30) return '${d.inDays} kun oldin';
  return '${t.day.toString().padLeft(2, '0')}.${t.month.toString().padLeft(2, '0')}.${t.year}';
}
