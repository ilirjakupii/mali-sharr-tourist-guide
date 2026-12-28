import 'dart:io';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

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
  final _profileName = TextEditingController();
  final _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _profileName.text = FirebaseAuth.instance.currentUser?.displayName ?? '';
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _profileName.dispose();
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
        if (mounted) Navigator.of(context).pop(true);
      } else {
        await auth.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        if (mounted) Navigator.of(context).pop(true);
      }
    } on FirebaseAuthException catch (e) {
      _message(_authError(e.code));
    } catch (_) {
      _message('Ndodhi një gabim. Kontrollo lidhjen dhe konfigurimin e Firebase.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveProfileName() async {
    final user = FirebaseAuth.instance.currentUser;
    final name = _profileName.text.trim();
    if (user == null) return;
    if (name.isEmpty) {
      _message('Shkruaj emrin dhe mbiemrin.');
      return;
    }
    setState(() => _busy = true);
    try {
      await user.updateDisplayName(name);
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'name': name,
        'email': user.email,
      }, SetOptions(merge: true));
      await user.reload();
      if (mounted) {
        setState(() {});
        _message('Emri u ndryshua me sukses.');
      }
    } catch (_) {
      _message('Nuk u ruajt emri. Provo përsëri.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _changeProfilePhoto() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final picked = await _picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 900,
      );
      if (picked == null) return;
      setState(() => _busy = true);
      final file = File(picked.path);
      final ref = FirebaseStorage.instance
          .ref()
          .child('profile_photos')
          .child(user.uid)
          .child('profile.jpg');
      await ref.putFile(file, SettableMetadata(contentType: 'image/jpeg'));
      final photoUrl = await ref.getDownloadURL();
      await user.updatePhotoURL(photoUrl);
      await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
        'photoUrl': photoUrl,
      }, SetOptions(merge: true));
      await user.reload();
      if (mounted) {
        setState(() {});
        _message('Fotografia e profilit u ndryshua.');
      }
    } on FirebaseException catch (e) {
      _message(e.code == 'unauthorized'
          ? 'Firebase Storage nuk lejon ngarkimin. Kontrollo Storage Rules.'
          : 'Fotografia nuk u ngarkua (' + e.code + ').');
    } catch (_) {
      _message('Nuk u ngarkua fotografia. Provo përsëri.');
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
      _profileName.clear();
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

  Widget _profile(User user) {
    final photoUrl = user.photoURL;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Center(
          child: Stack(
            children: [
              CircleAvatar(
                radius: 58,
                backgroundColor: const Color(0xFFE4EEE9),
                backgroundImage: photoUrl != null && photoUrl.isNotEmpty
                    ? NetworkImage(photoUrl)
                    : null,
                child: photoUrl == null || photoUrl.isEmpty
                    ? const Icon(Icons.person, size: 66, color: _accountForest)
                    : null,
              ),
              Positioned(
                right: 0,
                bottom: 0,
                child: Material(
                  color: _accountForest,
                  shape: const CircleBorder(),
                  child: IconButton(
                    tooltip: 'Ndrysho fotografinë',
                    onPressed: _busy ? null : _changeProfilePhoto,
                    icon: const Icon(Icons.camera_alt, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        const Text('Fotografia e profilit', textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 24),
        const Text('Profili im', style: TextStyle(
          fontSize: 23, fontWeight: FontWeight.bold, color: _accountForest)),
        const SizedBox(height: 14),
        TextField(
          controller: _profileName,
          textCapitalization: TextCapitalization.words,
          decoration: _decoration('Emri dhe mbiemri', Icons.person_outline),
        ),
        const SizedBox(height: 12),
        TextField(
          readOnly: true,
          controller: TextEditingController(text: user.email ?? ''),
          decoration: _decoration('Emaili', Icons.email_outlined),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _busy ? null : _saveProfileName,
            icon: const Icon(Icons.save_outlined),
            label: const Text('Ruaj ndryshimet'),
          ),
        ),
        if (_busy) ...[
          const SizedBox(height: 12),
          const Center(child: CircularProgressIndicator()),
        ],
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pop(true),
          icon: const Icon(Icons.home_outlined),
          label: const Text('Kthehu te aplikacioni'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : _signOut,
          icon: const Icon(Icons.logout),
          label: const Text('Dil nga llogaria'),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Llogaria ime')),
      body: user != null
          ? _profile(user)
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
