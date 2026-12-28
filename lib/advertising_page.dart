import 'package:flutter/material.dart';
import 'app_text.dart';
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
  String _category = AppText.tr("Restorant / Kafene", "Restaurant / Cafe", "Ресторан / Кафуле");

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
        SnackBar(content: Text(AppText.tr("Plotëso emrin, përshkrimin dhe telefonin e biznesit.", "Enter the business name, description and phone number.", "Внесете име на бизнисот, опис и телефонски број."))),
      );
      return;
    }
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.tr("Së pari krijo llogari ose hyr në llogari.", "Please create an account or sign in first.", "Прво креирајте сметка или најавете се."))),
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
          title: Text(AppText.tr("Kërkesa u dërgua", "Request submitted", "Барањето е испратено")),
          content: const Text(
            'Profili i biznesit u ruajt dhe pret shqyrtimin nga administratori. '
            'Reklama nuk do të publikohet derisa të miratohet dhe të konfirmohet pagesa. '
            'Pagesa online nuk është aktivizuar ende.',
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(dialogContext), child: Text(AppText.tr("Mbyll", "Close", "Затвори"))),
          ],
        ),
      );
    } on FirebaseException catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.code == 'permission-denied'
            ? AppText.tr("Nuk ke leje për këtë veprim. Kontrollo Firestore Rules.", "You do not have permission for this action. Check Firestore Rules.", "Немате дозвола за ова дејство. Проверете ги Firestore Rules.")
            : '${AppText.tr("Gabim gjatë ruajtjes", "Save error", "Грешка при зачувување")}: ${e.code}')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(AppText.tr("Nuk u ruajt kërkesa. Provo përsëri.", "Request could not be saved. Try again.", "Барањето не беше зачувано. Обидете се повторно."))),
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
      appBar: AppBar(title: Text(AppText.tr("Reklamo biznesin tënd", "Advertise your business", "Рекламирајте го вашиот бизнис"))),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.storefront_outlined, color: Colors.white, size: 34),
                SizedBox(height: 12),
                Text(
                  AppText.tr("Bëje biznesin tënd të duket në Mali Sharr", "Make your business visible on Mali Sharr", "Направете го вашиот бизнис видлив на Мали Шар"),
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 7),
                Text(
                  AppText.tr("Krijo profilin e biznesit dhe zgjidh mënyrën e reklamimit.", "Create your business profile and choose an advertising plan.", "Креирајте профил на бизнисот и изберете начин на рекламирање."),
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Text(
            AppText.tr("1. Të dhënat e biznesit", "1. Business details", "1. Податоци за бизнисот"),
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: _forest),
          ),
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
              onChanged: (value) {
                if (value != null) setState(() => _category = value);
              },
            ),
          ),
          _field(_description, AppText.tr("Përshkrimi i biznesit *", "Business description *", "Опис на бизнисот *"), Icons.description_outlined, lines: 3),
          _field(_phone, AppText.tr("Telefoni i kontaktit *", "Contact phone *", "Телефон за контакт *"), Icons.phone_outlined, keyboard: TextInputType.phone),
          _field(_email, AppText.tr("Email", "Email", "Е-пошта"), Icons.email_outlined, keyboard: TextInputType.emailAddress),
          _field(_address, AppText.tr("Adresa / Lokacioni", "Address / Location", "Адреса / Локација"), Icons.location_on_outlined),
          _field(_website, AppText.tr("Uebfaqja (opsionale)", "Website (optional)", "Веб-страница (опционално)"), Icons.language),
          _field(_social, AppText.tr("Facebook / Instagram", "Facebook / Instagram", "Facebook / Instagram"), Icons.share_outlined),
          _field(_photoUrl, AppText.tr("Lidhja e fotos ose logos (opsionale)", "Photo or logo link (optional)", "Линк до фотографија или лого (опционално)"), Icons.image_outlined),
          const SizedBox(height: 10),
          Text(
            AppText.tr("2. Zgjidh mënyrën e reklamimit", "2. Choose an advertising plan", "2. Изберете начин на рекламирање"),
            style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: _forest),
          ),
          const SizedBox(height: 12),
          _planCard(
            value: 'one_time',
            title: AppText.tr("Pagesë njëherëshe", "One-time payment", "Еднократно плаќање"),
            subtitle: AppText.tr("30, 90 ose 180 ditë. Pagesë vetëm një herë.", "30, 90 or 180 days. Pay once.", "30, 90 или 180 дена. Еднократно плаќање."),
            icon: Icons.calendar_month_outlined,
          ),
          if (_paymentType == 'one_time') ...[
            const SizedBox(height: 10),
            Text(AppText.tr("Kohëzgjatja e reklamës", "Ad duration", "Времетраење на рекламата"), style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: [
                for (final days in [30, 90, 180])
                  ChoiceChip(
                    label: Text('$days ${AppText.tr("ditë", "days", "дена")}'),
                    selected: _days == days,
                    onSelected: (_) => setState(() => _days = days),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 14),
              child: Text(
                AppText.tr("Reklama çaktivizohet kur përfundon periudha. Pronari mund ta rinovojë.", "The ad is deactivated when the period ends. The owner can renew it.", "Рекламата се деактивира кога ќе заврши периодот. Сопственикот може да ја обнови."),
                style: TextStyle(color: Colors.black54, height: 1.4, fontSize: 13),
              ),
            ),
          ],
          _planCard(
            value: 'monthly',
            title: AppText.tr("Abonim mujor", "Monthly subscription", "Месечна претплата"),
            subtitle: AppText.tr("Pagesë mujore me rinovim automatik.", "Monthly payment with automatic renewal.", "Месечно плаќање со автоматско обновување."),
            icon: Icons.autorenew,
          ),
          if (_paymentType == 'monthly')
            Padding(
              padding: const EdgeInsets.only(top: 10, bottom: 14),
              child: Text(
                AppText.tr("Vazhdon çdo muaj derisa të anulohet. Reklama mbetet aktive deri në fund të periudhës së paguar.", "Continues every month until cancelled. The ad remains active until the end of the paid period.", "Продолжува секој месец додека не се откаже. Рекламата останува активна до крајот на платениот период."),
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
            label: Text(AppText.tr("Përgatit kërkesën për reklamim", "Submit advertising request", "Поднесете барање за рекламирање")),
          ),
          const SizedBox(height: 12),
          Text(
            AppText.tr("Shënim: ky formular është prototip. Ruajtja e profileve, ngarkimi i fotove, pagesat reale dhe abonimet kërkojnë lidhjen e databazës dhe sistemit të pagesave.", "Note: this form is a prototype. Profile storage, photo uploads, real payments and subscriptions require database and payment-system integration.", "Забелешка: овој формулар е прототип. Зачувувањето профили, прикачувањето фотографии, реалните плаќања и претплатите бараат поврзување со база на податоци и систем за плаќање."),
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
