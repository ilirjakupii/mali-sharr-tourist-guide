import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'advertising_page.dart';
import 'account_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MaliSharrApp());
}

const forest = Color(0xFF174C3B);
const leaf = Color(0xFF3F8064);
const paper = Color(0xFFF5F6F1);

class MaliSharrApp extends StatelessWidget {
  const MaliSharrApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mali Sharr',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: paper,
        colorScheme: ColorScheme.fromSeed(seedColor: forest),
        fontFamily: 'Roboto',
      ),
      home: const MainScreen(),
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
  String language = 'Shqip';
  final search = TextEditingController();

  final categories = const [
    (Icons.landscape_outlined, 'Natyra'),
    (Icons.hiking, 'Shtigjet'),
    (Icons.restaurant_outlined, 'Ushqimi'),
    (Icons.hotel_outlined, 'Akomodimi'),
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
            _explore(),
            _saved(),
            _info(),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDDEBE2),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Kryefaqja'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Eksploro'),
          NavigationDestination(icon: Icon(Icons.bookmark_border), selectedIcon: Icon(Icons.bookmark), label: 'Të ruajtura'),
          NavigationDestination(icon: Icon(Icons.info_outline), selectedIcon: Icon(Icons.info), label: 'Info'),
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
                const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('MALI SHARR', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.5, color: forest, fontSize: 15)),
                  Text('GUIDA TURISTIKE', style: TextStyle(fontSize: 10, letterSpacing: 1.8, color: Colors.black54)),
                ])),
                IconButton(
                  onPressed: _chooseLanguage,
                  icon: const Icon(Icons.language, color: forest),
                  tooltip: 'Gjuha',
                ),
                IconButton(
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AccountPage())),
                  icon: const Icon(Icons.account_circle_outlined, color: forest, size: 28),
                  tooltip: 'Llogaria ime',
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
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
          sliver: SliverToBoxAdapter(child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Eksploro zonën', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Color(0xFF20342B))),
              TextButton(onPressed: () => setState(() => tab = 1), child: const Text('Shiko të gjitha')),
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
              itemBuilder: (context, i) => _category(categories[i].$1, categories[i].$2),
            ),
          )),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
          sliver: SliverToBoxAdapter(child: const Text('Vendet që duhen vizituar', style: TextStyle(fontSize: 21, fontWeight: FontWeight.w800, color: Color(0xFF20342B)))),
        ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(18, 0, 18, 24),
          sliver: SliverList(
            delegate: SliverChildListDelegate([
              _placeCard('Liqeni i Bardhë', 'Peizazh alpin • 1,800 m', Icons.water, 'Një nga bukuritë natyrore të zonës së Malit Sharr.'),
              _placeCard('Novo Sellë', 'Fshat malor • Traditë', Icons.cottage_outlined, 'Zbulo fshatin, mikpritjen dhe jetën pranë natyrës.'),
              _placeCard('Lumi i fshatit', 'Natyrë • Relaks', Icons.waves, 'Rrjedhat e ujit dhe peizazhet përgjatë lumit.'),
            ]),
          ),
        ),
      ],
    );
  }

  Widget _quickAccess() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(left: 2, bottom: 12),
          child: Text('Qasje të shpejtë', style: TextStyle(
            fontSize: 19, fontWeight: FontWeight.w800, color: Color(0xFF20342B))),
        ),
        Row(children: [
          Expanded(child: _quickAction(
            icon: Icons.map_outlined, title: 'Harta turistike',
            subtitle: 'Zbulo zonën', onTap: () => _featurePage(
              'Harta turistike', Icons.map_outlined,
              'Harta interaktive e Malit Sharr do të aktivizohet në një përditësim të ardhshëm.'))),
          const SizedBox(width: 10),
          Expanded(child: _quickAction(
            icon: Icons.photo_library_outlined, title: 'Galeria',
            subtitle: 'Foto nga zona', onTap: () => _featurePage(
              'Galeria', Icons.photo_library_outlined,
              'Galeria fotografike po përgatitet. Fotografitë e vendeve turistike do të shfaqen këtu.'))),
          const SizedBox(width: 10),
          Expanded(child: _quickAction(
            icon: Icons.language, title: 'Gjuha',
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
            const Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Reklamo biznesin tënd', style: TextStyle(color: forest, fontWeight: FontWeight.w900, fontSize: 15)),
              SizedBox(height: 4),
              Text('Promovo biznesin te vizitorët e Malit Sharr.', style: TextStyle(color: Colors.black54, fontSize: 12)),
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
                child: const Text('MIRË SE VJEN', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1.8)),
              ),
              const Spacer(),
              const Text('Zbulo bukurinë\ne Malit Sharr', style: TextStyle(color: Colors.white, fontSize: 30, height: 1.12, fontWeight: FontWeight.w900)),
              const SizedBox(height: 9),
              const Text('Novo Sellë • Natyrë • Aventurë', style: TextStyle(color: Colors.white, fontSize: 13)),
              const SizedBox(height: 16),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: Colors.white, foregroundColor: forest),
                onPressed: () => setState(() => tab = 1),
                child: const Row(mainAxisSize: MainAxisSize.min, children: [Text('Fillo eksplorimin'), SizedBox(width: 8), Icon(Icons.arrow_forward, size: 17)]),
              ),
            ]),
          ),
        ],
      ),
    );
  }

  Widget _category(IconData icon, String title) {
    return Container(
      width: 88,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE7EAE4))),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: leaf, size: 25),
        const SizedBox(height: 7),
        Text(title, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600)),
      ]),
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
      ('Liqeni i Bardhë', 'Peizazh alpin', Icons.water),
      ('Novo Sellë', 'Fshat malor', Icons.cottage_outlined),
      ('Lumi i fshatit', 'Natyrë dhe relaks', Icons.waves),
      ('Shtigjet malore', 'Ecje dhe aventura', Icons.hiking),
      ('Pamje panoramike', 'Pika fotografike', Icons.photo_camera_outlined),
    ];
    final filtered = items.where((e) => e.$1.toLowerCase().contains(search.text.toLowerCase())).toList();
    return Column(children: [
      Padding(padding: const EdgeInsets.fromLTRB(20, 18, 20, 12), child: Row(children: [
        const Expanded(child: Text('Eksploro', style: TextStyle(fontSize: 27, fontWeight: FontWeight.w900, color: forest))),
        IconButton(onPressed: _chooseLanguage, icon: const Icon(Icons.language)),
      ])),
      Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: TextField(
        controller: search,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
          hintText: 'Kërko vende...',
          prefixIcon: const Icon(Icons.search),
          filled: true, fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        ),
      )),
      Expanded(child: ListView(padding: const EdgeInsets.all(18), children: [
        for (final e in filtered) _placeCard(e.$1, e.$2, e.$3, 'Hape për të parë më shumë informacione për këtë vend.'),
      ])),
    ]);
  }

  Widget _saved() => _emptyPage(Icons.bookmark_outline, 'Vendet e ruajtura', 'Ruaj vendet që dëshiron t’i vizitosh dhe gjeji këtu.');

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
      const Center(
        child: Text(
          'Udhërrëfyes turistik për Novo Sellën dhe Malin Sharr',
          textAlign: TextAlign.center,
          style: TextStyle(color: Colors.black54, fontSize: 13),
        ),
      ),
      const SizedBox(height: 26),
      const Text('Rreth aplikacionit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: forest)),
      const SizedBox(height: 9),
      Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Padding(
          padding: EdgeInsets.all(17),
          child: Text(
            'Mali Sharr është një udhërrëfyes turistik digjital që ndihmon vizitorët të zbulojnë bukuritë natyrore, vendet interesante dhe përvojat lokale në Novo Sellë dhe në Malin Sharr. Aplikacioni synon të lidhë turistët me natyrën, kulturën dhe bizneset e zonës, duke i mbledhur informacionet kryesore në një vend.',
            style: TextStyle(fontSize: 14, height: 1.55, color: Color(0xFF405047)),
          ),
        ),
      ),
      const SizedBox(height: 22),
      const Text('Informacioni i zhvilluesit', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: forest)),
      const SizedBox(height: 9),
      Card(
        elevation: 0,
        color: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Column(
          children: [
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(0xFFE5EFE7),
                child: Icon(Icons.person_outline, color: forest),
              ),
              title: Text('Zhvilluesi', style: TextStyle(fontSize: 12, color: Colors.black54)),
              subtitle: Text('Ilir Jakupi', style: TextStyle(fontWeight: FontWeight.w800, color: Color(0xFF20342B))),
            ),
            Divider(height: 1, indent: 16, endIndent: 16),
            ListTile(
              leading: CircleAvatar(
                backgroundColor: Color(0xFFE5EFE7),
                child: Icon(Icons.phone_android, color: forest),
              ),
              title: Text('Aplikacioni', style: TextStyle(fontSize: 12, color: Colors.black54)),
              subtitle: Text('Mali Sharr – Guida Turistike', style: TextStyle(fontWeight: FontWeight.w700, color: Color(0xFF20342B))),
            ),
          ],
        ),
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
        FilledButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Navigimi do të aktivizohet në versionin vijues.'))), icon: const Icon(Icons.directions), label: const Text('Si të shkoj atje')),
      ]),
    )));
  }

  void _chooseLanguage() {
    showModalBottomSheet(context: context, builder: (ctx) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Padding(padding: EdgeInsets.all(18), child: Text('Zgjidh gjuhën', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 19))),
      for (final l in ['Shqip', 'English', 'Македонски'])
        ListTile(title: Text(l), trailing: language == l ? const Icon(Icons.check, color: leaf) : null, onTap: () { setState(() => language = l); Navigator.pop(ctx); }),
      const SizedBox(height: 8),
    ])));
  }
}
