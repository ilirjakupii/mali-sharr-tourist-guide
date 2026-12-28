import 'package:flutter/material.dart';

const _adminForest = Color(0xFF174C3B);

/// Admin dashboard layout preview.
/// Do not expose business/payment data here until server-side authentication
/// and role-based authorization have been configured.
class BusinessAdminPage extends StatelessWidget {
  const BusinessAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Administrimi – Mali Sharr')),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: const Color(0xFFE4EFE7),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                Icon(Icons.admin_panel_settings_outlined, color: _adminForest, size: 34),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Paneli i administrimit',
                    style: TextStyle(
                      color: _adminForest,
                      fontSize: 21,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Pamje paraprake',
            style: TextStyle(color: _adminForest, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Këto seksione do të shfaqin të dhënat reale pasi të lidhet databaza '
            'dhe të aktivizohet hyrja e sigurt për administratorin.',
            style: TextStyle(color: Colors.black54, height: 1.45),
          ),
          const SizedBox(height: 18),
          const Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _MetricPreview(icon: Icons.store_outlined, label: 'Biznese', value: '—'),
              _MetricPreview(icon: Icons.campaign_outlined, label: 'Reklama aktive', value: '—'),
              _MetricPreview(icon: Icons.autorenew, label: 'Abonime', value: '—'),
              _MetricPreview(icon: Icons.euro_outlined, label: 'Të ardhura', value: '—'),
            ],
          ),
          const SizedBox(height: 22),
          _section(
            icon: Icons.business_outlined,
            title: 'Bizneset',
            description: 'Profili, kategoria, kontakti dhe statusi i miratimit.',
          ),
          _section(
            icon: Icons.receipt_long_outlined,
            title: 'Pagesat',
            description: 'Pagesat njëherëshe, data dhe historiku i transaksioneve.',
          ),
          _section(
            icon: Icons.subscriptions_outlined,
            title: 'Abonimet',
            description: 'Abonimet mujore, rinovimet dhe anulimet.',
          ),
          _section(
            icon: Icons.calendar_month_outlined,
            title: 'Skadimi i reklamave',
            description: 'Data e fillimit dhe përfundimit; çaktivizimi pas skadimit.',
          ),
          _section(
            icon: Icons.bar_chart_outlined,
            title: 'Të ardhurat',
            description: 'Përmbledhje mujore dhe totale e të ardhurave.',
          ),
          const SizedBox(height: 12),
          const Text(
            'Siguria: paneli nuk duhet të përdoret për administrim real derisa '
            'të vendoset autentikimi dhe autorizimi në server. Nuk shfaqen ose '
            'ruhen ende pagesa reale.',
            style: TextStyle(fontSize: 12, color: Colors.black54, height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _section({
    required IconData icon,
    required String title,
    required String description,
  }) =>
      Card(
        color: Colors.white,
        elevation: 0,
        margin: const EdgeInsets.only(bottom: 9),
        child: ListTile(
          leading: Icon(icon, color: _adminForest),
          title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
          subtitle: Text(description),
          trailing: const Icon(Icons.lock_outline, color: Colors.black38),
        ),
      );
}

class _MetricPreview extends StatelessWidget {
  const _MetricPreview({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: 155,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(color: const Color(0xFFE7EAE4)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: _adminForest),
              const SizedBox(height: 10),
              Text(value, style: const TextStyle(fontSize: 23, fontWeight: FontWeight.w900)),
              Text(label, style: const TextStyle(color: Colors.black54, fontSize: 12)),
            ],
          ),
        ),
      );
}
