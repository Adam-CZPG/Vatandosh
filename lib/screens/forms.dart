import 'package:flutter/material.dart';

import '../data/models.dart';
import '../data/repo.dart';
import '../widgets/common.dart';

/// Umumiy matn maydoni.
class _Field extends StatelessWidget {
  final TextEditingController controller;
  final String label;
  final bool required;
  final int maxLines;
  final TextInputType? keyboard;
  final String? helper;
  final String? Function(String)? extraValidator;

  const _Field(
    this.controller,
    this.label, {
    this.required = false,
    this.maxLines = 1,
    this.keyboard,
    this.helper,
    this.extraValidator,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        keyboardType: keyboard,
        textCapitalization: TextCapitalization.sentences,
        decoration: InputDecoration(
          labelText: required ? '$label *' : label,
          helperText: helper,
          border: const OutlineInputBorder(),
        ),
        validator: (v) {
          final t = (v ?? '').trim();
          if (required && t.isEmpty) return 'Bu maydonni to\'ldiring';
          return extraValidator?.call(t);
        },
      ),
    );
  }
}

String? _yearValidator(String t) {
  if (t.isEmpty) return null;
  final y = int.tryParse(t);
  if (y == null || y < 1950 || y > 2100) return 'Yilni to\'g\'ri kiriting (masalan, 2019)';
  return null;
}

int? _year(TextEditingController c) => int.tryParse(c.text.trim());

List<String> _splitList(String s) =>
    s.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();

/// Forma sahifasi uchun umumiy karkas.
class _FormPage extends StatelessWidget {
  final String title;
  final GlobalKey<FormState> formKey;
  final List<Widget> children;
  final VoidCallback onSave;
  final bool busy;

  const _FormPage({
    required this.title,
    required this.formKey,
    required this.children,
    required this.onSave,
    this.busy = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ...children,
            const SizedBox(height: 8),
            FilledButton(
              onPressed: busy ? null : onSave,
              child: busy
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                  : const Text('Saqlash'),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================= PROFILNI TAHRIRLASH =======================

class EditProfileScreen extends StatefulWidget {
  final Profile profile;
  const EditProfileScreen({super.key, required this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _key = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.fullName);
  late final _headline = TextEditingController(text: widget.profile.headline);
  late final _about = TextEditingController(text: widget.profile.about);
  late final _country = TextEditingController(text: widget.profile.country);
  late final _city = TextEditingController(text: widget.profile.city);
  late final _origin = TextEditingController(text: widget.profile.originRegion);
  late final _skills = TextEditingController(text: widget.profile.skills.join(', '));
  late final _languages = TextEditingController(text: widget.profile.languages.join(', '));
  late bool _mentoring = widget.profile.openToMentoring;
  late bool _consulting = widget.profile.openToConsulting;
  late bool _return = widget.profile.openToReturn;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_name, _headline, _about, _country, _city, _origin, _skills, _languages]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!_key.currentState!.validate()) return;
    setState(() => _busy = true);
    final p = Profile(
      id: widget.profile.id,
      fullName: _name.text.trim(),
      headline: _headline.text.trim(),
      about: _about.text.trim(),
      country: _country.text.trim(),
      city: _city.text.trim(),
      originRegion: _origin.text.trim(),
      skills: _splitList(_skills.text),
      languages: _splitList(_languages.text),
      openToMentoring: _mentoring,
      openToConsulting: _consulting,
      openToReturn: _return,
    );
    try {
      await Repo.updateMyProfile(p);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (mounted) {
        setState(() => _busy = false);
        showSnack(context, friendlyError(e));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return _FormPage(
      title: 'Profilni tahrirlash',
      formKey: _key,
      busy: _busy,
      onSave: _save,
      children: [
        _Field(_name, 'Ism va familiya', required: true),
        _Field(_headline, 'Kasbingiz', helper: 'Masalan: Senior Data Engineer, Siemens'),
        _Field(_country, 'Yashash mamlakati', required: true),
        _Field(_city, 'Shahar'),
        _Field(_origin, 'Asli qayerdan', helper: 'Viloyat yoki shahar, masalan: Samarqand'),
        _Field(_about, 'O\'zingiz haqingizda', maxLines: 4),
        _Field(_skills, 'Ko\'nikmalar', helper: 'Vergul bilan ajrating: Python, AWS, Loyiha boshqaruvi'),
        _Field(_languages, 'Tillar', helper: 'Vergul bilan ajrating: O\'zbek, Ingliz, Rus'),
        const Padding(
          padding: EdgeInsets.only(top: 6, bottom: 4),
          child: Text('Vatanga hissa', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Mentorlikka tayyorman'),
          value: _mentoring,
          onChanged: (v) => setState(() => _mentoring = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Konsultatsiya bera olaman'),
          value: _consulting,
          onChanged: (v) => setState(() => _consulting = v),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Vatanga qaytishni ko\'rib chiqaman'),
          value: _return,
          onChanged: (v) => setState(() => _return = v),
        ),
      ],
    );
  }
}

// ======================= ISH TAJRIBASI =======================

class ExperienceForm extends StatefulWidget {
  const ExperienceForm({super.key});

  @override
  State<ExperienceForm> createState() => _ExperienceFormState();
}

class _ExperienceFormState extends State<ExperienceForm> {
  final _key = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _company = TextEditingController();
  final _location = TextEditingController();
  final _start = TextEditingController();
  final _end = TextEditingController();
  final _desc = TextEditingController();

  @override
  void dispose() {
    for (final c in [_title, _company, _location, _start, _end, _desc]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_key.currentState!.validate()) return;
    Navigator.pop(context, <String, dynamic>{
      'title': _title.text.trim(),
      'company': _company.text.trim(),
      'location': _location.text.trim(),
      'start_year': _year(_start),
      'end_year': _year(_end),
      'description': _desc.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return _FormPage(
      title: 'Ish tajribasi qo\'shish',
      formKey: _key,
      onSave: _save,
      children: [
        _Field(_title, 'Lavozim', required: true),
        _Field(_company, 'Kompaniya / tashkilot', required: true),
        _Field(_location, 'Shahar, mamlakat'),
        _Field(_start, 'Boshlagan yil', required: true, keyboard: TextInputType.number,
            extraValidator: _yearValidator),
        _Field(_end, 'Tugatgan yil', keyboard: TextInputType.number,
            helper: 'Hozir ham shu yerda ishlasangiz, bo\'sh qoldiring', extraValidator: _yearValidator),
        _Field(_desc, 'Qisqacha tavsif', maxLines: 3),
      ],
    );
  }
}

// ======================= TA'LIM =======================

class EducationForm extends StatefulWidget {
  const EducationForm({super.key});

  @override
  State<EducationForm> createState() => _EducationFormState();
}

class _EducationFormState extends State<EducationForm> {
  final _key = GlobalKey<FormState>();
  final _school = TextEditingController();
  final _degree = TextEditingController();
  final _field = TextEditingController();
  final _start = TextEditingController();
  final _end = TextEditingController();

  @override
  void dispose() {
    for (final c in [_school, _degree, _field, _start, _end]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_key.currentState!.validate()) return;
    Navigator.pop(context, <String, dynamic>{
      'school': _school.text.trim(),
      'degree': _degree.text.trim(),
      'field': _field.text.trim(),
      'start_year': _year(_start),
      'end_year': _year(_end),
    });
  }

  @override
  Widget build(BuildContext context) {
    return _FormPage(
      title: 'Ta\'lim qo\'shish',
      formKey: _key,
      onSave: _save,
      children: [
        _Field(_school, 'O\'quv yurti', required: true),
        _Field(_degree, 'Daraja', helper: 'Bakalavr, Magistr, PhD…'),
        _Field(_field, 'Yo\'nalish'),
        _Field(_start, 'Boshlagan yil', keyboard: TextInputType.number, extraValidator: _yearValidator),
        _Field(_end, 'Tugatgan yil', keyboard: TextInputType.number, extraValidator: _yearValidator),
      ],
    );
  }
}

// ======================= IMKONIYAT (faqat admin) =======================

class OpportunityForm extends StatefulWidget {
  const OpportunityForm({super.key});

  @override
  State<OpportunityForm> createState() => _OpportunityFormState();
}

class _OpportunityFormState extends State<OpportunityForm> {
  final _key = GlobalKey<FormState>();
  String _kind = 'job';
  final _title = TextEditingController();
  final _org = TextEditingController();
  final _location = TextEditingController();
  final _desc = TextEditingController();
  final _contact = TextEditingController();

  @override
  void dispose() {
    for (final c in [_title, _org, _location, _desc, _contact]) {
      c.dispose();
    }
    super.dispose();
  }

  void _save() {
    if (!_key.currentState!.validate()) return;
    Navigator.pop(context, <String, dynamic>{
      'kind': _kind,
      'title': _title.text.trim(),
      'organization': _org.text.trim(),
      'location': _location.text.trim(),
      'description': _desc.text.trim(),
      'contact': _contact.text.trim(),
    });
  }

  @override
  Widget build(BuildContext context) {
    return _FormPage(
      title: 'Imkoniyat qo\'shish',
      formKey: _key,
      onSave: _save,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'job', label: Text('Ish')),
              ButtonSegment(value: 'mentorship', label: Text('Mentorlik')),
              ButtonSegment(value: 'project', label: Text('Loyiha')),
            ],
            selected: {_kind},
            onSelectionChanged: (s) => setState(() => _kind = s.first),
          ),
        ),
        _Field(_title, 'Nomi', required: true),
        _Field(_org, 'Tashkilot'),
        _Field(_location, 'Joylashuv', helper: 'Masalan: Toshkent / masofaviy'),
        _Field(_desc, 'Tavsif', maxLines: 5),
        _Field(_contact, 'Bog\'lanish', helper: 'Email, telefon yoki havola'),
      ],
    );
  }
}
