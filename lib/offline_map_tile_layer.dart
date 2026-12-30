import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_map_mbtiles/flutter_map_mbtiles.dart';
import 'package:path_provider/path_provider.dart';

/// Displays the bundled Mali Sharr MBTiles map when it is available.
/// The online OSM layer remains a fallback until the offline map package is added.
class OfflineMapTileLayer extends StatefulWidget {
  const OfflineMapTileLayer({super.key});

  @override
  State<OfflineMapTileLayer> createState() => _OfflineMapTileLayerState();
}

class _OfflineMapTileLayerState extends State<OfflineMapTileLayer> {
  MbTilesTileProvider? _offlineProvider;

  @override
  void initState() {
    super.initState();
    _prepareOfflineMap();
  }

  Future<void> _prepareOfflineMap() async {
    try {
      final asset = await rootBundle.load('assets/maps/mali_sharr.mbtiles');
      final directory = await getApplicationSupportDirectory();
      final file = File('${directory.path}/mali_sharr.mbtiles');
      final bytes = asset.buffer.asUint8List(
        asset.offsetInBytes,
        asset.lengthInBytes,
      );

      if (!await file.exists() || await file.length() != bytes.length) {
        await file.writeAsBytes(bytes, flush: true);
      }

      final provider = MbTilesTileProvider.fromPath(path: file.path);
      if (!mounted) {
        provider.dispose();
        return;
      }
      setState(() => _offlineProvider = provider);
    } catch (_) {
      // No bundled MBTiles file yet: keep the existing online map available.
    }
  }

  @override
  void dispose() {
    _offlineProvider?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = _offlineProvider;
    if (provider != null) {
      return TileLayer(tileProvider: provider);
    }
    return TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      userAgentPackageName: 'com.malisharr.touristguide',
    );
  }
}
