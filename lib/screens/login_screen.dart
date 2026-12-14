import 'package:flutter/material.dart';

import '../data/repo.dart';
import '../theme.dart';

/// Kirish va ro'yxatdan o'tish (email + parol).
/// OneID, telefon, Google va Apple orqali kirish keyingi bosqichda qo'shiladi.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _busy = false;
  String? _message;
  bool _messageIsError = true;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _message = null;
    });
    try {
      if (_register) {
        final signedIn = await Repo.signUp(
            _email.text.trim(), _password.text, _name.text.trim());
        if (!signedIn && mounted) {
          setState(() {
            _messageIsError = false;
            _message = 'Pochtangizga tasdiqlash xati yuborildi. Havolani bosing, '
                'so\'ng shu yerda «Kirish» orqali kiring.';
            _register = false;
          });
        }
      } else {
        await Repo.signIn(_email.text.trim(), _password.text);
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messageIsError = true;
          _message = friendlyError(e);
        });
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              color: AppColors.primary,
              padding: EdgeInsets.fromLTRB(
                  28, MediaQuery.of(context).padding.top + 36, 28, 28),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 24,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.public, color: AppColors.primary, size: 28),
                      ),
                      SizedBox(width: 12),
                      Text('Vatandosh',
                          style: TextStyle(
                              color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
                    ],
                  ),
                  SizedBox(height: 18),
                  Text(
                    'Dunyodagi o\'zbek mutaxassislari — bitta tarmoqda',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        height: 1.15,
                        fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SegmentedButton<bool>(
                      segments: const [
                        ButtonSegment(value: false, label: Text('Kirish')),
                        ButtonSegment(value: true, label: Text('Ro\'yxatdan o\'tish')),
                      ],
                      selected: {_register},
                      onSelectionChanged: (s) => setState(() {
                        _register = s.first;
                        _message = null;
                      }),
                    ),
                    const SizedBox(height: 20),
                    if (_register) ...[
                      TextFormField(
                        controller: _name,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                            labelText: 'Ism va familiya', border: OutlineInputBorder()),
                        validator: (v) =>
                            (v == null || v.trim().length < 3) ? 'Ism va familiyani kiriting' : null,
                      ),
                      const SizedBox(height: 12),
                    ],
                    TextFormField(
                      controller: _email,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration:
                          const InputDecoration(labelText: 'Email', border: OutlineInputBorder()),
                      validator: (v) =>
                          (v == null || !v.contains('@')) ? 'To\'g\'ri email kiriting' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _password,
                      obscureText: true,
                      decoration: const InputDecoration(
                          labelText: 'Parol (kamida 6 belgi)', border: OutlineInputBorder()),
                      validator: (v) =>
                          (v == null || v.length < 6) ? 'Parol kamida 6 belgi bo\'lsin' : null,
                    ),
                    if (_message != null) ...[
                      const SizedBox(height: 14),
                      Text(
                        _message!,
                        style: TextStyle(
                          color: _messageIsError ? Colors.red.shade800 : AppColors.greenText,
                          height: 1.4,
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: _busy ? null : _submit,
                      child: _busy
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                          : Text(_register ? 'Ro\'yxatdan o\'tish' : 'Kirish'),
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'OneID, telefon raqam, Google va Apple orqali kirish tez orada qo\'shiladi.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 12, color: AppColors.textSubtle, height: 1.5),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
