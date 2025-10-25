import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import '../../../../../core/services/geocoding_service.dart';

abstract class MapLocationEvent extends Equatable {
  const MapLocationEvent();

  @override
  List<Object?> get props => [];
}

/// Initialize map with current or default location
class InitializeMapEvent extends MapLocationEvent {
  final LatLng? initialLocation;

  const InitializeMapEvent({this.initialLocation});

  @override
  List<Object?> get props => [initialLocation];
}

/// User moved the map marker
class UpdateMarkerPositionEvent extends MapLocationEvent {
  final LatLng position;

  const UpdateMarkerPositionEvent(this.position);

  @override
  List<Object?> get props => [position];
}

/// Search for a location by query
class SearchLocationEvent extends MapLocationEvent {
  final String query;

  const SearchLocationEvent(this.query);

  @override
  List<Object?> get props => [query];
}

/// User selected a search result
class SelectSearchResultEvent extends MapLocationEvent {
  final GeocodingResult result;

  const SelectSearchResultEvent(this.result);

  @override
  List<Object?> get props => [result];
}

/// Get current GPS location
class GetCurrentLocationEvent extends MapLocationEvent {
  const GetCurrentLocationEvent();
}

/// Confirm the selected location
class ConfirmLocationEvent extends MapLocationEvent {
  const ConfirmLocationEvent();
}

/// Clear search results
class ClearSearchEvent extends MapLocationEvent {
  const ClearSearchEvent();
}