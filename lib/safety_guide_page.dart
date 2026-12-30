import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:geolocator/geolocator.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_text.dart';

class SafetyGuidePage extends StatefulWidget {
  const SafetyGuidePage({super.key});
  @override
  State<SafetyGuidePage> createState() => _SafetyGuidePageState();
}

class _SafetyGuidePageState extends State<SafetyGuidePage> {
  final _description = TextEditingController();
  String _type = 'Shteg i bllokuar';
  bool _sending = false;

  String _tr(String sq, String en, String mk) => AppText.tr(sq, en, mk);

  Future<Position> _getPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw Exception(_tr('Aktivizo GPS-in.', 'Please enable location services.', 'Овозможете локација.'));
    }
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
    if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
      throw Exception(_tr('Lejo qasjen në lokacion.', 'Allow location permission.', 'Дозволете пристап до локација.'));
    }
    return Geolocator.getCurrentPosition();
  }

  Future<void> _sendReport() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_tr('Duhet të hysh në llogari për të raportuar.', 'Sign in to submit a report.', 'Најавете се за да испратите пријава.'))));
      return;
    }
    if (_description.text.trim().length < 8) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_tr('Shkruaj një përshkrim më të plotë.', 'Please enter a longer description.', 'Внесете подетален опис.'))));
      return;
    }
    setState(() => _sending = true);
    try {
      final position = await _getPosition();
      await FirebaseFirestore.instance.collection('reports').add({
        'uid': user.uid,
        'type': _type,
        'description': _description.text.trim(),
        'latitude': position.latitude,
        'longitude': position.longitude,
        'status': 'new',
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      _description.clear();
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_tr('Raporti u dërgua. Faleminderit!', 'Report submitted. Thank you!', 'Пријавата е испратена. Ви благодариме!'))));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_tr('Nuk u dërgua raporti', 'Could not submit report', 'Пријавата не беше испратена')}: $e')));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  Future<void> _sos() async {
    final action = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(_tr('Ndihmë emergjente', 'Emergency help', 'Итна помош')),
        content: Text(_tr('Zgjidh një veprim. Thirr 112 vetëm në rast emergjence reale.', 'Choose an action. Call 112 only in a real emergency.', 'Изберете дејство. Повикајте 112 само при вистинска итност.')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(_tr('Anulo', 'Cancel', 'Откажи'))),
          TextButton(onPressed: () => Navigator.pop(ctx, 'sms'), child: Text(_tr('Dërgo lokacion', 'Share location', 'Испрати локација'))),
          FilledButton(onPressed: () => Navigator.pop(ctx, 'call'), child: Text(_tr('Telefono 112', 'Call 112', 'Повикај 112'))),
        ],
      ),
    );
    if (action == null) return;
    try {
      if (action == 'sms') {
        final position = await _getPosition();
        final coords = '${position.latitude.toStringAsFixed(6)}, ${position.longitude.toStringAsFixed(6)}';
        final sms = Uri(scheme: 'sms', queryParameters: {'body': _tr('Kam nevojë për ndihmë. Lokacioni im: ', 'I need help. My location: ', 'Ми треба помош. Мојата локација: ') + coords});
        await launchUrl(sms);
      } else {
        await launchUrl(Uri(scheme: 'tel', path: '112'));
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_tr('Veprimi nuk u krye', 'Action could not be completed', 'Дејството не може да се изврши')}: $e')));
    }
  }

  Widget _destination(String title, String subtitle, String difficulty, String elevation) => Card(
    child: ListTile(
      leading: const Icon(Icons.landscape_outlined),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text('$subtitle\n$difficulty • $elevation'),
      isThreeLine: true,
    ),
  );

  @override
  void dispose() {
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text(_tr('Siguria dhe udhëzuesi', 'Safety & guide', 'Безбедност и водич'))),
    body: ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          color: Theme.of(context).colorScheme.errorContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Icon(Icons.sos, size: 38),
              Text(_tr('Ndihmë emergjente', 'Emergency help', 'Итна помош'), style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(_tr('Hap SMS me koordinatat e tua dhe telefonuesin 112. Kontrollo gjithmonë nëse mesazhi u dërgua.', 'Opens an SMS draft with your coordinates and the 112 dialer. Always check whether the message was sent.', 'Отвора SMS нацрт со координати и повикувач за 112. Проверете дали пораката е испратена.')),
              const SizedBox(height: 10),
              FilledButton.icon(onPressed: _sos, icon: const Icon(Icons.phone), label: Text(_tr('SOS – 112', 'SOS – 112', 'SOS – 112'))),
            ]),
          ),
        ),
        const SizedBox(height: 18),
        Text(_tr('Raporto një problem', 'Report a problem', 'Пријави проблем'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        DropdownButtonFormField<String>(
          value: _type,
          decoration: InputDecoration(labelText: _tr('Lloji i raportit', 'Report type', 'Вид на пријава')),
          items: [
            'Shteg i bllokuar', 'Ndotje / mbeturina', 'Rrugë e dëmtuar', 'Rrezik / emergjencë', 'Tjetër'
          ].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(),
          onChanged: (v) { if (v != null) setState(() => _type = v); },
        ),
        const SizedBox(height: 8),
        TextField(controller: _description, maxLines: 4, decoration: InputDecoration(
          labelText: _tr('Përshkruaj problemin', 'Describe the problem', 'Опишете го проблемот'),
          border: const OutlineInputBorder(),
        )),
        const SizedBox(height: 10),
        FilledButton.icon(onPressed: _sending ? null : _sendReport, icon: const Icon(Icons.send), label: Text(_sending ? _tr('Duke dërguar...', 'Sending...', 'Се испраќа...') : _tr('Dërgo raportin me lokacion', 'Send report with location', 'Испрати пријава со локација'))),
        const SizedBox(height: 8),
        Text(_tr('Raportimi kërkon llogari dhe internet. Për momentin dërgohet përshkrimi dhe lokacioni GPS; fotografitë do të shtohen në fazën pasuese.', 'Reports require an account and internet. Text and GPS location are submitted; photo attachments will be added in a later step.', 'Пријавувањето бара сметка и интернет. Се испраќаат опис и GPS локација; фотографии ќе се додадат подоцна.'), style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(height: 22),
        Text(_tr('Udhëzues për destinacionet', 'Destination guide', 'Водич за дестинации'), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        _destination('Liqeni i Bardhë', _tr('Liqen malor në zonën e Malit Sharr.', 'Mountain lake in the Mali Sharr area.', 'Планинско езеро во областа на Мали Шар.'), _tr('Vështirësia: kontrollo kushtet lokale', 'Difficulty: check local conditions', 'Тежина: проверете ги локалните услови'), '≈ 1,800 m'),
        _destination('Liqeni i Zi', _tr('Liqen akullnajor në lartësi të madhe.', 'High-altitude glacial lake.', 'Високопланинско глацијално езеро.'), _tr('Vështirë – terren malor', 'Hard – mountain terrain', 'Тешко – планински терен'), '≈ 2,122 m'),
        _destination('Rudoka e Madhe', _tr('Majë e lartë në masivin e Malit Sharr.', 'High summit in the Sharr range.', 'Висок врв во масивот на Шар Планина.'), _tr('Vështirë – kërkon përgatitje', 'Hard – preparation required', 'Тешко – потребна подготовка'), '2,658 m'),
        _destination('Maja e Titos', _tr('Majë panoramike e Malit Sharr.', 'Panoramic summit in the Sharr Mountains.', 'Панорамски врв на Шар Планина.'), _tr('Vështirë – kërkon përgatitje', 'Hard – preparation required', 'Тешко – потребна подготовка'), '2,748 m'),
        const SizedBox(height: 12),
        Text(_tr('Këshillë: kontrollo motin, pajisjet dhe gjendjen e shtigjeve para nisjes. Kohët dhe vështirësitë nuk janë ende të verifikuara në terren.', 'Tip: check weather, equipment and trail conditions before departure. Times and difficulty ratings have not yet been field-verified.', 'Совет: проверете го времето, опремата и состојбата на патеките пред поаѓање. Времињата и тежината сè уште не се проверени на терен.'), style: const TextStyle(fontSize: 12, color: Colors.grey)),
      ],
    ),
  );
}
