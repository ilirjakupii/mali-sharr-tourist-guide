import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'app_text.dart';

const _forest = Color(0xFF174C3B);
const _leaf = Color(0xFF3F8064);

class AdvertisingPage extends StatefulWidget {
  const AdvertisingPage({super.key});

  @override
  State<AdvertisingPage> createState() => _AdvertisingPageState();
}

class _AdvertisingPageState extends State<AdvertisingPage> {
  String _category = AppText.tr("Restorant / Kafene", "Restaurant / Cafe", "Ресторан / Кафуле");
  bool _saving = false;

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
    for (final controller in [_name, _description, _phone, _email, _address, _website, _social, _photoUrl]) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<void> _submitBusiness() async {
    if (_saving) return;
    if (_name.text.trim().isEmpty || _phone.text.trim().isEmpty || _description.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppText.tr(
        "Plotëso emrin, përshkrimin dhe telefonin e biznesit.",
        "Enter the business name, description and phone number.",
        "Внесете име, опис и телефонски број на бизнисот.",
      ))));
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppText.tr(
        "Së pari krijo llogari ose hyr në llogari.",
        "Create an account or sign in first.",
        "Прво креирајте сметка или најавете се.",
      ))));
      return;
    }

    setState(() => _saving = true);
    try {
      final now = DateTime.now();
      final trialEndsAt = Timestamp.fromDate(now.add(const Duration(days: 2)));
      final businessRef = FirebaseFirestore.instance.collection('businesses').doc();
      final publicRef = FirebaseFirestore.instance.collection('public_business_listings').doc(businessRef.id);

      final privateData = <String, dynamic>{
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
        'paymentPlan': 'free_trial',
        'durationDays': 2,
        'status': 'active',
        'paymentStatus': 'not_required',
        'trialStartedAt': FieldValue.serverTimestamp(),
        'trialEndsAt': trialEndsAt,
        'createdAt': FieldValue.serverTimestamp(),
      };

      // Public listing contains only business information intended for visitors.
      final publicData = <String, dynamic>{
        'businessName': _name.text.trim(),
        'category': _category,
        'description': _description.text.trim(),
        'phone': _phone.text.trim(),
        'address': _address.text.trim(),
        'website': _website.text.trim(),
        'social': _social.text.trim(),
        'photoUrl': _photoUrl.text.trim(),
        'status': 'active',
        'trialEndsAt': trialEndsAt,
        'createdAt': FieldValue.serverTimestamp(),
      };

      final batch = FirebaseFirestore.instance.batch();
      batch.set(businessRef, privateData);
      batch.set(publicRef, publicData);
      await batch.commit();

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: Text(AppText.tr("Biznesi u regjistrua!", "Business registered!", "Бизнисот е регистриран!")),
          content: Text(AppText.tr(
            "Reklama jote është aktive për 2 ditë falas. Pas përfundimit të provës, reklama çaktivizohet automatikisht. Pagesat nuk janë të aktivizuara.",
            "Your advertisement is active for 2 days free of charge. After the trial ends, it will be hidden automatically. Payments are not enabled.",
            "Вашата реклама е активна 2 дена бесплатно. По пробниот период, рекламата автоматски ќе биде деактивирана. Плаќањата не се овозможени.",
          )),
          actions: [TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(AppText.tr("Në rregull", "OK", "Во ред")))],
        ),
      );
      if (mounted) Navigator.pop(context);
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
        e.code == 'permission-denied'
          ? AppText.tr("Nuk u lejua regjistrimi. Publiko Firestore Rules të përditësuara.", "Registration was denied. Publish the updated Firestore Rules.", "Регистрацијата не беше дозволена. Објавете ги ажурираните Firestore Rules.")
          : "${AppText.tr("Gabim gjatë regjistrimit", "Registration error", "Грешка при регистрација")}: ${e.code}",
      )));
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppText.tr(
          "Regjistrimi dështoi. Kontrollo internetin dhe provo përsëri.",
          "Registration failed. Check your internet connection and try again.",
          "Регистрацијата не успеа. Проверете ја интернет-врската и обидете се повторно.",
        ))));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
    labelText: label,
    prefixIcon: Icon(icon),
    filled: true,
    fillColor: Colors.white,
    border: OutlineInputBorder(borderRadius: BorderRadius.circular(14), borderSide: BorderSide.none),
  );

  Widget _field(TextEditingController controller, String label, IconData icon, {int lines = 1, TextInputType keyboard = TextInputType.text}) =>
    Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: TextField(controller: controller, maxLines: lines, keyboardType: keyboard, decoration: _decoration(label, icon)),
    );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(AppText.tr("Regjistro biznesin", "Register business", "Регистрирај бизнис"))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 30),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              gradient: const LinearGradient(colors: [_forest, Color(0xFF397A61)]),
            ),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.storefront_outlined, color: Colors.white, size: 34),
              const SizedBox(height: 12),
              Text(AppText.tr("Promovo biznesin tënd në Mali Sharr", "Promote your business on Mali Sharr", "Промовирајте го вашиот бизнис на Мали Шар"),
                style: const TextStyle(color: Colors.white, fontSize: 22, height: 1.2, fontWeight: FontWeight.w800)),
              const SizedBox(height: 7),
              Text(AppText.tr("Regjistrohu dhe provo reklamimin falas për 2 ditë.", "Register and try advertising free for 2 days.", "Регистрирајте се и тестирајте рекламирање бесплатно 2 дена."),
                style: const TextStyle(color: Colors.white70, fontSize: 14)),
            ]),
          ),
          const SizedBox(height: 22),
          Text(AppText.tr("Të dhënat e biznesit", "Business details", "Податоци за бизнисот"),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: _forest)),
          const SizedBox(height: 12),
          _field(_name, AppText.tr("Emri i biznesit *", "Business name *", "Име на бизнисот *"), Icons.store_outlined),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: DropdownButtonFormField<String>(
              value: _category,
              decoration: _decoration(AppText.tr("Kategoria", "Category", "Категорија"), Icons.category_outlined),
              items: [
                AppText.tr("Restorant / Kafene", "Restaurant / Cafe", "Ресторан / Кафуле"),
                AppText.tr("Akomodim", "Accommodation", "Сместување"),
                AppText.tr("Dyqan / Zeje", "Shop / Crafts", "Продавница / Занаети"),
                AppText.tr("Transport", "Transport", "Транспорт"),
                AppText.tr("Aktivitete turistike", "Tourist activities", "Туристички активности"),
                AppText.tr("Tjetër", "Other", "Друго"),
              ].map((value) => DropdownMenuItem(value: value, child: Text(value))).toList(),
              onChanged: (value) { if (value != null) setState(() => _category = value); },
            ),
          ),
          _field(_description, AppText.tr("Përshkrimi i biznesit *", "Business description *", "Опис на бизнисот *"), Icons.description_outlined, lines: 3),
          _field(_phone, AppText.tr("Telefoni i kontaktit *", "Contact phone *", "Телефон за контакт *"), Icons.phone_outlined, keyboard: TextInputType.phone),
          _field(_email, AppText.tr("Email (privat)", "Email (private)", "Е-пошта (приватно)"), Icons.email_outlined, keyboard: TextInputType.emailAddress),
          _field(_address, AppText.tr("Adresa / Lokacioni", "Address / Location", "Адреса / Локација"), Icons.location_on_outlined),
          _field(_website, AppText.tr("Uebfaqja (opsionale)", "Website (optional)", "Веб-страница (опционално)"), Icons.language),
          _field(_social, AppText.tr("Facebook / Instagram", "Facebook / Instagram", "Facebook / Instagram"), Icons.share_outlined),
          _field(_photoUrl, AppText.tr("Lidhja e fotos ose logos (opsionale)", "Photo or logo URL (optional)", "Линк до фотографија или лого (опционално)"), Icons.image_outlined),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(color: const Color(0xFFE7F1E9), borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFC8DDCE))),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Icon(Icons.card_giftcard, color: _forest, size: 28),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(AppText.tr("Provë falas – 2 ditë", "Free trial – 2 days", "Бесплатен пробен период – 2 дена"),
                  style: const TextStyle(fontWeight: FontWeight.w900, color: _forest, fontSize: 16)),
                const SizedBox(height: 5),
                Text(AppText.tr(
                  "Pa pagesë dhe pa kartelë bankare. Reklama aktivizohet menjëherë dhe hiqet automatikisht pas 48 orësh. Sistemi i pagesave do të shtohet më vonë.",
                  "No payment and no bank card required. Your ad activates immediately and is automatically hidden after 48 hours. Payments will be added later.",
                  "Без плаќање и без банкарска картичка. Рекламата се активира веднаш и автоматски се отстранува по 48 часа. Плаќањата ќе бидат додадени подоцна.",
                ), style: const TextStyle(height: 1.4, color: Colors.black87)),
              ])),
            ]),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _saving ? null : _submitBusiness,
            style: FilledButton.styleFrom(backgroundColor: _forest, padding: const EdgeInsets.symmetric(vertical: 15), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14))),
            icon: _saving ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.campaign_outlined),
            label: Text(_saving ? AppText.tr("Duke regjistruar...", "Registering...", "Се регистрира...") : AppText.tr("Regjistro dhe aktivizo provën falas", "Register and start free trial", "Регистрирај и започни бесплатен пробен период")),
          ),
          const SizedBox(height: 10),
          Text(AppText.tr(
            "Duke vazhduar, të dhënat publike të biznesit (emri, kategoria, përshkrimi dhe kontaktet) do të shfaqen në aplikacion. Email-i mbetet privat.",
            "By continuing, public business details (name, category, description and contact information) will appear in the app. Your email remains private.",
            "Со продолжување, јавните податоци за бизнисот (име, категорија, опис и контакт) ќе се прикажуваат во апликацијата. Е-поштата останува приватна.",
          ), textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54, fontSize: 12, height: 1.4)),
        ],
      ),
    );
  }
}
