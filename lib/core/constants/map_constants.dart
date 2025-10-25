import 'package:latlong2/latlong.dart';

/// Provides constant values and configuration settings for map-related functionality,
/// including default locations, zoom levels, API endpoints, and map tile providers.
class MapConstants {
  MapConstants._();

  /// Default geographic coordinates for Kathmandu, Nepal.
  static const double defaultLatitude = 27.7172;
  static const double defaultLongitude = 85.3240;
  static const LatLng defaultLocation = LatLng(defaultLatitude, defaultLongitude);

  /// Zoom level configurations for map display.
  static const double minZoom = 5.0;
  static const double maxZoom = 18.0;
  static const double defaultZoom = 15.0;
  static const double cityZoom = 12.0;
  static const double streetZoom = 16.0;

  /// Base URL and endpoints for Nominatim (OpenStreetMap geocoding service).
  static const String nominatimBaseUrl = 'https://nominatim.openstreetmap.org';
  static const String reverseGeocodeEndpoint = '/reverse';
  static const String searchEndpoint = '/search';

  /// Required User-Agent header for Nominatim API requests to comply with OSM usage policy.
  /// Must include app name, version, and contact information.
  static const String userAgent = 'Dripmandu/1.0.0 (Flutter; Android; com.ecommerce.quickcart)';

  /// Android package name used for map-related integrations.
  static const String packageName = 'com.ecommerce.quickcart';

  /// Rate limiting and debounce durations to prevent API abuse.
  static const Duration geocodingDebounce = Duration(milliseconds: 500);
  static const Duration apiRateLimit = Duration(seconds: 1);

  /// Primary and alternative map tile server URLs for rendering map tiles.
  static const String mapTileUrl = 'https://tile.openstreetmap.org/{z}/{x}/{y}.png';
  static const String mapTileUrlAlt = 'https://c.tile.opentopomap.org/{z}/{x}/{y}.png';
  static const String osmFranceTileUrl = 'https://a.tile.openstreetmap.fr/osmfr/{z}/{x}/{y}.png';
  static const String cartoDBTileUrl = 'https://a.basemaps.cartocdn.com/rastertiles/voyager/{z}/{x}/{y}.png';

  /// Attribution text required for OpenStreetMap data usage.
  static const String attribution = '© OpenStreetMap contributors';

  /// Marker icon positioning and sizing configurations.
  static const double markerSize = 40.0;
  static const double markerAnchorX = 0.5;
  static const double markerAnchorY = 1.0;

  /// Search result and debounce settings for location search functionality.
  static const int searchResultLimit = 5;
  static const Duration searchDebounce = Duration(milliseconds: 300);

  /// Location accuracy and update thresholds for geolocation services.
  static const double desiredAccuracy = 100.0;
  static const double locationUpdateMinDistance = 10.0;

  /// Maximum delivery radius in kilometers for location-based services.
  static const double deliveryRadiusKm = 20.0;
}