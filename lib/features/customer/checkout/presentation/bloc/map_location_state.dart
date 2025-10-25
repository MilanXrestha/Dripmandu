import 'package:equatable/equatable.dart';
import 'package:latlong2/latlong.dart';
import '../../../../../core/services/geocoding_service.dart';

enum MapLocationStatus {
  initial,
  loading,
  loaded,
  geocoding,
  geocoded,
  searching,
  searchResults,
  error,
}

class MapLocationState extends Equatable {
  final MapLocationStatus status;
  final LatLng? currentPosition;
  final GeocodingResult? currentAddress;
  final List<GeocodingResult> searchResults;
  final String? errorMessage;
  final bool isLoadingLocation;

  const MapLocationState({
    this.status = MapLocationStatus.initial,
    this.currentPosition,
    this.currentAddress,
    this.searchResults = const [],
    this.errorMessage,
    this.isLoadingLocation = false,
  });

  MapLocationState copyWith({
    MapLocationStatus? status,
    LatLng? currentPosition,
    GeocodingResult? currentAddress,
    List<GeocodingResult>? searchResults,
    String? errorMessage,
    bool? isLoadingLocation,
  }) {
    return MapLocationState(
      status: status ?? this.status,
      currentPosition: currentPosition ?? this.currentPosition,
      currentAddress: currentAddress ?? this.currentAddress,
      searchResults: searchResults ?? this.searchResults,
      errorMessage: errorMessage ?? this.errorMessage,
      isLoadingLocation: isLoadingLocation ?? this.isLoadingLocation,
    );
  }

  bool get hasAddress => currentAddress != null;
  bool get hasSearchResults => searchResults.isNotEmpty;

  @override
  List<Object?> get props => [
    status,
    currentPosition,
    currentAddress,
    searchResults,
    errorMessage,
    isLoadingLocation,
  ];
}