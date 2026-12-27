import 'package:flutter/material.dart';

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
  final _businessName = TextEditingController();
  final _contact = TextEditingController();

  @override
  void dispose() {
    _businessName.dispose();
    _contact.dispose();
    super.dispose();
  }

  void _showDemoNotice() {
    if (_businessName.text.trim().isEmpty || _contact.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Plotëso emrin e biznesit dhe kontaktin.')),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Faza e parë e reklamimit'),
        content: const Text(
          'Kërkesa u përgatit në demonstrim. Pagesat online, aktivizimi automatik '
          'dhe abonimet mujore do të lidhen pasi të konfigurohet sistemi i pagesave.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Në rregull'),
          ),
        ],
      ),
    );
  }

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
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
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
                  'Promovo shërbimet e tua para vizitorëve të zonës.',
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          const Text(
            'Zgjidh mënyrën e reklamimit',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: _forest),
          ),
          const SizedBox(height: 12),
          _planCard(
            value: 'one_time',
            title: 'Pagesë njëherëshe',
            subtitle: 'Paguaj një herë për periudhën e zgjedhur.',
            icon: Icons.calendar_month_outlined,
          ),
          if (_paymentType == 'one_time') ...[
            const SizedBox(height: 10),
            const Text('Kohëzgjatja e reklamës', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final days in [30, 90, 180])
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(right: 7),
                      child: ChoiceChip(
                        label: Text('$days ditë'),
                        selected: _days == days,
                        onSelected: (_) => setState(() => _days = days),
                        selectedColor: const Color(0xFFDDEBE2),
                        labelStyle: TextStyle(
                          color: _days == days ? _forest : Colors.black87,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const Padding(
              padding: EdgeInsets.only(top: 5, bottom: 14),
              child: Text(
                'Reklama përfundon automatikisht në fund të periudhës. '
                'Pronari mund ta rinovojë kur të dëshirojë.',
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
                'Abonimi vazhdon çdo muaj derisa të anulohet. '
                'Pas anulimit, reklama mbetet aktive deri në fund të periudhës së paguar.',
                style: TextStyle(color: Colors.black54, height: 1.4, fontSize: 13),
              ),
            ),
          const SizedBox(height: 12),
          const Text(
            'Të dhënat e biznesit',
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: _forest),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _businessName,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              labelText: 'Emri i biznesit',
              prefixIcon: const Icon(Icons.store_outlined),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _contact,
            keyboardType: TextInputType.phone,
            decoration: InputDecoration(
              labelText: 'Telefoni ose emaili i kontaktit',
              prefixIcon: const Icon(Icons.contact_phone_outlined),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _showDemoNotice,
            style: FilledButton.styleFrom(
              backgroundColor: _forest,
              padding: const EdgeInsets.symmetric(vertical: 15),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            ),
            icon: const Icon(Icons.campaign_outlined),
            label: const Text('Paraqit interesimin'),
          ),
          const SizedBox(height: 10),
          const Text(
            'Shënim: kjo është ndërfaqja fillestare. Pagesat reale dhe rinovimi automatik '
            'nuk janë aktivizuar ende.',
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
