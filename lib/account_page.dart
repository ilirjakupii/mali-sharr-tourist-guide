import 'package:flutter/material.dart';

const _accountForest = Color(0xFF174C3B);

class AccountPage extends StatefulWidget {
  const AccountPage({super.key});

  @override
  State<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends State<AccountPage> {
  bool _createAccount = true;
  bool _obscurePassword = true;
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

  void _submit() {
    if (_email.text.trim().isEmpty || _password.text.isEmpty ||
        (_createAccount && _name.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Plotëso të gjitha fushat e kërkuara.')),
      );
      return;
    }
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Funksioni në përgatitje'),
        content: const Text(
          'Formulari është gati, por krijimi i llogarisë dhe hyrja nuk janë aktivizuar ende. '
          'Duhet të lidhet autentikimi i sigurt me databazën që llogaria të ruhet dhe të funksionojë.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Në rregull')),
        ],
      ),
    );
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
    return Scaffold(
      appBar: AppBar(title: const Text('Llogaria ime')),
      body: ListView(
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
            onPressed: _submit,
            style: FilledButton.styleFrom(backgroundColor: _accountForest, padding: const EdgeInsets.symmetric(vertical: 15)),
            child: Text(_createAccount ? 'Krijo llogari' : 'Hyr në llogari'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Për momentin kjo është vetëm pamje paraprake. Llogaritë, fjalëkalimet dhe hyrja reale '
            'nuk ruhen derisa të integrohet autentikimi i sigurt.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }
}
