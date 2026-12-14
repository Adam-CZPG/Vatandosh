/// Vaqtinchalik namunaviy ma'lumotlar. Ma'lumotlar bazasi ulangach,
/// bu fayl o'rniga haqiqiy so'rovlar ishlatiladi.

class Experience {
  final String title;
  final String company;
  final String period;
  const Experience(this.title, this.company, this.period);
}

class Member {
  final String name;
  final String headline;
  final String location;
  final String origin;
  final int years;
  final List<String> skills;
  final List<String> badges;
  final bool verified;
  final List<Experience> experience;
  final String education;

  const Member({
    required this.name,
    required this.headline,
    required this.location,
    required this.origin,
    required this.years,
    required this.skills,
    this.badges = const [],
    this.verified = false,
    this.experience = const [],
    this.education = '',
  });
}

class Post {
  final String author;
  final String meta;
  final String body;
  final bool official;
  final String? tag;
  const Post(this.author, this.meta, this.body, {this.official = false, this.tag});
}

class Opportunity {
  final String kind;
  final String title;
  final String org;
  final String note;
  final String action;
  const Opportunity(this.kind, this.title, this.org, this.note, this.action);
}

const currentUser = Member(
  name: '[Ism Familiya]',
  headline: 'Senior Data Engineer · Ma\'lumotlar platformalari',
  location: 'Berlin, Germaniya',
  origin: 'Samarqand',
  years: 12,
  skills: ['Python', 'Apache Spark', 'AWS', 'O\'zbek · Ingliz · Nemis · Rus'],
  badges: ['Mentorlikka tayyor', 'Konsultatsiya beraman'],
  verified: true,
  experience: [
    Experience('Senior Data Engineer', '[Kompaniya] · Berlin', '2021 — hozir'),
    Experience('Data Analyst', '[Kompaniya] · Toshkent', '2017 — 2021'),
  ],
  education: 'TU München — Magistratura, Informatika (2015 — 2017)',
);

const members = <Member>[
  currentUser,
  Member(
    name: '[Ism Familiya]',
    headline: 'Product Manager',
    location: 'München, Germaniya',
    origin: 'Toshkent',
    years: 8,
    skills: ['Fintech', 'B2B SaaS'],
    badges: ['Konsultatsiya beraman'],
  ),
  Member(
    name: '[Ism Familiya]',
    headline: 'Backend Developer',
    location: 'Hamburg, Germaniya',
    origin: 'Farg\'ona',
    years: 5,
    skills: ['Go', 'Kubernetes'],
    verified: true,
  ),
  Member(
    name: '[Ism Familiya]',
    headline: 'Muhandis, batareya ishlab chiqarish',
    location: 'Seul, Koreya',
    origin: 'Andijon',
    years: 9,
    skills: ['Ishlab chiqarish', 'Sifat nazorati'],
    badges: ['Mentorlikka tayyor'],
    verified: true,
  ),
];

const posts = <Post>[
  Post(
    '«Vatandoshlar» jamoat fondi',
    'Rasmiy e\'lon · 2 soat oldin',
    'Sog\'liqni saqlash sohasidagi vatandosh shifokorlar uchun onlayn '
        'mentorlik dasturiga ariza qabuli boshlandi.',
    official: true,
  ),
  Post(
    '[Ism Familiya]',
    'Muhandis · Seul, Koreya · 1 kun',
    'Yangi lavozimga o\'tdim! Shu sohaga qiziqqan o\'zbek talabalar bilan '
        'bajonidil gaplashaman.',
    tag: 'Yangi lavozim',
  ),
];

const opportunities = <Opportunity>[
  Opportunity('ISH O\'RNI · GIBRID', 'Bosh ma\'lumotlar arxitektori',
      '[Tashkilot] · Toshkent / masofaviy', 'Talab: 7+ yil tajriba', 'Ariza berish'),
  Opportunity('MENTORLIK · ONLAYN', 'Yosh shifokorlar uchun mentor',
      '«Vatandoshlar» fondi · [Hamkor klinika]', 'Oyiga 2 soat', 'Mentor bo\'lish'),
  Opportunity('LOYIHA · «100 G\'OYA»', 'Viloyat kasalxonalarini raqamlashtirish',
      'Ekspert va maslahatchilar izlanmoqda', '[SON] ishtirokchi', 'Qo\'shilish'),
];
