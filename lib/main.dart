import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:url_launcher/url_launcher.dart';
import 'app_text.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'advertising_page.dart';
import 'account_page.dart';
import 'info_comments_section.dart';
import 'app_settings.dart';
import 'settings_page.dart';
import 'navigation_page.dart';
import 'offline_map_tile_layer.dart';
import 'weather_page.dart';
import 'safety_guide_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await AppSettings.load();
  runApp(const MaliSharrApp());
}

const forest = Color(0xFF174C3B);
const leaf = Color(0xFF3F8064);
const paper = Color(0xFFF5F6F1);

class MaliSharrApp extends StatelessWidget {
  const MaliSharrApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: AppSettings.darkMode,
      builder: (context, isDark, _) => ValueListenableBuilder<Color>(
        valueListenable: AppSettings.seedColor,
        builder: (context, seedColor, _) {
          final scheme = ColorScheme.fromSeed(
            seedColor: seedColor,
            brightness: isDark ? Brightness.dark : Brightness.light,
          );
          final theme = ThemeData(
            useMaterial3: true,
            brightness: isDark ? Brightness.dark : Brightness.light,
            colorScheme: scheme,
            scaffoldBackgroundColor: isDark ? const Color(0xFF101713) : paper,
            fontFamily: 'Roboto',
            appBarTheme: AppBarTheme(
              backgroundColor: isDark ? const Color(0xFF101713) : paper,
              foregroundColor: scheme.onSurface,
              surfaceTintColor: Colors.transparent,
            ),
            cardTheme: CardThemeData(
              color: scheme.surface,
              surfaceTintColor: Colors.transparent,
            ),
            navigationBarTheme: NavigationBarThemeData(
              backgroundColor: scheme.surface,
              indicatorColor: scheme.secondaryContainer,
            ),
          );
          return MaterialApp(
            title: 'Mali Sharr',
            debugShowCheckedModeBanner: false,
            theme: theme,
            darkTheme: theme,
            themeMode: ThemeMode.system,
            home: const MainScreen(),
          );
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});
  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int tab = 0;
  String language = AppText.language;
  final search = TextEditingController();

  List<(IconData, String)> get categories => [
    (Icons.landscape_outlined, AppText.tr("Natyra", "Nature", "Природа")),
    (Icons.hiking, AppText.tr("Shtigjet", "Trails", "Патеки")),
    (Icons.restaurant_outlined, AppText.tr("Ushqimi", "Food", "Храна")),
    (Icons.hotel_outlined, AppText.tr("Akomodimi", "Accommodation", "Сместување")),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: IndexedStack(
          index: tab,
          children: [
            _home(),
            _mapSection(),
            _activitiesSection(),
            _businessesSection(),
            _communitySection(),
            AccountPage(onBackToHome: () => setState(() => tab = 0)),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        backgroundColor: Theme.of(context).colorScheme.surface,
        indicatorColor: Theme.of(context).colorScheme.secondaryContainer,
        destinations: [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: AppText.tr("Zbulo", "Discover", "Откриј")),
          NavigationDestination(icon: Icon(Icons.map_outlined), selectedIcon: Icon(Icons.map), label: AppText.tr("Harta", "Map", "Мапа")),
          NavigationDestination(icon: Icon(Icons.directions_walk_outlined), selectedIcon: Icon(Icons.directions_walk), label: AppText.tr("Aktivitete", "Activities", "Активности")),
          NavigationDestination(icon: Icon(Icons.storefront_outlined), selectedIcon: Icon(Icons.storefront), label: AppText.tr("Bizneset", "Businesses", "Бизниси")),
          NavigationDestination(icon: Icon(Icons.forum_outlined), selectedIcon: Icon(Icons.forum), label: AppText.tr("Komuniteti", "Community", "Заедница")),
          NavigationDestination(icon: Icon(Icons.account_circle_outlined), selectedIcon: Icon(Icons.account_circle), label: AppText.tr("Llogaria", "Account", "Сметка")),
        ],
      ),
    );
  }

  Widget _home() {
    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
          sliver: SliverToBoxAdapter(
            child: Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: Image.asset(
                    'Media/app_logo.png',
                    height: 44,
                    width: 44,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('MALI SHARR', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: forest, fontSize: 15)),
                  Text(AppText.tr("GUIDA TURISTIKE", "TOURIST GUIDE", "ТУРИСТИЧКИ ВОДИЧ"), style: TextStyle(fontSize: 10, letterSpacing: 1.8, color: Colors.black54)),
                ])),
                IconButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsPage())),
                  icon: const Icon(Icons.settings_outlined, color: forest),
                  tooltip: AppText.tr("Cilësimet", "Settings", "Поставки"),
                ),
                IconButton(
                  onPressed: _chooseLanguage,
                  icon: const Icon(Icons.language, color: forest),
                  tooltip: AppText.tr("Gjuha", "Language", "Јазик"),
                ),
                IconButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
                    appBar: AppBar(title: Text(AppText.tr("Informacion", "Information", "Информации"))),
                    body: _info(),
                  ))),
                  icon: const Icon(Icons.info_outline, color: forest),
                  tooltip: AppText.tr("Informacion", "Information", "Информации"),
                ),
              ],
            ),
          ),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
          sliver: SliverToBoxAdapter(child: _hero()),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 0),
          sliver: SliverToBoxAdapter(child: _advertiseCard()),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 0),
          sliver: SliverToBoxAdapter(child: _quickAccess()),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 0),
          sliver: SliverToBoxAdapter(child: _weatherCard()),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
          sliver: SliverToBoxAdapter(child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(AppText.tr("Eksploro zonën", "Explore the area", "Истражете ја областа"), style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Color(0xFF20342B))),
              TextButton(onPressed: () => setState(() => tab = 1), child: Text(AppText.tr("Shiko të gjitha", "See all", "Види сè"))),
            ],
          )),
        ),
        SliverPadding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          sliver: SliverToBoxAdapter(child: SizedBox(
            height: 92,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: categories.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) => _category(categories[i].$1, categories[i].$2, onTap: () => _openExploreCategory(i)),
            ),
          )),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          sliver: SliverToBoxAdapter(child: Text(AppText.tr("Vendet që duhen vizituar", "Places to visit", "Места за посета"), style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Color(0xFF20342B)))),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _placeCard('Liqeni i Bardhë', AppText.tr("Peizazh alpin • 1,800 m", "Alpine landscape • 1,800 m", "Алпски пејзаж • 1.800 м"), Icons.water, AppText.tr("Një nga bukuritë natyrore të zonës së Malit Sharr.", "One of the natural beauties of the Mali Sharr region.", "Една од природните убавини на регионот Мали Шар.")),
              _placeCard('Novo Sellë', AppText.tr("Fshat malor • Traditë", "Mountain village • Tradition", "Планинско село • Традиција"), Icons.cottage_outlined, AppText.tr("Zbulo fshatin, mikpritjen dhe jetën pranë natyrës.", "Discover the village, its hospitality and life close to nature.", "Откријте го селото, гостопримството и животот во близина на природата.")),
              _placeCard('Lumi i fshatit', AppText.tr("Natyrë • Relaks", "Nature • Relaxation", "Природа • Релаксација"), Icons.waves, AppText.tr("Rrjedhat e ujit dhe peizazhet përgjatë lumit.", "Flowing water and scenery along the river.", "Течението на водата и пејзажите покрај реката.")),
            ]),
          ),
        ),
      ],
    );
  }


  Widget _weatherCard() {
    return Card(
      elevation: 0,
      color: const Color(0xFFE5EFE7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(19)),
      child: InkWell(
        borderRadius: BorderRadius.circular(19),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const WeatherPage())),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Row(children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(15)),
              child: const Icon(Icons.cloud_outlined, color: Colors.white, size: 27),
            ),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(AppText.tr("Moti për 7 ditë", "7-day weather", "Време за 7 дена"),
                style: const TextStyle(color: forest, fontWeight: FontWeight.w900, fontSize: 15)),
              const SizedBox(height: 4),
              Text(AppText.tr("Parashikimi për Novo Sellën dhe Malin Sharr", "Forecast for Novo Selo and the Sharr Mountains", "Прогноза за Ново Село и Шар Планина"),
                style: const TextStyle(color: Colors.black54, fontSize: 11)),
            ])),
            const Icon(Icons.arrow_forward_ios, color: forest, size: 16),
          ]),
        ),
      ),
    );
  }

  Widget _quickAccess() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 2, bottom: 12),
          child: Text(AppText.tr("Qasje të shpejtë", "Quick access", "Брз пристап"), style: TextStyle(
            fontSize: 19, fontWeight: FontWeight.w800, color: Color(0xFF20342B))),
        ),
        Row(children: [
          Expanded(child: _quickAction(
            icon: Icons.map_outlined, title: AppText.tr("Harta turistike", "Tourist map", "Туристичка мапа"),
            subtitle: AppText.tr("Zbulo zonën", "Discover the area", "Откријте ја областа"), onTap: () => setState(() => tab = 1))),
          const SizedBox(width: 10),
          Expanded(child: _quickAction(
            icon: Icons.photo_library_outlined, title: AppText.tr("Galeria", "Gallery", "Галерија"),
            subtitle: AppText.tr("Foto nga zona", "Photos from the area", "Фотографии од областа"), onTap: () => _featurePage(
              AppText.tr("Galeria", "Gallery", "Галерија"), Icons.photo_library_outlined,
              AppText.tr("Galeria fotografike po përgatitet. Fotografitë e vendeve turistike do të shfaqen këtu.", "The photo gallery is being prepared. Photos of tourist attractions will appear here.", "Фото-галеријата се подготвува. Тука ќе се прикажуваат фотографии од туристичките места.")))),
          const SizedBox(width: 10),
          Expanded(child: _quickAction(
            icon: Icons.language, title: AppText.tr("Gjuha", "Language", "Јазик"),
            subtitle: language, onTap: _chooseLanguage)),
        ]),
      ],
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          height: 112,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE5EAE3)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 39, height: 39,
                decoration: BoxDecoration(color: const Color(0xFFE7F0E9), borderRadius: BorderRadius.circular(13)),
                child: Icon(icon, color: forest, size: 22),
              ),
              const SizedBox(height: 8),
              Text(title, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Color(0xFF20342B))),
              const SizedBox(height: 3),
              Text(subtitle, textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontSize: 9, color: Colors.black54)),
            ],
          ),
        ),
      ),
    );
  }

  void _featurePage(String title, IconData icon, String message) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: _emptyPage(icon, title, message),
    )));
  }

  Widget _advertiseCard() {
    return Card(
      elevation: 0,
      color: const Color(0xFFE5EFE7),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdvertisingPage())),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width: 48, height: 48,
              decoration: BoxDecoration(color: forest, borderRadius: BorderRadius.circular(15)),
              child: const Icon(Icons.storefront_outlined, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(AppText.tr("Reklamo biznesin tënd", "Advertise your business", "Рекламирајте го вашиот бизнис"), style: TextStyle(color: forest, fontWeight: FontWeight.w900, fontSize: 15)),
              SizedBox(height: 4),
              Text(AppText.tr("Promovo biznesin te vizitorët e Malit Sharr.", "Promote your business to visitors of Mali Sharr.", "Промовирајте го вашиот бизнис пред посетителите на Мали Шар."), style: TextStyle(color: Colors.black54, fontSize: 12)),
            ])),
            const Icon(Icons.arrow_forward_ios, color: forest, size: 17),
          ]),
        ),
      ),
    );
  }

  Widget _hero() {
    return Container(
      height: 250,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        gradient: const LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [Color(0xFF173F35), Color(0xFF397A61), Color(0xFF8BAE91)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(right: -22, top: 5, child: Icon(Icons.landscape, size: 220, color: Colors.white.withOpacity(.12))),
          Positioned(right: 22, bottom: -22, child: Icon(Icons.terrain, size: 175, color: Colors.white.withOpacity(.16))),
          Padding(
            padding: const EdgeInsets.all(23),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                decoration: BoxDecoration(color: Colors.white.withOpacity(.17), borderRadius: BorderRadius.circular(30)),
                child: Text(AppText.tr("MIRË SE VJEN", "WELCOME", "ДОБРЕДОЈДОВТЕ"), style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.8)),
              ),
              const Spacer(),
              Text(AppText.tr("Zbulo bukurinë\ne Malit Sharr", "Discover the beauty\nof the Sharr Mountains", "Откријте ја убавината\nна Шар Планина"), style: TextStyle(color: Colors.white, fontSize: 30, height: 1.12, fontWeight: FontWeight.w900)),
              const SizedBox(height: 9),
              Text(AppText.tr("Novo Sellë • Natyrë • Aventurë", "Novo Selo • Nature • Adventure", "Ново Село • Природа • Авантура"), style: TextStyle(color: Colors.white, fontSize: 13)),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: forest),
                onPressed: () => setState(() => tab = 1),
                child: Row(mainAxisSize: MainAxisSize.min, children: [Text(AppText.tr("Fillo eksplorimin", "Start exploring", "Започнете со истражување")), SizedBox(width: 8), Icon(Icons.arrow_forward, size: 17)]),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  void _openExploreCategory(int index) {
    if (index < 2) {
      setState(() => tab = index == 0 ? 1 : 2);
      return;
    }

    final isFood = index == 2;
    final title = isFood
        ? AppText.tr("Ushqimi", "Food", "Храна")
        : AppText.tr("Akomodimi", "Accommodation", "Сместување");
    final places = isFood
        ? <(IconData, String, String, LatLng)>[
            (
              Icons.local_cafe,
              "Kaffe te Reka",
              AppText.tr("Kafene në Novo Sellë", "Cafe in Novo Selo", "Кафуле во Ново Село"),
              _kaffeTeReka,
            ),
          ]
        : <(IconData, String, String, LatLng)>[
            (
              Icons.hotel,
              "Mullajni",
              AppText.tr("Vend akomodimi", "Accommodation", "Сместување"),
              _mullajni,
            ),
          ];

    Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
        children: [
          Text(
            isFood
                ? AppText.tr("Restorante dhe kafene në zonë", "Restaurants and cafes in the area", "Ресторани и кафулиња во областа")
                : AppText.tr("Vende për akomodim", "Places to stay", "Места за сместување"),
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: forest),
          ),
          const SizedBox(height: 12),
          ...places.map((place) => _businessPlace(
            icon: place.$1,
            title: place.$2,
            subtitle: place.$3,
            point: place.$4,
          )),
          if (places.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: Text(AppText.tr("Së shpejti do të shtohen vende të reja.", "New places will be added soon.", "Наскоро ќе бидат додадени нови места.")),
            ),
        ],
      ),
    )));
  }

  Widget _category(IconData icon, String title, {required VoidCallback onTap}) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          width: 88,
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE7EAE4))),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(icon, color: leaf, size: 25),
            const SizedBox(height: 7),
            Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
          ]),
        ),
      ),
    );
  }

  Widget _placeCard(String title, String subtitle, IconData icon, String description) {
    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: const BorderSide(color: Color(0xFFE9ECE6))),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () => _detail(title, subtitle, icon, description),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(children: [
            Container(
              width: 82, height: 82,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                gradient: const LinearGradient(colors: [Color(0xFFDDE9DF), Color(0xFFB9D0BF)], begin: Alignment.topLeft, end: Alignment.bottomRight),
              ),
              child: Icon(icon, color: forest, size: 38),
            ),
            const SizedBox(width: 13),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15, color: Color(0xFF20342B))),
              const SizedBox(height: 5),
              Text(subtitle, style: const TextStyle(color: leaf, fontSize: 11, fontWeight: FontWeight.w600)),
              const SizedBox(height: 5),
              Text(description, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 11, color: Colors.black54)),
            ])),
            const Icon(Icons.chevron_right, color: Colors.black38),
          ]),
        ),
      ),
    );
  }

  Widget _explore() {
    final items = [
      ('Liqeni i Bardhë', AppText.tr("Peizazh alpin", "Alpine landscape", "Алпски пејзаж"), Icons.water),
      ('Novo Sellë', AppText.tr("Fshat malor", "Mountain village", "Планинско село"), Icons.cottage_outlined),
      ('Lumi i fshatit', AppText.tr("Natyrë dhe relaks", "Nature and relaxation", "Природа и релаксација"), Icons.waves),
      ('Shtigjet malore', AppText.tr("Ecje dhe aventura", "Hiking and adventure", "Пешачење и авантури"), Icons.hiking),
      ('Pamje panoramike', AppText.tr("Pika fotografike", "Photo spots", "Места за фотографирање"), Icons.photo_camera_outlined),
    ];
    final filtered = items.where((e) => e.$1.toLowerCase().contains(search.text.toLowerCase())).toList();
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 12), child: Row(children: [
        Expanded(child: Text(AppText.tr("Eksploro", "Explore", "Истражи"), style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: forest))),
        IconButton(onPressed: _chooseLanguage, icon: const Icon(Icons.language)),
      ])),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: TextField(
        controller: search,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: AppText.tr("Kërko vende...", "Search places...", "Пребарај места..."),
          prefixIcon: const Icon(Icons.search),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        ),
      )),
      Expanded(child: ListView(padding: const EdgeInsets.all(18), children: [
        for (final e in filtered) _placeCard(e.$1, e.$2, e.$3, AppText.tr("Hape për të parë më shumë informacione për këtë vend.", "Open to see more information about this place.", "Отворете за повеќе информации за ова место.")),
      ])),
    ]);
  }


  static const LatLng _whiteLake = LatLng(41.95015, 20.79306);
  static const LatLng _titoPeak = LatLng(41.99194, 20.79806);
  static const LatLng _blackLake = LatLng(41.92610, 20.79270);
  static const LatLng _greatRudoka = LatLng(41.91881, 20.77612);
  // Exact coordinates provided from Google Maps.
  static const LatLng _kaffeTeReka = LatLng(41.943901, 20.863664);
  static const LatLng _mullajni = LatLng(41.949088, 20.838717);

  void _openNavigation([LatLng? destination, String destinationName = '']) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => NavigationPage(
          destination: destination,
          destinationName: destinationName,
        ),
      ),
    );
  }

  Marker _landmarkMarker({
    required LatLng point,
    required String nameSq,
    required String nameEn,
    required String nameMk,
    required String descriptionSq,
    required String descriptionEn,
    required String descriptionMk,
    required String elevation,
    required IconData icon,
  }) {
    final name = AppText.tr(nameSq, nameEn, nameMk);
    return Marker(
      point: point,
      width: 190,
      height: 76,
      child: GestureDetector(
        onTap: () => showModalBottomSheet(
          context: context,
          showDragHandle: true,
          builder: (sheetContext) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(icon, color: forest, size: 28),
                    const SizedBox(width: 10),
                    Expanded(child: Text(name, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900, color: forest))),
                  ]),
                  const SizedBox(height: 6),
                  Text(AppText.tr(descriptionSq, descriptionEn, descriptionMk), style: const TextStyle(color: Colors.black54)),
                  const SizedBox(height: 6),
                  Text(elevation, style: const TextStyle(fontWeight: FontWeight.w700, color: forest)),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openNavigation(point, name),
                      icon: const Icon(Icons.directions),
                      label: Text(AppText.tr("Nis navigimin", "Start navigation", "Започни навигација")),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: forest,
                borderRadius: BorderRadius.circular(20),
                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 5)],
              ),
              child: Text(name, maxLines: 1, overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
            ),
            Icon(icon, color: forest, size: 29),
          ],
        ),
      ),
    );
  }

  Widget _mapSection() => Stack(
    children: [
      FlutterMap(
        options: const MapOptions(
          initialCenter: LatLng(41.9565, 20.7885),
          initialZoom: 11.4,
          minZoom: 8,
          maxZoom: 18,
        ),
        children: [
          const OfflineMapTileLayer(),
          MarkerLayer(
            markers: [
              _landmarkMarker(
                point: _whiteLake,
                nameSq: "Liqeni i Bardhë",
                nameEn: "White Lake",
                nameMk: "Бело Езеро",
                descriptionSq: "Një nga pikat natyrore të Malit Sharr.",
                descriptionEn: "A natural attraction in the Mali Sharr mountains.",
                descriptionMk: "Природна атракција на планината Мали Шар.",
                elevation: AppText.tr("Lartësia: rreth 1,800 m", "Elevation: about 1,800 m", "Надморска височина: околу 1.800 м"),
                icon: Icons.water,
              ),
              _landmarkMarker(
                point: _titoPeak,
                nameSq: "Maja e Titos",
                nameEn: "Titov Vrv",
                nameMk: "Титов Врв",
                descriptionSq: "Maja më e lartë e Malit Sharr, me pamje panoramike alpine.",
                descriptionEn: "The highest peak of the Sharr Mountains, with panoramic alpine views.",
                descriptionMk: "Највисокиот врв на Шар Планина со панорамски алпски поглед.",
                elevation: AppText.tr("Lartësia: 2,748 m", "Elevation: 2,748 m", "Надморска височина: 2.748 м"),
                icon: Icons.terrain,
              ),
              _landmarkMarker(
                point: _blackLake,
                nameSq: "Liqeni i Zi",
                nameEn: "Black Lake",
                nameMk: "Црно Езеро",
                descriptionSq: "Liqen akullnajor në zonën e lartë shkëmbore të Malit Sharr.",
                descriptionEn: "A glacial lake in the high rocky area of the Sharr Mountains.",
                descriptionMk: "Глечерско езеро во високите карпести предели на Шар Планина.",
                elevation: AppText.tr("Lartësia: rreth 2,122 m", "Elevation: about 2,122 m", "Надморска височина: околу 2.122 м"),
                icon: Icons.water,
              ),
              _landmarkMarker(
                point: _greatRudoka,
                nameSq: "Rudoka e Madhe",
                nameEn: "Great Rudoka",
                nameMk: "Голема Рудока",
                descriptionSq: "Majë e lartë malore në masivin e Malit Sharr.",
                descriptionEn: "A high mountain summit in the Sharr Mountain range.",
                descriptionMk: "Висок планински врв во масивот на Шар Планина.",
                elevation: AppText.tr("Lartësia: 2,658 m", "Elevation: 2,658 m", "Надморска височина: 2.658 м"),
                icon: Icons.terrain,
              ),
              _landmarkMarker(
                point: _kaffeTeReka,
                nameSq: "Kafene te Kaffe te Reka",
                nameEn: "Kaffe te Reka Cafe",
                nameMk: "Кафуле Kaffe te Reka",
                descriptionSq: "Kafene lokale në Novo Sellë, pranë zonës së lumit. Vendndodhja sipas koordinatave të Google Maps.",
                descriptionEn: "Local cafe in Novo Selo, near the river area. Location based on Google Maps coordinates.",
                descriptionMk: "Локално кафуле во Ново Село, во близина на реката. Локација според координатите од Google Maps.",
                elevation: AppText.tr("Kafene", "Cafe", "Кафуле"),
                icon: Icons.local_cafe,
              ),
              _landmarkMarker(
                point: _mullajni,
                nameSq: "Mullajni",
                nameEn: "Mullajni",
                nameMk: "Муљајни",
                descriptionSq: "Vend akomodimi dhe pushimi në zonën malore mbi Novo Sellën. Vendndodhja sipas koordinatave të Google Maps.",
                descriptionEn: "Accommodation and resting place in the mountain area above Novo Selo. Location based on Google Maps coordinates.",
                descriptionMk: "Место за сместување и одмор во планинската област над Ново Село. Локација според координатите од Google Maps.",
                elevation: AppText.tr("Vend akomodimi", "Accommodation", "Сместување"),
                icon: Icons.hotel,
              ),
            ],
          ),
          RichAttributionWidget(
            attributions: [
              TextSourceAttribution('© OpenStreetMap contributors', onTap: () => launchUrl(Uri.parse('https://www.openstreetmap.org/copyright'))),
            ],
          ),
        ],
      ),
      Positioned(
        top: 14, left: 14, right: 14,
        child: Card(
          elevation: 3,
          color: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(children: [
              const Icon(Icons.map_outlined, color: forest),
              const SizedBox(width: 10),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(AppText.tr("Harta turistike", "Tourist map", "Туристичка мапа"), style: const TextStyle(fontWeight: FontWeight.w900, color: forest)),
                Text(AppText.tr("Mali Sharr • Novo Sellë", "Mali Sharr • Novo Selo", "Мали Шар • Ново Село"), style: const TextStyle(fontSize: 11, color: Colors.black54)),
              ])),
            ]),
          ),
        ),
      ),
      Positioned(
        right: 14, bottom: 18,
        child: FloatingActionButton.extended(
          heroTag: 'white_lake_navigation',
          onPressed: () => _openNavigation(),
          backgroundColor: forest,
          foregroundColor: Colors.white,
          icon: const Icon(Icons.navigation),
          label: Text(AppText.tr("Navigo", "Navigate", "Навигација")),
        ),
      ),
    ],
  );

  Widget _activitiesSection() => _sectionLanding(
    icon: Icons.hiking,
    title: AppText.tr("Aktivitete", "Activities", "Активности"),
    description: AppText.tr("Përvoja dhe aventura që vizitorët mund të zbulojnë në zonën e Malit Sharr.", "Experiences and adventures visitors can discover in the Mali Sharr area.", "Доживувања и авантури што посетителите можат да ги откријат во областа на Мали Шар."),
    items: [AppText.tr("Ecje malore", "Hiking", "Планинарење"), AppText.tr("Kalërim", "Horse riding", "Јавање коњи"), AppText.tr("Çiklizëm", "Cycling", "Велосипедизам"), AppText.tr("Kamping", "Camping", "Кампување"), AppText.tr("Peshkim", "Fishing", "Риболов")],
    note: AppText.tr("Detajet, vështirësia, kohëzgjatja dhe rezervimet do të shtohen në fazën e aktiviteteve.", "Details, difficulty, duration and bookings will be added in the activities phase.", "Деталите, тежината, времетраењето и резервациите ќе бидат додадени во фазата за активности."),
  );

  Widget _businessesSection() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
    children: [
      Text(AppText.tr("Bizneset lokale", "Local businesses", "Локални бизниси"), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: forest)),
      const SizedBox(height: 8),
      Text(AppText.tr("Gjej biznese lokale dhe shërbime në zonën e Malit Sharr.", "Discover local businesses and services in the Mali Sharr area.", "Откријте локални бизниси и услуги во областа на Мали Шар."), style: const TextStyle(color: Colors.black54)),
      const SizedBox(height: 18),
      Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(17),
          gradient: const LinearGradient(colors: [forest, Color(0xFF397A61)]),
        ),
        child: Row(children: [
          const Icon(Icons.campaign_outlined, color: Colors.white, size: 30),
          const SizedBox(width: 12),
          Expanded(child: Text(AppText.tr("Bizneset që reklamojnë në Mali Sharr", "Businesses advertising on Mali Sharr", "Бизниси што се рекламираат на Мали Шар"), style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800))),
        ]),
      ),
      const SizedBox(height: 12),
      _publicBusinessListings(),
      const SizedBox(height: 16),
      FilledButton.icon(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AdvertisingPage())),
        icon: const Icon(Icons.add_business_outlined),
        label: Text(AppText.tr("Regjistro biznesin për reklamim", "Register a business for advertising", "Регистрирајте бизнис за рекламирање")),
      ),
      const SizedBox(height: 22),
      Text(AppText.tr("Vende dhe shërbime lokale", "Local places and services", "Локални места и услуги"), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: forest)),
      const SizedBox(height: 8),
      _businessCategory(Icons.restaurant_outlined, AppText.tr("Restorante dhe kafene", "Restaurants and cafes", "Ресторани и кафулиња")),
      _businessPlace(
        icon: Icons.local_cafe,
        title: AppText.tr("Kaffe te Reka", "Kaffe te Reka", "Kaffe te Reka"),
        subtitle: AppText.tr("Kafene në Novo Sellë", "Cafe in Novo Selo", "Кафуле во Ново Село"),
        point: _kaffeTeReka,
      ),
      const SizedBox(height: 8),
      _businessCategory(Icons.hotel_outlined, AppText.tr("Akomodim", "Accommodation", "Сместување")),
      _businessPlace(
        icon: Icons.hotel,
        title: "Mullajni",
        subtitle: AppText.tr("Vend akomodimi", "Accommodation", "Сместување"),
        point: _mullajni,
      ),
      const SizedBox(height: 8),
      _businessCategory(Icons.agriculture_outlined, AppText.tr("Fermat dhe produktet lokale", "Farms and local products", "Фарми и локални производи")),
      _businessCategory(Icons.directions_bus_outlined, AppText.tr("Transport dhe guida", "Transport and guides", "Превоз и водичи")),
    ],
  );

  Widget _publicBusinessListings() => StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
    stream: FirebaseFirestore.instance.collection('public_business_listings').snapshots(),
    builder: (context, snapshot) {
      if (snapshot.hasError) {
        return Text(AppText.tr("Nuk mund të ngarkohen bizneset tani.", "Businesses cannot be loaded right now.", "Бизнисите не можат да се вчитаат сега."));
      }
      if (!snapshot.hasData) {
        return const Padding(padding: EdgeInsets.all(12), child: Center(child: CircularProgressIndicator()));
      }
      final now = DateTime.now();
      final docs = snapshot.data!.docs.where((doc) {
        final data = doc.data();
        final expiry = data['trialEndsAt'];
        return data['status'] == 'active' && expiry is Timestamp && expiry.toDate().isAfter(now);
      }).toList()
        ..sort((a, b) {
          final at = a.data()['createdAt'];
          final bt = b.data()['createdAt'];
          if (at is Timestamp && bt is Timestamp) return bt.compareTo(at);
          return 0;
        });
      if (docs.isEmpty) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(AppText.tr("Ende nuk ka biznese me reklamim aktiv.", "There are no active advertised businesses yet.", "Сè уште нема активно рекламирани бизниси."), style: const TextStyle(color: Colors.black54)),
        );
      }
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ...docs.map((doc) {
          final data = doc.data();
          final name = (data['businessName'] ?? '').toString();
          final category = (data['category'] ?? '').toString();
          final description = (data['description'] ?? '').toString();
          final phone = (data['phone'] ?? '').toString();
          final address = (data['address'] ?? '').toString();
          final website = (data['website'] ?? '').toString();
          final social = (data['social'] ?? '').toString();
          final photoUrl = (data['photoUrl'] ?? '').toString();
          return Card(
            color: Colors.white,
            elevation: 1,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                if (photoUrl.startsWith('https://'))
                  ClipRRect(borderRadius: BorderRadius.circular(12), child: Image.network(photoUrl, width: 76, height: 76, fit: BoxFit.cover, errorBuilder: (_, __, ___) => const SizedBox(width: 76, height: 76, child: Icon(Icons.storefront, size: 35))))
                else
                  const CircleAvatar(radius: 38, child: Icon(Icons.storefront_outlined, size: 32)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(name, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16)),
                  if (category.isNotEmpty) Text(category, style: const TextStyle(color: leaf, fontWeight: FontWeight.w700, fontSize: 12)),
                  if (description.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(description, maxLines: 4, overflow: TextOverflow.ellipsis)),
                  if (address.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 5), child: Text(address, style: const TextStyle(color: Colors.black54, fontSize: 12))),
                  if (phone.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 3), child: Text(phone, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 12))),
                  if (website.isNotEmpty || social.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 3), child: Text([website, social].where((v) => v.isNotEmpty).join(' • '), style: const TextStyle(color: Colors.blueGrey, fontSize: 12))),
                ])),
              ]),
            ),
          );
        }),
      ]);
    },
  );

  Widget _businessPlace({
    required IconData icon,
    required String title,
    required String subtitle,
    required LatLng point,
  }) => Card(
    color: Colors.white,
    elevation: 0,
    margin: const EdgeInsets.only(bottom: 9),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    child: ListTile(
      leading: Icon(icon, color: leaf),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w800)),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.navigation_outlined, color: forest),
      onTap: () => _openNavigation(point, title),
    ),
  );

  Widget _businessCategory(IconData icon, String label) => Card(
    color: Colors.white, elevation: 0, margin: const EdgeInsets.only(bottom: 9),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
    child: ListTile(leading: Icon(icon, color: leaf), title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)), trailing: const Icon(Icons.chevron_right)),
  );

  Widget _communitySection() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
    children: [
      Text(AppText.tr("Komuniteti", "Community", "Заедница"), style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: forest)),
      const SizedBox(height: 8),
      Text(AppText.tr("Ndaj përvojat dhe bisedo me vizitorët e tjerë.", "Share experiences and connect with other visitors.", "Споделете искуства и поврзете се со други посетители."), style: const TextStyle(color: Colors.black54)),
      const SizedBox(height: 20),
      FilledButton.icon(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SafetyGuidePage())),
        icon: const Icon(Icons.health_and_safety_outlined),
        label: Text(AppText.tr("Siguria, SOS dhe raportimet", "Safety, SOS & reports", "Безбедност, SOS и пријави")),
      ),
      const SizedBox(height: 14),
      InfoCommentsSection(onSignIn: () => setState(() => tab = 5)),
    ],
  );

  Widget _sectionLanding({required IconData icon, required String title, required String description, required List<String> items, required String note}) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
    children: [
      Icon(icon, size: 48, color: leaf),
      const SizedBox(height: 12),
      Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: forest)),
      const SizedBox(height: 8),
      Text(description, style: const TextStyle(color: Colors.black54, height: 1.45)),
      const SizedBox(height: 20),
      for (final item in items)
        Card(elevation: 0, color: Colors.white, margin: const EdgeInsets.only(bottom: 9), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), child: ListTile(leading: Icon(icon, color: leaf), title: Text(item, style: const TextStyle(fontWeight: FontWeight.w700)))),
      const SizedBox(height: 10),
      Container(padding: const EdgeInsets.all(14), decoration: BoxDecoration(color: const Color(0xFFE5EFE7), borderRadius: BorderRadius.circular(14)), child: Text(note, style: const TextStyle(color: forest, height: 1.4, fontSize: 12))),
    ],
  );

  Widget _saved() => _emptyPage(Icons.bookmark_outline, AppText.tr("Vendet e ruajtura", "Saved places", "Зачувани места"), AppText.tr("Ruaj vendet që dëshiron t’i vizitosh dhe gjeji këtu.", "Save the places you want to visit and find them here.", "Зачувајте ги местата што сакате да ги посетите и најдете ги тука."));

  Widget _info() => ListView(
    padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
    children: [
      const SizedBox(height: 8),
      Center(
        child: Container(
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(27),
            boxShadow: [BoxShadow(color: forest.withOpacity(.08), blurRadius: 18, offset: const Offset(0, 7))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Image.asset('Media/app_logo.png', width: 112, height: 112, fit: BoxFit.cover),
          ),
        ),
      ),
      const SizedBox(height: 16),
      const Center(child: Text('Mali Sharr', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: forest))),
      const SizedBox(height: 5),
      Center(
        child: Text(
          AppText.tr("Udhërrëfyes turistik për Novo Sellën dhe Malin Sharr", "Tourist guide to Novo Selo and Mali Sharr", "Туристички водич за Ново Село и Мали Шар"),
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54, fontSize: 13),
        ),
      ),
      const SizedBox(height: 26),
      Text(AppText.tr("Rreth aplikacionit", "About the app", "За апликацијата"), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: forest)),
      const SizedBox(height: 9),
      Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Padding(
          padding: const EdgeInsets.all(17),
          child: Text(
            AppText.tr("Mali Sharr është një udhërrëfyes turistik digjital që ndihmon vizitorët të zbulojnë bukuritë natyrore, vendet interesante dhe përvojat lokale në Novo Sellë dhe në Malin Sharr. Aplikacioni synon të lidhë turistët me natyrën, kulturën dhe bizneset e zonës, duke i mbledhur informacionet kryesore në një vend.", "Mali Sharr is a digital tourist guide that helps visitors discover natural beauty, interesting places and local experiences in Novo Selo and the Mali Sharr region. The app aims to connect tourists with nature, culture and local businesses by bringing essential information together in one place.", "Мали Шар е дигитален туристички водич кој им помага на посетителите да ги откријат природните убавини, интересните места и локалните доживувања во Ново Село и регионот на Мали Шар. Апликацијата има цел да ги поврзе туристите со природата, културата и локалните бизниси, собирајќи ги најважните информации на едно место."),
            style: TextStyle(fontSize: 14, height: 1.55, color: Color(0xFF405047)),
          ),
        ),
      ),
      const SizedBox(height: 22),
      Text(AppText.tr("Informacioni i zhvilluesit", "Developer information", "Информации за развивачот"), style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: forest)),
      const SizedBox(height: 9),
      Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: Column(
          children: [
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(0xFFE5EFE7),
                child: Icon(Icons.person_outline, color: forest),
              ),
              title: Text(AppText.tr("Zhvilluesi", "Developer", "Развивач"), style: TextStyle(fontSize: 12, color: Colors.black54)),
              subtitle: Text('Ilir Jakupi', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF20342B))),
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(0xFFE5EFE7),
                child: Icon(Icons.phone_android, color: forest),
              ),
              title: Text(AppText.tr("Aplikacioni", "Application", "Апликација"), style: TextStyle(fontSize: 12, color: Colors.black54)),
              subtitle: Text(AppText.tr("Mali Sharr – Guida Turistike", "Mali Sharr – Tourist Guide", "Мали Шар – Туристички водич"), style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF20342B))),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      InfoCommentsSection(
        onSignIn: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountPage())),
      ),
      const SizedBox(height: 18),
      const Center(
        child: Text('© Mali Sharr', style: TextStyle(fontSize: 11, color: Colors.black45, letterSpacing: .5)),
      ),
    ],
  );

  Widget _emptyPage(IconData icon, String title, String message) => Center(child: Padding(
    padding: const EdgeInsets.all(30),
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 65, color: leaf),
      const SizedBox(height: 16),
      Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: forest)),
      const SizedBox(height: 8),
      Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.black54)),
    ]),
  ));

  Widget _infoTile(IconData icon, String title, String subtitle, {VoidCallback? onTap}) => Card(
    color: Colors.white, elevation: 0, child: ListTile(
      leading: Icon(icon, color: leaf), title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(subtitle), onTap: onTap,
    ),
  );

  void _detail(String title, String subtitle, IconData icon, String description) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(height: 220, decoration: BoxDecoration(borderRadius: BorderRadius.circular(22), gradient: const LinearGradient(colors: [Color(0xFF174C3B), Color(0xFF8BAE91)])), child: Icon(icon, color: Colors.white, size: 85)),
        const SizedBox(height: 20),
        Text(title, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900, color: forest)),
        const SizedBox(height: 5),
        Text(subtitle, style: const TextStyle(color: leaf, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        Text(description, style: const TextStyle(fontSize: 16, height: 1.5)),
        const SizedBox(height: 24),
        FilledButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(AppText.tr("Navigimi do të aktivizohet në versionin vijues.", "Navigation will be enabled in a future version.", "Навигацијата ќе биде овозможена во следната верзија.")))), icon: const Icon(Icons.directions), label: Text(AppText.tr("Si të shkoj atje", "How to get there", "Како да стигнете"))),
      ]),
    )));
  }

  void _chooseLanguage() {
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Padding(padding: const EdgeInsets.all(18), child: Text(AppText.tr("Zgjidh gjuhën", "Choose language", "Изберете јазик"), style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19))),
      for (final l in ['Shqip', 'English', 'Македонски'])
        ListTile(title: Text(l), trailing: language == l ? const Icon(Icons.check, color: leaf) : null, onTap: () { AppText.language = l; setState(() => language = l); Navigator.pop(ctx); }),
      const SizedBox(height: 8),
    ])));
  }
}
