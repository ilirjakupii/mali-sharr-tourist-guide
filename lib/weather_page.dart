import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'app_text.dart';

class WeatherPage extends StatefulWidget {
  const WeatherPage({super.key});

  @override
  State<WeatherPage> createState() => _WeatherPageState();
}

class _WeatherPageState extends State<WeatherPage> {
  // Coordinates for Novo Selo, Bogovinje.
  static const double latitude = 41.94449;
  static const double longitude = 20.86272;

  Future<Map<String, dynamic>>? _forecast;

  @override
  void initState() {
    super.initState();
    _forecast = _loadForecast();
  }

  Future<Map<String, dynamic>> _loadForecast() async {
    final uri = Uri.https('api.open-meteo.com', '/v1/forecast', {
      'latitude': latitude.toString(),
      'longitude': longitude.toString(),
      'daily': 'weather_code,temperature_2m_max,temperature_2m_min,precipitation_probability_max,wind_speed_10m_max',
      'forecast_days': '7',
      'timezone': 'auto',
    });
    final response = await http.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw Exception('Weather service unavailable');
    }
    return jsonDecode(response.body) as Map<String, dynamic>;
  }

  Future<void> _refresh() async {
    final next = _loadForecast();
    setState(() => _forecast = next);
    await next;
  }

  String _tr(String sq, String en, String mk) => AppText.tr(sq, en, mk);

  String _dayName(String date) {
    final day = DateTime.parse(date).weekday;
    final sq = ['E hënë', 'E martë', 'E mërkurë', 'E enjte', 'E premte', 'E shtunë', 'E diel'];
    final en = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    final mk = ['Понеделник', 'Вторник', 'Среда', 'Четврток', 'Петок', 'Сабота', 'Недела'];
    final language = AppText.language;
    return language == 'English' ? en[day - 1] : language == 'Македонски' ? mk[day - 1] : sq[day - 1];
  }

  String _weatherText(int code) {
    if (code == 0) return _tr('Mot i kthjellët', 'Clear sky', 'Ведро');
    if (code <= 3) return _tr('Pjesërisht me re', 'Partly cloudy', 'Променливо облачно');
    if (code == 45 || code == 48) return _tr('Mjegull', 'Fog', 'Магла');
    if (code >= 51 && code <= 57) return _tr('Shi i imët', 'Drizzle', 'Ситен дожд');
    if (code >= 61 && code <= 67) return _tr('Shi', 'Rain', 'Дожд');
    if (code >= 71 && code <= 77) return _tr('Borë', 'Snow', 'Снег');
    if (code >= 80 && code <= 82) return _tr('Reshje shiu', 'Rain showers', 'Пороен дожд');
    if (code >= 85 && code <= 86) return _tr('Reshje bore', 'Snow showers', 'Снежни врнежи');
    if (code >= 95) return _tr('Stuhi me vetëtima', 'Thunderstorm', 'Грмотевици');
    return _tr('Mot i ndryshueshëm', 'Variable weather', 'Променливо време');
  }

  IconData _weatherIcon(int code) {
    if (code == 0) return Icons.wb_sunny_rounded;
    if (code <= 3) return Icons.cloud_queue_rounded;
    if (code == 45 || code == 48) return Icons.cloud_rounded;
    if (code >= 51 && code <= 67 || (code >= 80 && code <= 82)) return Icons.umbrella_rounded;
    if (code >= 71 && code <= 77 || code == 85 || code == 86) return Icons.ac_unit_rounded;
    if (code >= 95) return Icons.thunderstorm_rounded;
    return Icons.cloud_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_tr('Moti për 7 ditë', '7-day weather', 'Време за 7 дена')),
        actions: [
          IconButton(
            tooltip: _tr('Përditëso', 'Refresh', 'Освежи'),
            onPressed: () => _refresh(),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _forecast,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 54),
                    const SizedBox(height: 12),
                    Text(_tr('Nuk mund të ngarkohet moti. Kontrollo internetin dhe provo përsëri.',
                      'Weather could not be loaded. Check your internet connection and try again.',
                      'Времето не може да се вчита. Проверете ја интернет-врската и обидете се повторно.'),
                      textAlign: TextAlign.center),
                    const SizedBox(height: 14),
                    FilledButton.icon(onPressed: () => setState(() => _forecast = _loadForecast()),
                      icon: const Icon(Icons.refresh), label: Text(_tr('Provo përsëri', 'Try again', 'Обиди се повторно'))),
                  ],
                ),
              ),
            );
          }

          final daily = snapshot.data!['daily'] as Map<String, dynamic>;
          final dates = List<String>.from(daily['time'] as List);
          final codes = List<num>.from(daily['weather_code'] as List);
          final maxTemps = List<num>.from(daily['temperature_2m_max'] as List);
          final minTemps = List<num>.from(daily['temperature_2m_min'] as List);
          final rain = List<dynamic>.from(daily['precipitation_probability_max'] as List);
          final wind = List<num>.from(daily['wind_speed_10m_max'] as List);

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(22),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF174C3B), Color(0xFF579477)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.location_on_outlined, color: Colors.white, size: 25),
                      const SizedBox(width: 8),
                      Expanded(child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_tr('Novo Sellë', 'Novo Selo', 'Ново Село'),
                            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 19)),
                          Text(_tr('Komuna e Bogovinës • Mali Sharr', 'Bogovinje Municipality • Sharr Mountains', 'Општина Боговиње • Шар Планина'),
                            style: const TextStyle(color: Colors.white70, fontSize: 12)),
                        ],
                      )),
                      const Icon(Icons.terrain_rounded, color: Colors.white, size: 42),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(_tr('Parashikimi ditor', 'Daily forecast', 'Дневна прогноза'),
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900)),
                const SizedBox(height: 10),
                for (int i = 0; i < dates.length; i++)
                  Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(17),
                      side: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
                      child: Row(
                        children: [
                          SizedBox(width: 92, child: Text(i == 0
                            ? _tr('Sot', 'Today', 'Денес')
                            : i == 1 ? _tr('Nesër', 'Tomorrow', 'Утре') : _dayName(dates[i]),
                            style: const TextStyle(fontWeight: FontWeight.w800))),
                          Icon(_weatherIcon(codes[i].toInt()), size: 29, color: Theme.of(context).colorScheme.primary),
                          const SizedBox(width: 10),
                          Expanded(child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(_weatherText(codes[i].toInt()), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 3),
                              Text('${_tr('Reshje', 'Rain', 'Врнежи')}: ${rain[i] == null ? '—' : '${rain[i]}%'}  •  ${wind[i].round()} km/h',
                                style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                            ],
                          )),
                          const SizedBox(width: 8),
                          Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                            Text('${maxTemps[i].round()}°', style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w900)),
                            Text('${minTemps[i].round()}°', style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                          ]),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Center(child: Text(_tr('Të dhënat meteorologjike: Open-Meteo',
                  'Weather data: Open-Meteo', 'Метеоролошки податоци: Open-Meteo'),
                  style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.onSurfaceVariant))),
                Center(child: Text('open-meteo.com',
                  style: TextStyle(fontSize: 11, color: Theme.of(context).colorScheme.primary))),
              ],
            ),
          );
        },
      ),
    );
  }
}
