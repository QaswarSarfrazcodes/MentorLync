import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../core/backend.dart';
import '../theme/mentorlync_colors.dart';
import 'home_screen.dart';

/// Email sign in / sign up.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.asExpert});

  final bool asExpert;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _signUp = false;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _say(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (!backendConfigured) {
      _say('Sign in is not set up in this build.');
      return;
    }
    setState(() => _busy = true);
    try {
      final email = _email.text.trim();
      if (_signUp) {
        final res = await db.auth.signUp(
          email: email,
          password: _password.text,
          data: {'full_name': _name.text.trim()},
        );
        if (res.session == null) {
          if (mounted) _say('Check your email to confirm the account, then sign in.');
          return;
        }
      } else {
        await db.auth.signInWithPassword(email: email, password: _password.text);
      }
      if (!mounted) return;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute<void>(builder: (_) => HomeScreen(asExpert: widget.asExpert)),
        (route) => false,
      );
    } on AuthException catch (e) {
      if (mounted) _say(e.message);
    } catch (_) {
      if (mounted) _say('Could not reach the server. Try again.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(_signUp ? 'Create your account' : 'Welcome back', style: MentorLyncText.headline),
              const SizedBox(height: 24),
              if (_signUp)
                TextFormField(
                  controller: _name,
                  decoration: const InputDecoration(labelText: 'Full name'),
                  validator: (v) => v!.trim().isEmpty ? 'Enter your name' : null,
                ),
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => v!.contains('@') ? null : 'Enter a valid email',
              ),
              TextFormField(
                controller: _password,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (v) => v!.length >= 8 ? null : 'At least 8 characters',
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: Text(_signUp ? 'Sign up' : 'Sign in'),
              ),
              TextButton(
                onPressed: () => setState(() => _signUp = !_signUp),
                child: Text(_signUp ? 'I already have an account' : 'Create an account'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
