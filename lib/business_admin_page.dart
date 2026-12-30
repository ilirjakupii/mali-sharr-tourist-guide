import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_text.dart';

const _adminForest = Color(0xFF174C3B);

class BusinessAdminPage extends StatefulWidget {
  const BusinessAdminPage({super.key});

  @override
  State<BusinessAdminPage> createState() => _BusinessAdminPageState();
}

class _BusinessAdminPageState extends State<BusinessAdminPage> {
  bool _checking = true;
  bool _isAdmin = false;

  String _tr(String sq, String en, String mk) => AppText.tr(sq, en, mk);

  @override
  void initState() {
    super.initState();
    _checkAdmin();
  }

  Future<void> _checkAdmin() async {
    final user = FirebaseAuth.instance.currentUser;
    var allowed = false;
    if (user != null) {
      try {
        final token = await user.getIdTokenResult(true);
        allowed = token.claims?['admin'] == true;
      } catch (_) {}
    }
    if (mounted) setState(() { _isAdmin = allowed; _checking = false; });
  }

  Future<void> _setStatus(String id, String status) async {
    try {
      await FirebaseFirestore.instance.collection('reports').doc(id).update({
        'status': status,
        'reviewedAt': FieldValue.serverTimestamp(),
      });
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(_tr('Statusi u ndryshua.', 'Report status updated.', 'Статусот е ажуриран.'))));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_tr('Gabim gjatë ndryshimit', 'Could not update status', 'Грешка при ажурирање')}: $e')));
    }
  }

  Future<void> _openMap(double lat, double lng) async {
    final uri = Uri.parse('https://www.google.com/maps/search/?api=1&query=$lat,$lng');
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  String _date(dynamic value) {
    if (value is Timestamp) {
      final d = value.toDate().toLocal();
      return '${d.day.toString().padLeft(2, '0')}.${d.month.toString().padLeft(2, '0')}.${d.year}  ${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
    }
    return _tr('Në pritje të datës', 'Date pending', 'Се чека датум');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tr('Paneli i administratorit', 'Administrator panel', 'Администраторски панел')),
        actions: [IconButton(tooltip: _tr('Rifresko', 'Refresh', 'Освежи'), onPressed: () => setState(() { _checking = true; _isAdmin = false; _checkAdmin(); }), icon: const Icon(Icons.refresh))],
      ),
      body: _checking
          ? const Center(child: CircularProgressIndicator())
          : !_isAdmin
              ? Center(child: Padding(
                  padding: const EdgeInsets.all(28),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    const Icon(Icons.lock_outline, size: 56, color: Colors.redAccent),
                    const SizedBox(height: 12),
                    Text(_tr('Qasje e ndaluar', 'Access denied', 'Пристапот е одбиен'), style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Text(_tr('Kjo faqe hapet vetëm për llogaritë me rolin administrator të caktuar në Firebase.', 'This page is available only to accounts with the administrator role assigned in Firebase.', 'Оваа страница е достапна само за сметки со администраторска улога поставена во Firebase.'), textAlign: TextAlign.center),
                  ]),
                ))
              : _reports(),
    );
  }

  Widget _reports() {
    final stream = FirebaseFirestore.instance.collection('reports').orderBy('createdAt', descending: true).snapshots();
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Center(child: Padding(padding: const EdgeInsets.all(24), child: Text('${_tr('Nuk mund të lexohen raportet', 'Could not load reports', 'Не може да се вчитаат пријавите')}: ${snapshot.error}')));
        if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        final fresh = docs.where((d) => (d.data()['status'] ?? 'new') == 'new').length;
        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              color: const Color(0xFFE6F0E9),
              child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [
                const Icon(Icons.report_problem_outlined, color: _adminForest, size: 32),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(_tr('Raportimet e vizitorëve', 'Visitor reports', 'Пријави од посетители'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: _adminForest)),
                  Text('${docs.length} ${_tr('raporte gjithsej', 'total reports', 'вкупно пријави')} • $fresh ${_tr('të reja', 'new', 'нови')}', style: const TextStyle(color: _adminForest)),
                ])),
              ])),
            ),
            const SizedBox(height: 12),
            if (docs.isEmpty)
              Padding(padding: const EdgeInsets.all(30), child: Text(_tr('Nuk ka ende raportime.', 'There are no reports yet.', 'Сè уште нема пријави.'), textAlign: TextAlign.center))
            else
              ...docs.map((doc) {
                final data = doc.data();
                final type = (data['type'] ?? _tr('Pa kategori', 'Uncategorized', 'Без категорија')).toString();
                final description = (data['description'] ?? '').toString();
                final status = (data['status'] ?? 'new').toString();
                final lat = (data['latitude'] as num?)?.toDouble();
                final lng = (data['longitude'] as num?)?.toDouble();
                final statusLabel = status == 'resolved'
                    ? _tr('Zgjidhur', 'Resolved', 'Решено')
                    : status == 'reviewed'
                        ? _tr('Në shqyrtim', 'Under review', 'Во разгледување')
                        : _tr('E re', 'New', 'Нова');
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Row(children: [
                      Expanded(child: Text(type, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16))),
                      Chip(label: Text(statusLabel), visualDensity: VisualDensity.compact),
                    ]),
                    Text(_date(data['createdAt']), style: const TextStyle(color: Colors.black54, fontSize: 12)),
                    const SizedBox(height: 8),
                    Text(description),
                    if (lat != null && lng != null) ...[
                      const SizedBox(height: 8),
                      OutlinedButton.icon(onPressed: () => _openMap(lat, lng), icon: const Icon(Icons.map_outlined), label: Text(_tr('Hap lokacionin në hartë', 'Open location in map', 'Отвори локација на мапа'))),
                    ],
                    const Divider(height: 20),
                    Wrap(spacing: 8, runSpacing: 8, children: [
                      OutlinedButton(onPressed: status == 'reviewed' ? null : () => _setStatus(doc.id, 'reviewed'), child: Text(_tr('Në shqyrtim', 'Mark reviewed', 'Во разгледување'))),
                      FilledButton(onPressed: status == 'resolved' ? null : () => _setStatus(doc.id, 'resolved'), child: Text(_tr('U zgjidh', 'Resolve', 'Означи како решено'))),
                      TextButton(onPressed: status == 'new' ? null : () => _setStatus(doc.id, 'new'), child: Text(_tr('Rihap', 'Reopen', 'Повторно отвори'))),
                    ]),
                  ])),
                );
              }),
          ],
        );
      },
    );
  }
}
