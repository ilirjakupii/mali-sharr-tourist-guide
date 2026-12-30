# Offline Mali Sharr map

Place the generated raster MBTiles database at `assets/maps/mali_sharr.mbtiles`.

The Flutter app copies this database into its application-support directory on first launch and reads map tiles locally. The binary map database is intentionally not included yet; the app uses OpenStreetMap online tiles until the regional MBTiles package is generated and added here.

The map package must cover Novo Selo and the Mali Sharr tourist area. Include suitable zoom levels for village roads, mountain paths and landmarks. Respect OpenStreetMap attribution and the tile/data licensing terms.
