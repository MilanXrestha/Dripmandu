import 'package:flutter/widgets.dart';
import 'package:flutter_map/flutter_map.dart';
import '../constants/map_constants.dart';

/// Custom tile provider for fetching map tiles with specific headers.
class CustomTileProvider extends TileProvider {
  CustomTileProvider();

  /// Retrieves the map tile image for the given coordinates and options.
  @override
  ImageProvider getImage(TileCoordinates coordinates, TileLayer options) {
    final url = getTileUrl(coordinates, options);
    return NetworkImage(
      url,
      headers: const {
        'User-Agent': MapConstants.userAgent,
      },
    );
  }
}