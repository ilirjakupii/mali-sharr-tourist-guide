import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

import 'app_text.dart';

const Color _navForest = Color(0xFF174C3B);

class NavigationPage extends StatefulWidget {
  final LatLng? destination;
  final String destinationName;

  const NavigationPage({
    super.key,
    this.destination,
    this.destinationName = '',
  });

  @override
  State<NavigationPage> createState() => _NavigationPageState();
}

class _NavigationPageState extends State<NavigationPage> {
  final MapController _mapController = MapController();
  StreamSubscription<Position>? _positionSubscription;
  Timer? _searchDebounce;
  int _searchRequestId = 0;
  int _routeRequestId = 0;
  LatLng? _currentPosition;
  double _currentHeading = 0;
  double? _currentAltitude;
  double _currentSpeed = 0;
  double? _offRouteMeters;
  int _offRouteReadings = 0;
  bool _offRouteWarning = false;
  List<LatLng> _routePoints = [];
  List<List<LatLng>> _alternatives = [];
  List<double> _altDistances = [], _altDurations = [];
  int _selectedAlt = 0;
  LatLng? _target;
  String _targetName = '';
  final TextEditingController _search = TextEditingController();
  List<Map<String,dynamic>> _results = [];
  bool _searching = false;
  double? _distanceMeters;
  double? _durationSeconds;
  bool _loading = true;
  bool _walking = true;
  bool _manualRoute = false;
  bool _navigationActive = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _target = widget.destination;
    _targetName = widget.destinationName;
    WidgetsBinding.instance.addPostFrameCallback((_) => _startNavigation());
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _searchDebounce?.cancel();
    _searchRequestId++;
    _routeRequestId++;
    _search.dispose();
    _mapController.dispose();
    super.dispose();
  }

  Future<void> _startManualRoute() async {
    if (_currentPosition == null) await _getPositionOnly();
    if (!mounted || _currentPosition == null) return;
    final here = _currentPosition!;
    setState(() {
      _manualRoute = true; _routePoints = [here];
      _alternatives = []; _altDistances = []; _altDurations = [];
      _distanceMeters = 0; _durationSeconds = 0; _error = null; _loading = false;
    });
    _mapController.move(here, 15);
  }

  void _addManualPoint(LatLng point) {
    if (!_manualRoute || _routePoints.isEmpty) return;
    setState(() {
      _routePoints = [..._routePoints, point];
      _distanceMeters = _manualDistance(_routePoints);
      _durationSeconds = (_distanceMeters! / 1000 / 4.5) * 3600;
    });
  }

  double _manualDistance(List<LatLng> points) {
    final calculator = const Distance();
    var total = 0.0;
    for (var i = 1; i < points.length; i++) {
      total += calculator.as(LengthUnit.Meter, points[i - 1], points[i]);
    }
    return total;
  }

  void _finishManualRoute() {
    if (!_manualRoute || _routePoints.isEmpty) return;
    final finishedPoints = List<LatLng>.from(_routePoints);
    if (_target != null && finishedPoints.last != _target) finishedPoints.add(_target!);
    if (finishedPoints.length < 2) {
      setState(() => _error = AppText.tr(
        'Shto të paktën një pikë tjetër në hartë para përfundimit.',
        'Add at least one more point on the map before finishing.',
        'Додадете барем уште една точка на мапата пред да завршите.',
      ));
      return;
    }
    final distance = _manualDistance(finishedPoints);
    setState(() {
      _routePoints = finishedPoints; _distanceMeters = distance;
      _durationSeconds = (distance / 1000 / 4.5) * 3600;
      _manualRoute = false; _error = null;
    });
    _mapController.fitCamera(CameraFit.bounds(
      bounds: LatLngBounds.fromPoints(finishedPoints),
      padding: const EdgeInsets.fromLTRB(48, 130, 48, 190),
    ));
  }

  Future<void> _getPositionOnly() async {
    if (!mounted) return;
    setState(() { _loading = true; _error = null; });
    try {
      if (!await Geolocator.isLocationServiceEnabled()) {
        throw Exception(AppText.tr('Aktivizo GPS-in në telefon dhe provo përsëri.','Turn on your phone location service and try again.','Вклучете ја локацијата на телефонот и обидете се повторно.'));
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        throw Exception(AppText.tr('Lejo qasjen në lokacion për aplikacionin Mali Sharr.','Allow location access for the Mali Sharr app.','Дозволете пристап до локацијата за апликацијата Mali Sharr.'));
      }
      final p = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.high));
      if (!mounted) return;
      final here = LatLng(p.latitude, p.longitude);
      setState(() { _currentPosition = here; _loading = false; _error = null; });
      _mapController.move(here, 13);
      await _positionSubscription?.cancel();
      _positionSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high, distanceFilter: 10),
      ).listen((p) {
        if (mounted) setState(() => _currentPosition = LatLng(p.latitude, p.longitude));
      });
    } catch (e) {
      if (mounted) setState(() { _loading = false; _error = e.toString().replaceFirst('Exception: ', ''); });
    }
  }

  void _searchForPlace(String q) {
    _searchDebounce?.cancel();
    final id = ++_searchRequestId;
    if (q.trim().length < 3) {
      setState(() { _results = []; _searching = false; });
      return;
    }
    setState(() => _searching = true);
    _searchDebounce = Timer(const Duration(milliseconds: 900), () => _performPlaceSearch(q, id));
  }

  Future<void> _performPlaceSearch(String q, int id) async {
    try {
      final uri = Uri.https('nominatim.openstreetmap.org', '/search', {'q': q.trim(), 'format': 'jsonv2', 'limit': '6'});
      final response = await http.get(uri, headers: const {
        'User-Agent': 'MaliSharrTouristGuide/1.0', 'Accept-Language': 'sq,en,mk',
      }).timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) throw Exception('Search service unavailable');
      final data = jsonDecode(response.body) as List<dynamic>;
      if (!mounted || id != _searchRequestId) return;
      setState(() => _results = data.cast<Map<String, dynamic>>());
    } catch (_) {
      if (mounted && id == _searchRequestId) setState(() => _results = []);
    } finally {
      if (mounted && id == _searchRequestId) setState(() => _searching = false);
    }
  }

  void _choosePlace(Map<String,dynamic> place) {
    final p=LatLng(double.parse(place['lat'].toString()),double.parse(place['lon'].toString()));
    final name=(place['display_name']??'').toString().split(',').take(3).join(',');
    _searchDebounce?.cancel();
    _searchRequestId++;
    setState(() {
      _target = p; _targetName = name; _search.text = name; _results = [];
      _routePoints = []; _alternatives = []; _altDistances = []; _altDurations = [];
    });
    _mapController.move(p,14);
    _startNavigation();
  }

  void _chooseMapPoint(LatLng p) {
    if(_manualRoute){_addManualPoint(p);return;}
    _searchDebounce?.cancel();
    _searchRequestId++;
    setState(() {
      _target = p;
      _targetName = AppText.tr('Pika e zgjedhur në hartë','Map point selected','Избрана точка на мапата');
      _search.text = _targetName; _results = [];
      _routePoints = []; _alternatives = []; _altDistances = []; _altDurations = [];
    });
    _startNavigation();
  }

  void _beginNavigation() {
    if (_routePoints.length < 2) return;
    setState(() => _navigationActive = true);
    final here = _currentPosition;
    if (here != null) _mapController.move(here, 16);
  }

  void _stopNavigation() {
    setState(() => _navigationActive = false);
  }

  Future<void> _startNavigation() async {
    if (_manualRoute) return;
    final requestId = ++_routeRequestId;
    if (_target == null) { await _getPositionOnly(); return; }
    if (!mounted) return;
    setState(() {
      _loading = true; _error = null; _navigationActive = false;
      _routePoints = []; _alternatives = []; _altDistances = []; _altDurations = [];
      _distanceMeters = null; _durationSeconds = null; _selectedAlt = 0;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception(AppText.tr(
          "Aktivizo GPS-in në telefon dhe provo përsëri.",
          "Turn on your phone's location service and try again.",
          "Вклучете ја локацијата на телефонот и обидете се повторно.",
        ));
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        throw Exception(AppText.tr(
          "Aplikacioni ka nevojë për leje të lokacionit për të nisur navigimin.",
          "Location permission is required to start navigation.",
          "Потребна е дозвола за локација за да започне навигацијата.",
        ));
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      final origin = LatLng(position.latitude, position.longitude);
      final destination = _target;
      if (destination == null) return;
      if (!mounted) return;
      setState(() => _currentPosition = origin);
      _mapController.move(origin, 13);

      late List<LatLng> points;
      late double distanceMeters;
      late double durationSeconds;

      if (_walking) {
        // Valhalla pedestrian routing follows mapped footpaths and trails.
        final request = {
          "locations": [
            {"lat": origin.latitude, "lon": origin.longitude},
            {"lat": destination.latitude, "lon": destination.longitude}
          ],
          "costing": "pedestrian",
          "units": "kilometers",
          "directions_type": "instructions", "alternates": 2
        };
        final url = Uri.https('valhalla1.openstreetmap.de', '/route');
        // Valhalla's route endpoint accepts a JSON POST request.
        final response = await http.post(
          url,
          headers: const {'Content-Type': 'application/json'},
          body: jsonEncode(request),
        ).timeout(const Duration(seconds: 35));
        if (!mounted || requestId != _routeRequestId) return;
        if (response.statusCode != 200) {
          String message = AppText.tr(
            "Shërbimi i navigimit në këmbë nuk u përgjigj. Provo përsëri.",
            "The walking route service did not respond. Please try again.",
            "Услугата за пешачка навигација не одговори. Обидете се повторно.",
          );
          try {
            final errorData = jsonDecode(response.body) as Map<String, dynamic>;
            final detail = errorData['error'] ?? errorData['status_message'];
            if (detail != null) message = detail.toString();
          } catch (_) {}
          throw Exception(message);
        }
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final trip = data['trip'] as Map<String, dynamic>?;
        if (trip == null) {
          throw Exception(AppText.tr(
            "Nuk u gjet itinerari për këtë destinacion.",
            "No route was returned for this destination.",
            "Не беше добиена рута до оваа дестинација.",
          ));
        }
        final legs = trip['legs'] as List<dynamic>?;
        if (legs == null || legs.isEmpty) {
          final detail = trip?['status_message'] ?? data['error'];
          throw Exception(detail?.toString() ?? AppText.tr(
            "Nuk u gjet shteg për këmbësorë deri te ky destinacion.",
            "No pedestrian path was found to this destination.",
            "Не беше пронајдена пешачка патека до оваа дестинација.",
          ));
        }
        points = [];
        _alternatives = []; _altDistances = []; _altDurations = [];
        final candidates = <Map<String,dynamic>>[trip];
        if(data['alternates'] is List){ for(final a in data['alternates']) { if(a is Map<String,dynamic>) candidates.add(a['trip'] is Map<String,dynamic> ? a['trip'] as Map<String,dynamic> : a); } }
        for(final candidate in candidates){
          final candidateLegs=candidate['legs'] as List<dynamic>?; if(candidateLegs==null)continue;
          final candidatePoints=<LatLng>[];
          for(final item in candidateLegs){final shape=(item as Map<String,dynamic>)['shape'] as String?;if(shape!=null&&shape.isNotEmpty)candidatePoints.addAll(_decodePolyline6(shape));}
          final summary=candidate['summary'] as Map<String,dynamic>?;
          if(candidatePoints.isNotEmpty&&summary!=null){_alternatives.add(candidatePoints);_altDistances.add((summary['length'] as num).toDouble()*1000);_altDurations.add((summary['time'] as num).toDouble());}
        }
        if(_alternatives.isNotEmpty){points=_alternatives.first;distanceMeters=_altDistances.first;durationSeconds=_altDurations.first;}
        if (points.isEmpty) {
          throw Exception(AppText.tr(
            "Nuk u morën koordinatat e shtegut. Provo përsëri.",
            "The walking route did not contain usable path coordinates. Try again.",
            "Пешачката рута нема употребливи координати. Обидете се повторно.",
          ));
        }
        final summary = trip!['summary'] as Map<String, dynamic>;
        distanceMeters = (summary['length'] as num).toDouble() * 1000;
        durationSeconds = (summary['time'] as num).toDouble();
      } else {
        final url = Uri.parse(
          'https://router.project-osrm.org/route/v1/driving/'
          '${origin.longitude},${origin.latitude};'
          '${destination.longitude},${destination.latitude}'
          '?overview=full&geometries=geojson&alternatives=true',
        );
        final response = await http.get(url).timeout(const Duration(seconds: 25));
        if (!mounted || requestId != _routeRequestId) return;
        if (response.statusCode != 200) {
          throw Exception(AppText.tr(
            "Shërbimi i rrugëve nuk u përgjigj. Provo përsëri.",
            "The route service did not respond. Please try again.",
            "Услугата за рути не одговори. Обидете се повторно.",
          ));
        }
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final routes = data['routes'] as List<dynamic>;
        if (routes.isEmpty) {
          throw Exception(AppText.tr(
            "Nuk u gjet rrugë e përshtatshme për këtë destinacion.",
            "No suitable road route was found for this destination.",
            "Не беше пронајдена соодветна патна рута до оваа дестинација.",
          ));
        }
        _alternatives=[];_altDistances=[];_altDurations=[];
        for(final item in routes){final route=item as Map<String,dynamic>;final geometry=route['geometry']['coordinates'] as List<dynamic>;final rp=geometry.map((point){final pair=point as List<dynamic>;return LatLng((pair[1] as num).toDouble(),(pair[0] as num).toDouble());}).toList();_alternatives.add(rp);_altDistances.add((route['distance'] as num).toDouble());_altDurations.add((route['duration'] as num).toDouble());}
        points=_alternatives.first;distanceMeters=_altDistances.first;durationSeconds=_altDurations.first;
      }

      if (!mounted) return;
      setState(() {
        _routePoints = points;
        _selectedAlt = 0;
        _distanceMeters = distanceMeters;
        _durationSeconds = durationSeconds;
        _loading = false;
      });
      if (points.isNotEmpty) {
        _mapController.fitCamera(
          CameraFit.bounds(
            bounds: LatLngBounds.fromPoints(points),
            padding: const EdgeInsets.fromLTRB(48, 130, 48, 190),
          ),
        );
      }

      await _positionSubscription?.cancel();
      _positionSubscription = Geolocator.getPositionStream(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          distanceFilter: 10,
        ),
      ).listen((updated) {
        if (!mounted) return;
        final updatedPoint = LatLng(updated.latitude, updated.longitude);
        final speed = updated.speed.isFinite && updated.speed > 0 ? updated.speed : 0.0;
        double? distanceFromRoute;
        if (_navigationActive && _routePoints.length > 1) {
          distanceFromRoute = _distanceToNearestRoutePoint(updatedPoint, _routePoints);
        }
        setState(() {
          _currentPosition = updatedPoint;
          _currentAltitude = updated.altitude.isFinite ? updated.altitude : _currentAltitude;
          _currentSpeed = speed;
          if (speed >= 0.8 && updated.heading.isFinite) {
            _currentHeading = updated.heading * (3.141592653589793 / 180);
          }
          if (distanceFromRoute != null) {
            _offRouteMeters = distanceFromRoute;
            if (distanceFromRoute > 60) {
              _offRouteReadings++;
              if (_offRouteReadings >= 3) _offRouteWarning = true;
            } else {
              _offRouteReadings = 0;
              _offRouteWarning = false;
            }
          }
        });
        if (_navigationActive) _mapController.move(updatedPoint, 16);
      });
    } catch (e) {
      if (!mounted || requestId != _routeRequestId) return;
      setState(() { _loading = false; _error = e.toString().replaceFirst('Exception: ', ''); });
    }
  }

  double _distanceToNearestRoutePoint(LatLng point, List<LatLng> route) {
    final calculator = const Distance();
    var nearest = double.infinity;
    for (final routePoint in route) {
      final distance = calculator.as(LengthUnit.Meter, point, routePoint);
      if (distance < nearest) nearest = distance;
    }
    return nearest;
  }

  List<LatLng> _decodePolyline6(String encoded) {
    final points = <LatLng>[];
    var index = 0;
    var latitude = 0;
    var longitude = 0;

    int readValue() {
      var result = 0;
      var shift = 0;
      int chunk;
      do {
        if (index >= encoded.length) {
          throw const FormatException('Invalid encoded route geometry');
        }
        chunk = encoded.codeUnitAt(index++) - 63;
        result |= (chunk & 0x1f) << shift;
        shift += 5;
      } while (chunk >= 0x20);
      return (result & 1) != 0 ? ~(result >> 1) : (result >> 1);
    }

    while (index < encoded.length) {
      latitude += readValue();
      longitude += readValue();
      points.add(LatLng(latitude / 1000000, longitude / 1000000));
    }
    return points;
  }

  String _formatDistance(double meters) {
    if (meters >= 1000) return '${(meters / 1000).toStringAsFixed(1)} km';
    return '${meters.round()} m';
  }

  String _formatDuration(double seconds) {
    final minutes = (seconds / 60).round();
    if (minutes >= 60) {
      final hours = minutes ~/ 60;
      final remaining = minutes % 60;
      return '${hours} h ${remaining} min';
    }
    return '$minutes min';
  }

  Widget _navigationMetric(IconData icon, String value, String label) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 19, color: _navForest),
        const SizedBox(height: 3),
        Text(value, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 13)),
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.black54)),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: Text(AppText.tr("Navigimi", "Navigation", "Навигација")),
      ),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              onTap: (_, point) => _chooseMapPoint(point),
              initialCenter: _currentPosition ?? const LatLng(41.93,20.91),
              initialZoom: 11,
              minZoom: 5,
              maxZoom: 19,
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.malisharr.touristguide',
              ),
              if (_alternatives.isNotEmpty && !_manualRoute)
                PolylineLayer(polylines: [for(var i=0;i<_alternatives.length;i++) Polyline(points:_alternatives[i],strokeWidth:i==_selectedAlt?6:4,color:i==_selectedAlt?_navForest:Colors.blueGrey.withOpacity(.55))])
              else if (_routePoints.isNotEmpty)
                PolylineLayer(polylines:[Polyline(points:_routePoints,strokeWidth:6,color:_navForest)]),
              MarkerLayer(
                markers: [
                  if (_target != null) Marker(
                    point: _target!,
                    width: 48,
                    height: 48,
                    child: const Icon(Icons.location_on, color: Colors.red, size: 42),
                  ),
                  if (_currentPosition != null)
                    Marker(
                      point: _currentPosition!,
                      width: 42,
                      height: 42,
                      child: _navigationActive
                          ? Transform.rotate(
                              angle: _currentHeading,
                              child: const Icon(Icons.navigation, color: Colors.blue, size: 38,
                                shadows: [Shadow(color: Colors.white, blurRadius: 5)]),
                            )
                          : Container(
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 3),
                                boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 5)],
                              ),
                            ),
                    ),
                ],
              ),
              RichAttributionWidget(
                attributions: [
                  TextSourceAttribution('© OpenStreetMap contributors'),
                ],
              ),
            ],
          ),
          if (_navigationActive)
            Positioned(
              left: 14,
              right: 14,
              top: 14,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    elevation: 4,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _navigationMetric(Icons.speed, _currentSpeed < 0.5 ? '0.0 km/h' : '${(_currentSpeed * 3.6).toStringAsFixed(1)} km/h',
                            AppText.tr('Shpejtësia', 'Speed', 'Брзина')),
                          _navigationMetric(Icons.terrain, _currentAltitude == null ? '—' : '${_currentAltitude!.round()} m',
                            AppText.tr('Lartësia', 'Altitude', 'Надморска висина')),
                          _navigationMetric(Icons.route, _offRouteMeters == null ? '—' : '${_offRouteMeters!.round()} m',
                            AppText.tr('Nga shtegu', 'From route', 'Од рутата')),
                        ],
                      ),
                    ),
                  ),
                  if (_offRouteWarning)
                    Card(
                      color: scheme.errorContainer,
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Icon(Icons.warning_amber_rounded, color: scheme.onErrorContainer),
                            const SizedBox(width: 9),
                            Expanded(child: Text(
                              AppText.tr('Kujdes! Duket se je larguar nga rruga e zgjedhur.',
                                'Warning! You appear to have left the selected route.',
                                'Внимание! Изгледа дека сте се оддалечиле од избраната рута.'),
                              style: TextStyle(color: scheme.onErrorContainer, fontWeight: FontWeight.w700))),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          if (!_navigationActive)
            Positioned(
              left: 14,
              right: 14,
              top: 14,
              child: Card(
              color: scheme.surface,
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppText.tr('Ku dëshiron të shkosh?','Where do you want to go?','Каде сакате да одите?'),style: const TextStyle(fontSize:17,fontWeight:FontWeight.bold)),
                    const SizedBox(height:8),
                    TextField(controller:_search,onChanged:_searchForPlace,decoration:InputDecoration(prefixIcon:const Icon(Icons.search),hintText:AppText.tr('Kërko vendin ose adresën','Search place or address','Пребарај место или адреса'),suffixIcon:_searching?const Padding(padding:EdgeInsets.all(12),child:SizedBox(width:18,height:18,child:CircularProgressIndicator(strokeWidth:2))):null,isDense:true,border:const OutlineInputBorder())),
                    if(_results.isNotEmpty) Container(constraints:const BoxConstraints(maxHeight:140),child:ListView(shrinkWrap:true,children:_results.map((p)=>ListTile(dense:true,leading:const Icon(Icons.place),title:Text((p['display_name']??'').toString(),maxLines:2,overflow:TextOverflow.ellipsis),onTap:()=>_choosePlace(p))).toList())),
                    Text(AppText.tr('Ose prek një pikë në hartë për destinacion.','Or tap a point on the map to set destination.','Или допрете точка на мапата за дестинација.'),style:Theme.of(context).textTheme.bodySmall),
                    if(_targetName.isNotEmpty) Text(_targetName,maxLines:1,overflow:TextOverflow.ellipsis),
                    const SizedBox(height:10),
                    if (!_manualRoute) SegmentedButton<bool>(
                      segments: [
                        ButtonSegment<bool>(
                          value: true,
                          icon: const Icon(Icons.directions_walk),
                          label: Text(AppText.tr("Në këmbë / Me kuaj", "On foot / Horseback", "Пеш / Со коњ")),
                        ),
                        ButtonSegment<bool>(
                          value: false,
                          icon: const Icon(Icons.directions_car),
                          label: Text(AppText.tr("Me veturë / Me ATV", "By car / ATV", "Со автомобил / ATV")),
                        ),
                      ],
                      selected: {_walking},
                      onSelectionChanged: (selection) {
                        setState(() => _walking = selection.first);
                        _startNavigation();
                      },
                    ),
                    const SizedBox(height: 8),
                    if (!_manualRoute)
                      OutlinedButton.icon(
                        onPressed: _startManualRoute,
                        icon: const Icon(Icons.edit_road),
                        label: Text(AppText.tr(
                          "Zgjidh vetë rrugën në hartë",
                          "Choose your own route on map",
                          "Изберете сопствена рута на мапата",
                        )),
                      )
                    else
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(AppText.tr(
                            "Prek hartën për të shtuar pika në rrugën tënde.",
                            "Tap the map to add points to your route.",
                            "Допрете ја мапата за да додадете точки на вашата рута.",
                          )),
                          Wrap(
                            spacing: 8,
                            children: [
                              TextButton.icon(
                                onPressed: _routePoints.length > 1
                                    ? () => setState(() {
                                        _routePoints = _routePoints.sublist(0, _routePoints.length - 1);
                                        _distanceMeters = _manualDistance(_routePoints);
                                        _durationSeconds = (_distanceMeters! / 1000 / 4.5) * 3600;
                                      })
                                    : null,
                                icon: const Icon(Icons.undo),
                                label: Text(AppText.tr("Hiq pikën", "Undo point", "Отстрани точка")),
                              ),
                              TextButton.icon(
                                onPressed: _finishManualRoute,
                                icon: const Icon(Icons.check),
                                label: Text(AppText.tr("Përfundo", "Finish", "Заврши")),
                              ),
                              TextButton.icon(
                                onPressed: () => setState(() {
                                  _routePoints = [_currentPosition!];
                                  _distanceMeters = 0;
                                  _durationSeconds = 0;
                                }),
                                icon: const Icon(Icons.restart_alt),
                                label: Text(AppText.tr("Rifillo", "Reset", "Ресетирај")),
                              ),
                            ],
                          ),
                        ],
                      ),
                    if(_alternatives.length>1&&!_manualRoute) Wrap(spacing:6,children:[for(var i=0;i<_alternatives.length;i++) ChoiceChip(selected:_selectedAlt==i,label:Text(AppText.tr('Rruga ${i+1}: ${_formatDistance(_altDistances[i])}','Route ${i+1}: ${_formatDistance(_altDistances[i])}','Рута ${i+1}: ${_formatDistance(_altDistances[i])}')),onSelected:(_){setState(() { _selectedAlt=i; _routePoints=_alternatives[i]; _distanceMeters=_altDistances[i]; _durationSeconds=_altDurations[i]; });_mapController.fitCamera(CameraFit.bounds(bounds:LatLngBounds.fromPoints(_routePoints),padding:const EdgeInsets.fromLTRB(48,150,48,190)));})]),
                    if (_loading)
                      Row(children: [
                        const SizedBox(width: 18, height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2)),
                        const SizedBox(width: 10),
                        Expanded(child: Text(AppText.tr(
                          "Duke llogaritur rrugën...",
                          "Calculating route...",
                          "Се пресметува рутата...",
                        ))),
                      ])
                    else if (_error != null)
                      Text(_error!, style: TextStyle(color: scheme.error))
                    else if (_distanceMeters != null && _durationSeconds != null)
                      Row(
                        children: [
                          const Icon(Icons.route, color: _navForest),
                          const SizedBox(width: 7),
                          Text(_formatDistance(_distanceMeters!),
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                          const SizedBox(width: 16),
                          const Icon(Icons.schedule, color: _navForest),
                          const SizedBox(width: 7),
                          Text(_formatDuration(_durationSeconds!),
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
          if (_error != null)
            Positioned(
              left: 14,
              right: 14,
              bottom: 20,
              child: FilledButton.icon(
                onPressed: _startNavigation,
                icon: const Icon(Icons.refresh),
                label: Text(AppText.tr("Provo përsëri", "Try again", "Обиди се повторно")),
              ),
            ),
          if (!_loading && _error == null && _routePoints.length > 1 && !_manualRoute)
            Positioned(
              left: 14,
              right: 78,
              bottom: 20,
              child: FilledButton.icon(
                onPressed: _navigationActive ? _stopNavigation : _beginNavigation,
                icon: Icon(_navigationActive ? Icons.stop_circle_outlined : Icons.navigation),
                label: Text(_navigationActive
                    ? AppText.tr("Ndalo navigimin", "Stop navigation", "Запри навигација")
                    : AppText.tr("Nis navigimin", "Start navigation", "Започни навигација")),
                style: FilledButton.styleFrom(
                  backgroundColor: _navigationActive ? Colors.red.shade700 : _navForest,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          if (!_loading && _error == null)
            Positioned(
              right: 14,
              bottom: _routePoints.length > 1 && !_manualRoute ? 88 : 20,
              child: FloatingActionButton(
                heroTag: 'navigation_my_location',
                onPressed: () {
                  final here = _currentPosition;
                  if (here != null) _mapController.move(here, 15);
                },
                child: const Icon(Icons.my_location),
              ),
            ),
        ],
      ),
    );
  }
}
