import 'package:flutter/material.dart';
import 'app_settings.dart';
import 'app_text.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  String _label(String sq, String en, String mk) => AppText.tr(sq, en, mk);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_label('Cilësimet', 'Settings', 'Поставки'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            _label('Pamja e aplikacionit', 'App appearance', 'Изглед на апликацијата'),
            style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          Text(
            _label(
              'Zgjidh ngjyrën kryesore të aplikacionit. Ndryshimi ruhet automatikisht në këtë pajisje.',
              'Choose the app’s main color. Your choice is saved automatically on this device.',
              'Изберете ја главната боја на апликацијата. Изборот автоматски се зачувува на овој уред.',
            ),
            style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant, height: 1.45),
          ),
          const SizedBox(height: 22),
          Card(
            elevation: 0,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: ValueListenableBuilder<Color>(
                valueListenable: AppSettings.seedColor,
                builder: (context, selected, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(_label('Ngjyra kryesore', 'Theme color', 'Главна боја'),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16)),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: AppSettings.availableColors.map((color) {
                        final isSelected = color.value == selected.value;
                        return InkWell(
                          onTap: () => AppSettings.setColor(color),
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? Theme.of(context).colorScheme.onSurface : Colors.transparent,
                                width: 3,
                              ),
                            ),
                            child: isSelected ? const Icon(Icons.check, color: Colors.white) : null,
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: selected.withOpacity(.12),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.palette_outlined, color: selected),
                          const SizedBox(width: 10),
                          Expanded(child: Text(
                            _label('Pamja e zgjedhur', 'Selected appearance', 'Избран изглед'),
                            style: TextStyle(color: selected, fontWeight: FontWeight.w700),
                          )),
                          FilledButton(
                            onPressed: () => AppSettings.setColor(const Color(AppSettings.defaultColorValue)),
                            child: Text(_label('Rivendos', 'Reset', 'Ресетирај')),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Icon(Icons.language),
              title: Text(_label('Gjuha', 'Language', 'Јазик')),
              subtitle: Text(AppText.language),
              trailing: const Icon(Icons.info_outline),
              onTap: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(
                _label(
                  'Gjuhën mund ta ndryshosh nga ikona e gjuhës në faqen kryesore.',
                  'You can change the language using the language icon on the home page.',
                  'Јазикот може да го промените преку иконата за јазик на почетната страница.',
                ),
              ))),
            ),
          ),
        ],
      ),
    );
  }
}
