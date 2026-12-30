import 'dart:io';
import 'package:flutter/material.dart';
import 'app_text.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'business_admin_page.dart';

const _accountForest = Color(0xFF174C3B);

class AccountPage extends StatefulWidget {
  final VoidCallback? onBackToHome;
  const AccountPage({super.key, this.onBackToHome});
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
          ? AppText.tr("Plotëso emrin, emailin dhe një fjalëkalim me së paku 6 karaktere.", "Enter your name, email and a password of at least 6 characters.", "Внесете име, е-пошта и лозинка од најмалку 6 знаци.")
          : AppText.tr("Shkruaj emailin dhe fjalëkalimin (minimumi 6 karaktere).", "Enter your email and password (at least 6 characters).", "Внесете е-пошта и лозинка (најмалку 6 знаци)."));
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
        if (mounted) _returnToHome();
      } else {
        await auth.signInWithEmailAndPassword(
          email: _email.text.trim(),
          password: _password.text,
        );
        if (mounted) _returnToHome();
      }
    } on FirebaseAuthException catch (e) {
      _message(_authError(e.code));
    } catch (_) {
      _message(AppText.tr("Ndodhi një gabim. Kontrollo lidhjen dhe konfigurimin e Firebase.", "An error occurred. Check your connection and Firebase configuration.", "Настана грешка. Проверете ја врската и конфигурацијата на Firebase."));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _saveProfileName() async {
    final user = FirebaseAuth.instance.currentUser;
    final name = _profileName.text.trim();
    if (user == null) return;
    if (name.isEmpty) {
      _message(AppText.tr("Shkruaj emrin dhe mbiemrin.", "Enter your full name.", "Внесете име и презиме."));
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
        _message(AppText.tr("Emri u ndryshua me sukses.", "Name updated successfully.", "Името е успешно променето."));
      }
    } catch (_) {
      _message(AppText.tr("Nuk u ruajt emri. Provo përsëri.", "Name could not be saved. Try again.", "Името не беше зачувано. Обидете се повторно."));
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
        _message(AppText.tr("Fotografia e profilit u ndryshua.", "Profile photo updated.", "Профилната фотографија е променета."));
      }
    } on FirebaseException catch (e) {
      _message(e.code == 'unauthorized'
          ? AppText.tr("Firebase Storage nuk lejon ngarkimin. Kontrollo Storage Rules.", "Firebase Storage does not allow uploads. Check Storage Rules.", "Firebase Storage не дозволува прикачување. Проверете ги Storage Rules.")
          : AppText.tr("Fotografia nuk u ngarkua (", "Photo upload failed (", "Фотографијата не се прикачи (") + e.code + ').');
    } catch (_) {
      _message(AppText.tr("Nuk u ngarkua fotografia. Provo përsëri.", "Photo could not be uploaded. Try again.", "Фотографијата не беше прикачена. Обидете се повторно."));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _authError(String code) {
    switch (code) {
      case 'email-already-in-use': return AppText.tr("Ky email është regjistruar tashmë.", "This email is already registered.", "Оваа е-пошта веќе е регистрирана.");
      case 'invalid-email': return AppText.tr("Adresa e emailit nuk është e vlefshme.", "The email address is invalid.", "Адресата на е-пошта не е валидна.");
      case 'weak-password': return AppText.tr("Fjalëkalimi është tepër i dobët.", "The password is too weak.", "Лозинката е премногу слаба.");
      case 'user-not-found':
      case 'wrong-password':
      case 'invalid-credential': return AppText.tr("Emaili ose fjalëkalimi nuk është i saktë.", "Email or password is incorrect.", "Е-поштата или лозинката не се точни.");
      case 'too-many-requests': return AppText.tr("Shumë tentativa. Provo përsëri më vonë.", "Too many attempts. Try again later.", "Премногу обиди. Обидете се подоцна.");
      case 'network-request-failed': return AppText.tr("Kontrollo lidhjen me internetin.", "Check your internet connection.", "Проверете ја интернет-врската.");
      case 'operation-not-allowed': return AppText.tr("Aktivizo Email/Password te Firebase Authentication.", "Enable Email/Password in Firebase Authentication.", "Овозможете Email/Password во Firebase Authentication.");
      default: return AppText.tr("Nuk u krye veprimi ($code). Kontrollo konfigurimin e Firebase.", "Action failed ($code). Check Firebase configuration.", "Дејството не успеа ($code). Проверете ја конфигурацијата на Firebase.");
    }
  }

  void _returnToHome() {
    if (widget.onBackToHome != null) {
      widget.onBackToHome!();
    } else if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop(true);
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
      _message(AppText.tr("Dole nga llogaria.", "You have signed out.", "Се одјавивте."));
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
                    tooltip: AppText.tr("Ndrysho fotografinë", "Change photo", "Промени фотографија"),
                    onPressed: _busy ? null : _changeProfilePhoto,
                    icon: const Icon(Icons.camera_alt, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Text(AppText.tr("Fotografia e profilit", "Profile photo", "Профилна фотографија"), textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54)),
        const SizedBox(height: 24),
        Text(AppText.tr("Profili im", "My profile", "Мој профил"), style: TextStyle(
          fontSize: 23, fontWeight: FontWeight.bold, color: _accountForest)),
        const SizedBox(height: 14),
        TextField(
          controller: _profileName,
          textCapitalization: TextCapitalization.words,
          decoration: _decoration(AppText.tr("Emri dhe mbiemri", "Full name", "Име и презиме"), Icons.person_outline),
        ),
        const SizedBox(height: 12),
        TextField(
          readOnly: true,
          controller: TextEditingController(text: user.email ?? ''),
          decoration: _decoration(AppText.tr("Emaili", "Email", "Е-пошта"), Icons.email_outlined),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: _busy ? null : _saveProfileName,
            icon: const Icon(Icons.save_outlined),
            label: Text(AppText.tr("Ruaj ndryshimet", "Save changes", "Зачувај промени")),
          ),
        ),
        if (_busy) ...[
          const SizedBox(height: 12),
          const Center(child: CircularProgressIndicator()),
        ],
        FutureBuilder<IdTokenResult>(
          future: user.getIdTokenResult(true),
          builder: (context, snapshot) {
            if (snapshot.data?.claims?['admin'] != true) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: FilledButton.icon(
                onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const BusinessAdminPage())),
                icon: const Icon(Icons.admin_panel_settings_outlined),
                label: Text(AppText.tr("Hap panelin e administratorit", "Open administrator panel", "Отвори администраторски панел")),
              ),
            );
          },
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: _returnToHome,
          icon: const Icon(Icons.home_outlined),
          label: Text(AppText.tr("Kthehu te aplikacioni", "Back to app", "Назад кон апликацијата")),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : _signOut,
          icon: const Icon(Icons.logout),
          label: Text(AppText.tr("Dil nga llogaria", "Sign out", "Одјави се")),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    return Scaffold(
      appBar: AppBar(title: Text(AppText.tr("Llogaria ime", "My account", "Моја сметка"))),
      body: user != null
          ? _profile(user)
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 30),
              children: [
                const Icon(Icons.account_circle_outlined, size: 72, color: _accountForest),
                const SizedBox(height: 10),
                Text(AppText.tr("Mirë se vjen!", "Welcome!", "Добредојдовте!"), textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 25, fontWeight: FontWeight.w900, color: _accountForest)),
                const SizedBox(height: 6),
                Text(AppText.tr("Krijo llogari ose hyr për të ruajtur vendet e preferuara.", "Create an account or sign in to save your favourite places.", "Креирајте сметка или најавете се за да ги зачувате омилените места."),
                  textAlign: TextAlign.center, style: TextStyle(color: Colors.black54)),
                const SizedBox(height: 24),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: true, label: Text(AppText.tr("Krijo llogari", "Create account", "Креирај сметка")), icon: Icon(Icons.person_add_alt_1)),
                    ButtonSegment(value: false, label: Text(AppText.tr("Hyr", "Sign in", "Најави се")), icon: Icon(Icons.login)),
                  ],
                  selected: {_createAccount},
                  onSelectionChanged: (value) => setState(() => _createAccount = value.first),
                ),
                const SizedBox(height: 20),
                if (_createAccount) ...[
                  TextField(controller: _name, textCapitalization: TextCapitalization.words,
                    decoration: _decoration(AppText.tr("Emri dhe mbiemri", "Full name", "Име и презиме"), Icons.person_outline)),
                  const SizedBox(height: 12),
                ],
                TextField(controller: _email, keyboardType: TextInputType.emailAddress,
                  decoration: _decoration(AppText.tr("Email", "Email", "Е-пошта"), Icons.email_outlined)),
                const SizedBox(height: 12),
                TextField(controller: _password, obscureText: _obscurePassword,
                  decoration: _decoration(AppText.tr("Fjalëkalimi", "Password", "Лозинка"), Icons.lock_outline).copyWith(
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
                      : Text(_createAccount ? AppText.tr("Krijo llogari", "Create account", "Креирај сметка") : AppText.tr("Hyr në llogari", "Sign in", "Најави се")),
                ),
              ],
            ),
    );
  }
}
