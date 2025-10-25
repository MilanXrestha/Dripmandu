import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:latlong2/latlong.dart';
import '../../../../../core/services/geocoding_service.dart';
import '../../../../../core/services/location_service.dart';
import '../../../../../core/constants/map_constants.dart';
import 'map_location_event.dart';
import 'map_location_state.dart';

class MapLocationBloc extends Bloc<MapLocationEvent, MapLocationState> {
  final LocationService locationService;
  final GeocodingService geocodingService;
  Timer? _debounceTimer;

  MapLocationBloc({
    required this.locationService,
    required this.geocodingService,
  }) : super(const MapLocationState()) {
    on<InitializeMapEvent>(_onInitialize);
    on<UpdateMarkerPositionEvent>(_onUpdateMarkerPosition);
    on<SearchLocationEvent>(_onSearchLocation);
    on<SelectSearchResultEvent>(_onSelectSearchResult);
    on<GetCurrentLocationEvent>(_onGetCurrentLocation);
    on<ConfirmLocationEvent>(_onConfirmLocation);
    on<ClearSearchEvent>(_onClearSearch);
    // Internal events for async operations
    on<_UpdateAddressEvent>(_onUpdateAddress);
    on<_UpdateAddressErrorEvent>(_onUpdateAddressError);
  }

  Future<void> _onInitialize(
      InitializeMapEvent event,
      Emitter<MapLocationState> emit,
      ) async {
    emit(state.copyWith(
      status: MapLocationStatus.loading,
      isLoadingLocation: true,
    ));

    try {
      LatLng position;

      if (event.initialLocation != null) {
        position = event.initialLocation!;
        
      } else {
        
        position = await locationService.getCurrentLocationOrDefault();
      }

      emit(state.copyWith(
        status: MapLocationStatus.loaded,
        currentPosition: position,
        isLoadingLocation: false,
      ));

      // Trigger reverse geocoding
      add(UpdateMarkerPositionEvent(position));
    } catch (e) {
      
      emit(state.copyWith(
        status: MapLocationStatus.error,
        errorMessage: 'Failed to initialize map: $e',
        currentPosition: MapConstants.defaultLocation,
        isLoadingLocation: false,
      ));
    }
  }

  Future<void> _onUpdateMarkerPosition(
      UpdateMarkerPositionEvent event,
      Emitter<MapLocationState> emit,
      ) async {
    // Cancel any pending debounce timer
    _debounceTimer?.cancel();

    // Update position immediately
    emit(state.copyWith(
      currentPosition: event.position,
      status: MapLocationStatus.geocoding,
    ));

    // Use debounce for geocoding to avoid too many requests
    _debounceTimer = Timer(MapConstants.geocodingDebounce, () async {
      if (!isClosed) {
        try {
          

          final address = await geocodingService.reverseGeocodeWithFallback(
            event.position,
          );

          // Use internal event to update address
          if (!isClosed) {
            add(_UpdateAddressEvent(address));
          }
        } catch (e) {
          
          if (!isClosed) {
            add(_UpdateAddressErrorEvent('Failed to get address: $e'));
          }
        }
      }
    });
  }

  void _onUpdateAddress(
      _UpdateAddressEvent event,
      Emitter<MapLocationState> emit,
      ) {
    if (!isClosed) {
      emit(state.copyWith(
        status: MapLocationStatus.geocoded,
        currentAddress: event.address,
      ));
    }
  }

  void _onUpdateAddressError(
      _UpdateAddressErrorEvent event,
      Emitter<MapLocationState> emit,
      ) {
    if (!isClosed) {
      emit(state.copyWith(
        status: MapLocationStatus.error,
        errorMessage: event.error,
      ));
    }
  }

  Future<void> _onSearchLocation(
      SearchLocationEvent event,
      Emitter<MapLocationState> emit,
      ) async {
    if (event.query.trim().isEmpty) {
      emit(state.copyWith(
        searchResults: [],
        status: MapLocationStatus.loaded,
      ));
      return;
    }

    emit(state.copyWith(status: MapLocationStatus.searching));

    try {
      

      final results = await geocodingService.searchLocation(event.query);

      if (!isClosed) {
        emit(state.copyWith(
          status: MapLocationStatus.searchResults,
          searchResults: results,
        ));
      }
    } catch (e) {
      
      if (!isClosed) {
        emit(state.copyWith(
          status: MapLocationStatus.error,
          errorMessage: 'Search failed: $e',
          searchResults: [],
        ));
      }
    }
  }

  Future<void> _onSelectSearchResult(
      SelectSearchResultEvent event,
      Emitter<MapLocationState> emit,
      ) async {
    

    emit(state.copyWith(
      currentPosition: event.result.coordinates,
      currentAddress: event.result,
      searchResults: [],
      status: MapLocationStatus.geocoded,
    ));
  }

  Future<void> _onGetCurrentLocation(
      GetCurrentLocationEvent event,
      Emitter<MapLocationState> emit,
      ) async {
    emit(state.copyWith(isLoadingLocation: true));

    try {
      

      final location = await locationService.getCurrentLocation();

      if (location != null) {
        emit(state.copyWith(
          currentPosition: location,
          isLoadingLocation: false,
          status: MapLocationStatus.loaded,
        ));

        // Trigger reverse geocoding
        add(UpdateMarkerPositionEvent(location));
      } else {
        emit(state.copyWith(
          status: MapLocationStatus.error,
          errorMessage: 'Could not get current location. Please enable location services.',
          isLoadingLocation: false,
        ));
      }
    } catch (e) {
      
      emit(state.copyWith(
        status: MapLocationStatus.error,
        errorMessage: 'Failed to get location: $e',
        isLoadingLocation: false,
      ));
    }
  }

  Future<void> _onConfirmLocation(
      ConfirmLocationEvent event,
      Emitter<MapLocationState> emit,
      ) async {
    
  }

  void _onClearSearch(
      ClearSearchEvent event,
      Emitter<MapLocationState> emit,
      ) {
    emit(state.copyWith(
      searchResults: [],
      status: state.currentAddress != null
          ? MapLocationStatus.geocoded
          : MapLocationStatus.loaded,
    ));
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    geocodingService.dispose();
    return super.close();
  }
}

// Internal events for async operations (private to this file)
class _UpdateAddressEvent extends MapLocationEvent {
  final GeocodingResult address;
  const _UpdateAddressEvent(this.address);

  @override
  List<Object?> get props => [address];
}

class _UpdateAddressErrorEvent extends MapLocationEvent {
  final String error;
  const _UpdateAddressErrorEvent(this.error);

  @override
  List<Object?> get props => [error];
}