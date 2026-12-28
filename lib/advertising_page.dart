import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const _forest = Color(0xFF174C3B);
const _leaf = Color(0xFF3F8064);

class AdvertisingPage extends StatefulWidget {
  const AdvertisingPage({super.key});

  @override
  State<AdvertisingPage> createState() => _AdvertisingPageState();
}

class _AdvertisingPageState extends State<AdvertisingPage> {
  String _paymentType = 'one_time';
  int _days = 30;
  String _category = 'Restorant / Kafene';

  final _name = TextEditingController();
  final _description = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _website = TextEditingController();
  final _social = TextEditingController();
  final _photoUrl = TextEditingController();

  @override
  void dispose() {
    for (final controller in [
      _name, _description, _phone, _email, _address,
      _website, _social, _photoUrl,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submitInterest() async {
    if (_name.text.trim().isEmpty ||
        _phone.text.trim().isEmpty ||
        _description.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Plotëso emrin, përshkrimin dhe telefonin e biznesit.')),
      );
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Së pari krijo llogari ose hyr në llogari.')),
      );
      return;
    }
    try {
      await FirebaseFirestore.instance.collection('businesses').add({
        'ownerId': user.uid,
        'businessName': _name.text.trim(),
        'category': _category,
        'description': _description.text.trim(),
        'phone': _phone.text.trim(),
        'email': _email.text.trim(),
        'address': _address.text.trim(),
        'website': _website.text.trim(),
        'social': _social.text.trim(),
        'photoUrl': _photoUrl.text.trim(),
        'paymentPlan': _paymentType,
        'durationDays': _paymentType == 'monthly' ? null : _days,
        'status': 'pending',
        'paymentStatus': 'unpaid',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Kërkesa u dërgua'),
          content: const Text(
            'Profili i biznesit u ruajt dhe pret shqyrtimin nga administratori. '
            'Reklama nuk do të publikohet derisa të miratohet dhe të konfirmohet pagesa. '
            'Pagesa online nuk është aktivizuar ende.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Mbyll')),
          ],
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.code == 'permission-denied'
            ? 'Nuk ke leje për këtë veprim. Kontrollo Firestore Rules.'
            : 'Gabim gjatë ruajtjes: ${e.code}')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Nuk u ruajt kërkesa. Provo përsëri.')),
      );
    }
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      );

  Widget _field(
    TextEditingController controller,
    String label,
    IconData icon, {
    int lines = 1,
    TextInputType keyboard = TextInputType.text,
  }) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: TextField(
          controller: controller,
          maxLines: lines,
          keyboardType: keyboard,
          decoration: _decoration(label, icon),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reklamo biznesin tënd')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(
                colors: [_forest, Color(0xFF397A61)],
              ),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.storefront_outlined, color: Colors.white, size: 34),
                SizedBox(height: 12),
                Text(
                  'Bëje biznesin tënd të duket në Mali Sharr',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  'Krijo profilin e biznesit dhe zgjidh mënyrën e reklamimit.',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            '1. Të dhënat e biznesit',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: _forest),
          ),
          const SizedBox(height: 12),
          _field(_name, 'Emri i biznesit *', Icons.store_outlined),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DropdownButtonFormField<String>(
              value: _category,
              decoration: _decoration('Kategoria', Icons.category_outlined),
              items: const [
                'Restorant / Kafene',
                'Akomodim',
                'Dyqan / Zeje',
                'Transport',
                'Aktivitete turistike',
                'Tjetër',
              ].map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
          ),
          _field(_description, 'Përshkrimi i biznesit *', Icons.description_outlined, lines: 3),
          _field(_phone, 'Telefoni i kontaktit *', Icons.phone_outlined, keyboard: TextInputType.phone),
          _field(_email, 'Email', Icons.email_outlined, keyboard: TextInputType.emailAddress),
          _field(_address, 'Adresa / Lokacioni', Icons.location_on_outlined),
          _field(_website, 'Uebfaqja (opsionale)', Icons.language),
          _field(_social, 'Facebook / Instagram', Icons.share_outlined),
          _field(_photoUrl, 'Lidhja e fotos ose logos (opsionale)', Icons.image_outlined),
          const SizedBox(height: 10),
          const Text(
            '2. Zgjidh mënyrën e reklamimit',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: _forest),
          ),
          const SizedBox(height: 12),
          _planCard(
            value: 'one_time',
            title: 'Pagesë njëherëshe',
            subtitle: '30, 90 ose 180 ditë. Pagesë vetëm një herë.',
            icon: Icons.calendar_month_outlined,
          ),
          if (_paymentType == 'one_time') ...[
            const SizedBox(height: 10),
            const Text('Kohëzgjatja e reklamës', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final days in [30, 90, 180])
                  ChoiceChip(
                    label: Text('$days ditë'),
                    selected: _days == days,
                    onSelected: (_) => setState(() => _days = days),
                  ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(top: 8, bottom: 14),
              child: Text(
                'Reklama çaktivizohet kur përfundon periudha. Pronari mund ta rinovojë.',
                style: TextStyle(color: Colors.black54, height: 1.4, fontSize: 13),
              ),
            ),
          ],
          _planCard(
            value: 'monthly',
            title: 'Abonim mujor',
            subtitle: 'Pagesë mujore me rinovim automatik.',
            icon: Icons.autorenew,
          ),
          if (_paymentType == 'monthly')
            const Padding(
              padding: EdgeInsets.only(top: 10, bottom: 14),
              child: Text(
                'Vazhdon çdo muaj derisa të anulohet. Reklama mbetet aktive deri në fund të periudhës së paguar.',
                style: TextStyle(color: Colors.black54, height: 1.4, fontSize: 13),
              ),
            ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _submitInterest,
            style: FilledButton.styleFrom(
              backgroundColor: _forest,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.campaign_outlined),
            label: const Text('Përgatit kërkesën për reklamim'),
          ),
          const SizedBox(height: 12),
          const Text(
            'Shënim: ky formular është prototip. Ruajtja e profileve, ngarkimi i fotove, '
            'pagesat reale dhe abonimet kërkojnë lidhjen e databazës dhe sistemit të pagesave.',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.black54, fontSize: 12, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _planCard({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final selected = _paymentType == value;
    return InkWell(
      onTap: () => setState(() => _paymentType = value),
      borderRadius: BorderRadius.circular(17),
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: selected ? _leaf : const Color(0xFFE4E9E3),
            width: selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(icon, color: _leaf, size: 27),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15)),
                  const SizedBox(height: 4),
                  Text(subtitle, style: const TextStyle(color: Colors.black54, fontSize: 12)),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? _leaf : Colors.black38,
            ),
          ],
        ),
      ),
    );
  }
}
