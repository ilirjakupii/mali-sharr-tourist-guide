import 'package:flutter/material.dart';
import 'app_text.dart';

const _adminForest = Color(0xFF174C3B);

/// Admin dashboard layout preview.
/// Do not expose business/payment data here until server-side authentication
/// and role-based authorization have been configured.
class BusinessAdminPage extends StatelessWidget {
  const BusinessAdminPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppText.tr("Administrimi – Mali Sharr", "Administration – Mali Sharr", "Администрација – Мали Шар"))),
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
                    AppText.tr("Paneli i administrimit", "Administration panel", "Административен панел"),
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
          Text(
            AppText.tr("Pamje paraprake", "Preview", "Преглед"),
            style: TextStyle(color: _adminForest, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            AppText.tr("Këto seksione do të shfaqin të dhënat reale pasi të lidhet databaza dhe të aktivizohet hyrja e sigurt për administratorin.", "These sections will show real data once the database is connected and secure administrator sign-in is enabled.", "Овие делови ќе прикажуваат вистински податоци откако ќе се поврзе базата и ќе се овозможи безбедна најава за администраторот."),
            style: TextStyle(color: Colors.black54, height: 1.45),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _MetricPreview(icon: Icons.store_outlined, label: AppText.tr("Biznese", "Businesses", "Бизниси"), value: '—'),
              _MetricPreview(icon: Icons.campaign_outlined, label: AppText.tr("Reklama aktive", "Active ads", "Активни реклами"), value: '—'),
              _MetricPreview(icon: Icons.autorenew, label: AppText.tr("Abonime", "Subscriptions", "Претплати"), value: '—'),
              _MetricPreview(icon: Icons.euro_outlined, label: AppText.tr("Të ardhura", "Revenue", "Приходи"), value: '—'),
            ],
          ),
          const SizedBox(height: 22),
          _section(
            icon: Icons.business_outlined,
            title: AppText.tr("Bizneset", "Businesses", "Бизниси"),
            description: AppText.tr("Profili, kategoria, kontakti dhe statusi i miratimit.", "Profile, category, contact and approval status.", "Профил, категорија, контакт и статус на одобрување."),
          ),
          _section(
            icon: Icons.receipt_long_outlined,
            title: AppText.tr("Pagesat", "Payments", "Плаќања"),
            description: AppText.tr("Pagesat njëherëshe, data dhe historiku i transaksioneve.", "One-time payments, dates and transaction history.", "Еднократни плаќања, датуми и историја на трансакции."),
          ),
          _section(
            icon: Icons.subscriptions_outlined,
            title: AppText.tr("Abonimet", "Subscriptions", "Претплати"),
            description: AppText.tr("Abonimet mujore, rinovimet dhe anulimet.", "Monthly subscriptions, renewals and cancellations.", "Месечни претплати, обновувања и откажувања."),
          ),
          _section(
            icon: Icons.calendar_month_outlined,
            title: AppText.tr("Skadimi i reklamave", "Ad expiry", "Истекување на рекламите"),
            description: AppText.tr("Data e fillimit dhe përfundimit; çaktivizimi pas skadimit.", "Start and end dates; deactivation after expiry.", "Датум на почеток и крај; деактивирање по истекот."),
          ),
          _section(
            icon: Icons.bar_chart_outlined,
            title: AppText.tr("Të ardhurat", "Revenue", "Приходи"),
            description: AppText.tr("Përmbledhje mujore dhe totale e të ardhurave.", "Monthly and total revenue summary.", "Месечен и вкупен преглед на приходите."),
          ),
          const SizedBox(height: 12),
          Text(
            AppText.tr("Siguria: paneli nuk duhet të përdoret për administrim real derisa të vendoset autentikimi dhe autorizimi në server. Nuk shfaqen ose ruhen ende pagesa reale.", "Security: this panel must not be used for real administration until server-side authentication and authorization are configured. No real payments are displayed or stored yet.", "Безбедност: овој панел не смее да се користи за вистинско администрирање додека не се постават автентикација и овластување на серверот. Сè уште не се прикажуваат или чуваат вистински плаќања."),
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
