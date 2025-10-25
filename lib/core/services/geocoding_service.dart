import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import '../constants/map_constants.dart';

/// Represents a geocoding result with address details and coordinates.
class GeocodingResult {
  /// The full display name of the location.
  final String displayName;

  /// The road name, if available.
  final String? road;

  /// The suburb or neighborhood name, if available.
  final String? suburb;

  /// The city, town, or village name, if available.
  final String? city;

  /// The state or province name, if available.
  final String? state;

  /// The postal code, if available.
  final String? postcode;

  /// The country name, if available.
  final String? country;

  /// The geographic coordinates of the location.
  final LatLng coordinates;

  GeocodingResult({
    required this.displayName,
    this.road,
    this.suburb,
    this.city,
    this.state,
    this.postcode,
    this.country,
    required this.coordinates,
  });

  /// Creates a [GeocodingResult] from JSON data returned by the Nominatim API.
  factory GeocodingResult.fromJson(Map<String, dynamic> json) {
    final address = json['address'] as Map<String, dynamic>?;
    return GeocodingResult(
      displayName: json['display_name'] ?? '',
      road: address?['road'],
      suburb: address?['suburb'] ?? address?['neighbourhood'],
      city: address?['city'] ?? address?['town'] ?? address?['village'],
      state: address?['state'],
      postcode: address?['postcode'],
      country: address?['country'],
      coordinates: LatLng(
        double.parse(json['lat']?.toString() ?? '0'),
        double.parse(json['lon']?.toString() ?? '0'),
      ),
    );
  }

  /// Gets the first address line, combining road and suburb if available.
  String get addressLine1 {
    final parts = <String>[];
    if (road != null) parts.add(road!);
    if (suburb != null && road != suburb) parts.add(suburb!);
    return parts.isNotEmpty ? parts.join(', ') : displayName;
  }

  /// Gets the city name with fallback to suburb or state.
  String get cityName => city ?? suburb ?? state ?? 'Unknown';

  /// Gets the state name with fallback.
  String get stateName => state ?? 'Unknown';

  /// Gets the postal code, or empty string if not available.
  String get postalCode => postcode ?? '';

  /// Gets the country name with fallback to 'Nepal'.
  String get countryName => country ?? 'Nepal';
}

/// Service for geocoding operations using the Nominatim API.
class GeocodingService {
  /// HTTP client for making API requests.
  final http.Client _client;

  /// Tracks the time of the last API request for rate limiting.
  DateTime? _lastRequestTime;

  GeocodingService({http.Client? client}) : _client = client ?? http.Client();

  /// Enforces Nominatim API rate limit of one request per second.
  Future<void> _enforceRateLimit() async {
    if (_lastRequestTime != null) {
      final timeSinceLastRequest = DateTime.now().difference(_lastRequestTime!);
      if (timeSinceLastRequest < MapConstants.apiRateLimit) {
        final waitTime = MapConstants.apiRateLimit - timeSinceLastRequest;
        await Future.delayed(waitTime);
      }
    }
    _lastRequestTime = DateTime.now();
  }

  /// Performs reverse geocoding to convert coordinates to an address.
  Future<GeocodingResult?> reverseGeocode(LatLng location) async {
    try {
      await _enforceRateLimit();
      final url =
          Uri.parse(
            '${MapConstants.nominatimBaseUrl}${MapConstants.reverseGeocodeEndpoint}',
          ).replace(
            queryParameters: {
              'lat': location.latitude.toString(),
              'lon': location.longitude.toString(),
              'format': 'json',
              'addressdetails': '1',
              'zoom': '18',
            },
          );

      final response = await _client.get(
        url,
        headers: {
          'User-Agent': MapConstants.userAgent,
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return GeocodingResult.fromJson(data);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Performs forward geocoding to search for addresses or places.
  Future<List<GeocodingResult>> searchLocation(String query) async {
    if (query.trim().isEmpty) return [];

    try {
      await _enforceRateLimit();
      final url =
          Uri.parse(
            '${MapConstants.nominatimBaseUrl}${MapConstants.searchEndpoint}',
          ).replace(
            queryParameters: {
              'q': query,
              'format': 'json',
              'addressdetails': '1',
              'limit': MapConstants.searchResultLimit.toString(),
              'countrycodes': 'np',
            },
          );

      final response = await _client.get(
        url,
        headers: {
          'User-Agent': MapConstants.userAgent,
          'Accept': 'application/json',
        },
      );

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return data.map((item) => GeocodingResult.fromJson(item)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Performs reverse geocoding with a fallback result if the API call fails.
  Future<GeocodingResult> reverseGeocodeWithFallback(LatLng location) async {
    final result = await reverseGeocode(location);
    return result ??
        GeocodingResult(
          displayName:
              'Location: ${location.latitude.toStringAsFixed(4)}, ${location.longitude.toStringAsFixed(4)}',
          city: 'Unknown',
          state: 'Unknown',
          country: 'Nepal',
          coordinates: location,
        );
  }

  /// Closes the HTTP client to free resources.
  void dispose() {
    _client.close();
  }
}
