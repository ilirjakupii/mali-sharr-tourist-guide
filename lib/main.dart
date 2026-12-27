import 'package:flutter/material.dart';

void main() {
  runApp(const MaliSharrApp());
}

class MaliSharrApp extends StatelessWidget {
  const MaliSharrApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mali Sharr',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF236B50),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F8F5),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF236B50),
          foregroundColor: Colors.white,
          centerTitle: false,
        ),
      ),
      home: const HomePage(),
    );
  }
}

class Place {
  final String title;
  final String subtitle;
  final String description;
  final IconData icon;

  const Place({
    required this.title,
    required this.subtitle,
    required this.description,
    required this.icon,
  });
}

const places = <Place>[
  Place(
    title: 'Fshati Novosellë',
    subtitle: 'Një fshat në zemër të Malit Sharr',
    description:
        'Zbulo Novosellën, jetën tradicionale të fshatit, natyrën dhe mikpritjen e banorëve.',
    icon: Icons.cottage_outlined,
  ),
  Place(
    title: 'Liqeni i Bardhë',
    subtitle: 'Bukuri alpine rreth 1,800 m mbi nivelin e detit',
    description:
        'Liqeni i Bardhë është një nga pikat më të veçanta natyrore të zonës. Këtu mund të planifikosh ecje dhe të shijosh peizazhin malor.',
    icon: Icons.water,
  ),
  Place(
    title: 'Lumi i Fshatit',
    subtitle: 'Uji dhe natyra e Malit Sharr',
    description:
        'Ndiq rrjedhën e lumit të fshatit dhe zbulo vendet ku bashkohen rrjedhat e ujit.',
    icon: Icons.waves,
  ),
];

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int selectedIndex = 0;

  static const sections = [
    'Faqja kryesore',
    'Vendet turistike',
    'Restorante dhe kafene',
    'Akomodim',
    'Shtigjet dhe ecje',
    'Dyqane dhe zeje',
    'Transport dhe informacione',
  ];

  static const sectionIcons = [
    Icons.home_outlined,
    Icons.landscape_outlined,
    Icons.restaurant_outlined,
    Icons.hotel_outlined,
    Icons.hiking,
    Icons.storefront_outlined,
    Icons.info_outline,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mali Sharr'),
        actions: [
          IconButton(
            tooltip: 'Gjuha',
            onPressed: () => _showLanguageInfo(context),
            icon: const Icon(Icons.language),
          ),
        ],
      ),
      drawer: NavigationDrawer(
        selectedIndex: selectedIndex,
        onDestinationSelected: (index) {
          setState(() => selectedIndex = index);
          Navigator.pop(context);
        },
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(24, 24, 24, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.terrain, size: 42, color: Color(0xFF236B50)),
                SizedBox(height: 8),
                Text(
                  'Mali Sharr',
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                Text('Udhërrëfyesi yt për Novosellën dhe malet'),
              ],
            ),
          ),
          const Divider(),
          for (var i = 0; i < sections.length; i++)
            NavigationDrawerDestination(
              icon: Icon(sectionIcons[i]),
              label: Text(sections[i]),
            ),
        ],
      ),
      body: _buildSelectedSection(),
    );
  }

  Widget _buildSelectedSection() {
    if (selectedIndex == 1) {
      return _buildPlacesPage();
    }

    if (selectedIndex == 0) {
      return _buildHomeContent();
    }

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(sectionIcons[selectedIndex], size: 54, color: Colors.green),
            const SizedBox(height: 16),
            Text(
              sections[selectedIndex],
              style: Theme.of(context).textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Kjo pjesë do të plotësohet në fazën e ardhshme të aplikacionit.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHomeContent() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFF174B39), Color(0xFF398565)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mirë se vjen në Novosellë',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                ),
              ),
              SizedBox(height: 10),
              Text(
                'Zbulo natyrën, shtigjet dhe mikpritjen e Malit Sharr.',
                style: TextStyle(color: Colors.white, fontSize: 16),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Text('Zbulo zonën', style: Theme.of(context).textTheme.titleLarge),
        const SizedBox(height: 12),
        for (final place in places.take(3))
          _PlaceCard(
            place: place,
            onTap: () => _openPlace(place),
          ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.map_outlined, color: Color(0xFF236B50)),
            title: const Text('Harta turistike'),
            subtitle: const Text('Harta interaktive do të shtohet në vijim'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => setState(() => selectedIndex = 1),
          ),
        ),
      ],
    );
  }

  Widget _buildPlacesPage() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Vendet turistike', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 8),
        const Text('Vendet që ia vlen t’i zbulosh në Novosellë dhe rrethinë.'),
        const SizedBox(height: 16),
        for (final place in places)
          _PlaceCard(place: place, onTap: () => _openPlace(place)),
      ],
    );
  }

  void _openPlace(Place place) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => PlaceDetailPage(place: place),
      ),
    );
  }

  void _showLanguageInfo(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Gjuhët'),
        content: const Text(
          'Aplikacioni është duke u përgatitur në shqip, anglisht dhe maqedonisht.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Mbyll'),
          ),
        ],
      ),
    );
  }
}

class _PlaceCard extends StatelessWidget {
  final Place place;
  final VoidCallback onTap;

  const _PlaceCard({required this.place, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          radius: 25,
          backgroundColor: const Color(0xFFE1EEE7),
          child: Icon(place.icon, color: const Color(0xFF236B50)),
        ),
        title: Text(place.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(place.subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

class PlaceDetailPage extends StatelessWidget {
  final Place place;

  const PlaceDetailPage({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(place.title)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 190,
            decoration: BoxDecoration(
              color: const Color(0xFFE1EEE7),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(place.icon, size: 76, color: const Color(0xFF236B50)),
          ),
          const SizedBox(height: 20),
          Text(place.title, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 10),
          Text(place.description, style: Theme.of(context).textTheme.bodyLarge),
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Navigimi me hartë do të shtohet në vijim.')),
              );
            },
            icon: const Icon(Icons.directions),
            label: const Text('Si të shkoj atje'),
          ),
        ],
      ),
    );
  }
}
