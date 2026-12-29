import 'package:flutter/material.dart';
import 'app_settings.dart';
import 'app_text.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  String _label(String sq, String en, String mk) => AppText.tr(sq, en, mk);

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(_label('Cilësimet', 'Settings', 'Поставки')),
      ),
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
              'Personalizo ngjyrën dhe mënyrën e shfaqjes së aplikacionit.',
              'Personalize the app color and display mode.',
              'Прилагодете ја бојата и режимот на прикажување.',
            ),
            style: TextStyle(color: scheme.onSurfaceVariant, height: 1.45),
          ),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: ValueListenableBuilder<Color>(
                valueListenable: AppSettings.seedColor,
                builder: (context, selected, _) => Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _label('Ngjyra kryesore', 'Theme color', 'Главна боја'),
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                    const SizedBox(height: 16),
                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: AppSettings.availableColors.map((color) {
                        final isSelected = color.toARGB32() == selected.toARGB32();
                        return Tooltip(
                          message: '#${color.toARGB32().toRadixString(16).substring(2).toUpperCase()}',
                          child: InkWell(
                            onTap: () => AppSettings.setColor(color),
                            borderRadius: BorderRadius.circular(30),
                            child: Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: color,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isSelected ? scheme.onSurface : Colors.transparent,
                                  width: 3,
                                ),
                              ),
                              child: isSelected
                                  ? const Icon(Icons.check, color: Colors.white)
                                  : null,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        Icon(Icons.palette_outlined, color: selected),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _label('Ngjyra e zgjedhur', 'Selected color', 'Избрана боја'),
                            style: TextStyle(color: scheme.onSurface, fontWeight: FontWeight.w600),
                          ),
                        ),
                        TextButton(
                          onPressed: () => AppSettings.setColor(
                            const Color(AppSettings.defaultColorValue),
                          ),
                          child: Text(_label('Rivendos', 'Reset', 'Ресетирај')),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: ValueListenableBuilder<bool>(
              valueListenable: AppSettings.darkMode,
              builder: (context, enabled, _) => SwitchListTile(
                secondary: Icon(
                  enabled ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                  color: scheme.primary,
                ),
                title: Text(_label('Modaliteti i errët', 'Dark mode', 'Темен режим')),
                subtitle: Text(
                  enabled
                      ? _label('Pamja e errët është aktive.', 'Dark appearance is on.', 'Темниот изглед е вклучен.')
                      : _label('Përdor pamjen e errët të aplikacionit.', 'Use the app in dark appearance.', 'Користете темен изглед на апликацијата.'),
                ),
                value: enabled,
                onChanged: AppSettings.setDarkMode,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
