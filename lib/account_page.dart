import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const _accountForest = Color(0xFF174C3B);

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});
  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  bool _createAccount = true;
  bool _obscurePassword = true;
  bool _busy = false;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_email.text.trim().isEmpty || _password.text.length < 6 ||
        (_createAccount && _name.text.trim().isEmpty)) {
      _message(_createAccount
          ? 'Plotëso emrin, emailin dhe një fjalëkalim me së paku 6 karaktere.'
          : 'Shkruaj emailin dhe fjalëkalimin (minimumi 6 karaktere).');
      return;
    }
    setState(() => _busy = true);
    try {
      final auth = FirebaseAuth.instance;
      if (_createAccount) {
        final credential = await auth.createUserWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        final name = _name.text.trim();
        await credential.user!.updateDisplayName(name);
        await FirebaseFirestore.instance.collection('users').doc(credential.user!.uid).set({
          'uid': credential.user!.uid,
          'name': name,
          'email': _email.text.trim(),
          'role': 'user',
          'createdAt': FieldValue.serverTimestamp(),
        });
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      } else {
        await auth.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        if (mounted) {
          Navigator.of(context).pop(true);
        }
      }
    } on FirebaseAuthException catch (e) {
      _message(_authError(e.code));
    } catch (_) {
      _message('Ndodhi një gabim. Kontrollo lidhjen dhe konfigurimin e Firebase.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _authError(String code) {
    switch (code) {
      case 'email-already-in-use': return 'Ky email është regjistruar tashmë.';
      case 'invalid-email': return 'Adresa e emailit nuk është e vlefshme.';
      case 'weak-password': return 'Fjalëkalimi është tepër i dobët.';
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential': return 'Emaili ose fjalëkalimi nuk është i saktë.';
      case 'too-many-requests': return 'Shumë tentativa. Provo përsëri më vonë.';
      case 'network-request-failed': return 'Kontrollo lidhjen me internetin.';
      case 'operation-not-allowed': return 'Aktivizo Email/Password te Firebase Authentication.';
      default: return 'Nuk u krye veprimi ($code). Kontrollo konfigurimin e Firebase.';
    }
  }

  void _message(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    if (mounted) {
      setState(() {});
      _message('Dole nga llogaria.');
    }
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon, color: _accountForest),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
  );

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Llogaria ime')),
      body: user != null
          ? Center(child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                const Icon(Icons.account_circle, size: 78, color: _accountForest),
                const SizedBox(height: 12),
                Text(user.displayName ?? 'Përdorues', style: const TextStyle(fontSize: 23, fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                Text(user.email ?? ''),
                const SizedBox(height: 22),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => Navigator.of(context).pop(true),
                    icon: const Icon(Icons.home_outlined),
                    label: const Text('Kthehu te aplikacioni'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _signOut,
                    icon: const Icon(Icons.logout),
                    label: const Text('Dil nga llogaria'),
                  ),
                ),
              ]),
            ))
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
              children: [
                const Icon(Icons.account_circle_outlined, size: 72, color: _accountForest),
                const SizedBox(height: 10),
                const Text('Mirë se vjen!', textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: _accountForest)),
                const SizedBox(height: 6),
                const Text('Krijo llogari ose hyr për të ruajtur vendet e preferuara.',
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
                const SizedBox(height: 24),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: true, label: Text('Krijo llogari'), icon: Icon(Icons.person_add_alt_1)),
                    ButtonSegment(value: false, label: Text('Hyr'), icon: Icon(Icons.login)),
                  ],
                  selected: {_createAccount},
                  onSelectionChanged: (value) => setState(() => _createAccount = value.first),
                ),
                const SizedBox(height: 20),
                if (_createAccount) ...[
                  TextField(controller: _name, textCapitalization: TextCapitalization.words,
                    decoration: _decoration('Emri dhe mbiemri', Icons.person_outline)),
                  const SizedBox(height: 12),
                ],
                TextField(controller: _email, keyboardType: TextInputType.emailAddress,
                  decoration: _decoration('Email', Icons.email_outlined)),
                const SizedBox(height: 12),
                TextField(controller: _password, obscureText: _obscurePassword,
                  decoration: _decoration('Fjalëkalimi', Icons.lock_outline).copyWith(
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
                      icon: Icon(_obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                    ),
                  )),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: _busy ? null : _submit,
                  style: FilledButton.styleFrom(backgroundColor: _accountForest, padding: const EdgeInsets.symmetric(vertical: 15)),
                  child: _busy ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                      : Text(_createAccount ? 'Krijo llogari' : 'Hyr në llogari'),
                ),
              ],
            ),
    );
  }
}
