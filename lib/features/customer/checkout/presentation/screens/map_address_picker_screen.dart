import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:latlong2/latlong.dart';
import '../../../../../core/di/injection_container.dart' as di;
import '../../../../../core/services/geocoding_service.dart';
import '../../../../../core/services/custom_tile_provider.dart';
import '../../../../../core/theme/app_colors_extension.dart';
import '../../../../../core/constants/map_constants.dart';
import '../../../../../generated/app_localizations.dart';
import '../bloc/map_location_bloc.dart';
import '../bloc/map_location_event.dart';
import '../bloc/map_location_state.dart';
import '../widgets/location_search_bar.dart';

class MapAddressPickerScreen extends StatefulWidget {
  final LatLng? initialLocation;

  const MapAddressPickerScreen({super.key, this.initialLocation});

  @override
  State<MapAddressPickerScreen> createState() => _MapAddressPickerScreenState();
}

class _MapAddressPickerScreenState extends State<MapAddressPickerScreen> {
  late final MapController _mapController;
  late final TextEditingController _searchController;
  late final CustomTileProvider _tileProvider;
  bool _isMapReady = false;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();
    _searchController = TextEditingController();
    _tileProvider = CustomTileProvider();
  }

  @override
  void dispose() {
    _isMapReady = false;
    _searchController.dispose();
    _tileProvider.dispose();
    _mapController.dispose();
    super.dispose();
  }

  void _safeMapMove(LatLng position, double zoom) {
    if (_isMapReady && mounted) {
      try {
        _mapController.move(position, zoom);
      } catch (e) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return BlocProvider(
      create: (context) =>
          di.sl<MapLocationBloc>()
            ..add(InitializeMapEvent(initialLocation: widget.initialLocation)),
      child: Scaffold(
        backgroundColor: context.colors.background,
        appBar: _buildAppBar(context, l10n, isDarkMode),
        body: BlocConsumer<MapLocationBloc, MapLocationState>(
          listener: _handleStateChanges,
          builder: (context, state) {
            if (state.status == MapLocationStatus.loading) {
              return _buildLoadingState(context);
            }

            return Stack(
              children: [
                _buildMap(context, state),
                _buildSearchBar(context),
                if (state.hasSearchResults) _buildSearchResults(context, state),
                _buildCurrentLocationButton(context, state),
                _buildAddressInfoCard(context, state, l10n),
              ],
            );
          },
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    BuildContext context,
    AppLocalizations l10n,
    bool isDarkMode,
  ) {
    return AppBar(
      title: Text(l10n.pickLocation),
      backgroundColor: context.colors.surface,
      foregroundColor: context.colors.textPrimary,
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.close),
        onPressed: () => Navigator.pop(context),
      ),
      actions: [
        BlocBuilder<MapLocationBloc, MapLocationState>(
          builder: (context, state) {
            return TextButton(
              onPressed: state.hasAddress
                  ? () {
                      context.read<MapLocationBloc>().add(
                        const ConfirmLocationEvent(),
                      );
                      Navigator.pop(context, state.currentAddress);
                    }
                  : null,
              child: Text(
                l10n.confirm,
                style: TextStyle(
                  fontSize: 16.sp,
                  fontWeight: FontWeight.bold,
                  color: state.hasAddress
                      ? (isDarkMode ? Colors.white : Colors.black)
                      : Colors.grey,
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildLoadingState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const CircularProgressIndicator(),
          SizedBox(height: 16.h),
          Text(
            'Loading map...',
            style: TextStyle(
              color: context.colors.textSecondary,
              fontSize: 14.sp,
            ),
          ),
        ],
      ),
    );
  }

  void _handleStateChanges(BuildContext context, MapLocationState state) {
    if (state.status == MapLocationStatus.error && state.errorMessage != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.errorMessage!),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }

    if (state.currentPosition != null && _isMapReady && mounted) {
      Future.delayed(const Duration(milliseconds: 100), () {
        if (_isMapReady && mounted) {
          _safeMapMove(state.currentPosition!, MapConstants.defaultZoom);
        }
      });
    }
  }

  Widget _buildMap(BuildContext context, MapLocationState state) {
    final currentPosition =
        state.currentPosition ?? MapConstants.defaultLocation;

    return FlutterMap(
      mapController: _mapController,
      options: MapOptions(
        initialCenter: currentPosition,
        initialZoom: MapConstants.defaultZoom,
        minZoom: MapConstants.minZoom,
        maxZoom: MapConstants.maxZoom,
        onMapReady: () {
          if (mounted) {
            setState(() => _isMapReady = true);
          }
        },
        onTap: (tapPosition, point) {
          if (mounted) {
            context.read<MapLocationBloc>().add(
              UpdateMarkerPositionEvent(point),
            );
          }
        },
        keepAlive: true,
        interactionOptions: const InteractionOptions(
          flags: InteractiveFlag.all,
        ),
      ),
      children: [
        TileLayer(
          urlTemplate: MapConstants.mapTileUrl,
          userAgentPackageName: MapConstants.packageName,
          tileProvider: _tileProvider,
          maxNativeZoom: 19,
          minNativeZoom: 0,
          retinaMode: MediaQuery.of(context).devicePixelRatio > 1.5,
          errorTileCallback: (tile, error, stackTrace) {},
          tileBuilder: _buildTileWithDebug,
        ),
        if (state.currentPosition != null)
          MarkerLayer(
            markers: [
              Marker(
                point: state.currentPosition!,
                width: MapConstants.markerSize,
                height: MapConstants.markerSize,
                alignment: Alignment.topCenter,
                child: _buildDraggableMarker(context, state),
              ),
            ],
          ),
      ],
    );
  }

  Widget _buildTileWithDebug(
    BuildContext context,
    Widget tileWidget,
    TileImage tile,
  ) {
    return Stack(
      fit: StackFit.expand,
      children: [
        tileWidget,
        // Uncomment below to see tile loading status
        // Positioned(
        //   bottom: 0,
        //   right: 0,
        //   child: Container(
        //     padding: EdgeInsets.all(2),
        //     color: Colors.black54,
        //     child: Text(
        //       '${tile.coordinates.z}/${tile.coordinates.x}/${tile.coordinates.y}',
        //       style: TextStyle(color: Colors.white, fontSize: 8),
        //     ),
        //   ),
        // ),
      ],
    );
  }

  Widget _buildDraggableMarker(BuildContext context, MapLocationState state) {
    return GestureDetector(
      onPanUpdate: (details) {
        if (!_isMapReady || !mounted) return;

        try {
          final camera = _mapController.camera;
          final currentPoint = camera.latLngToScreenPoint(
            state.currentPosition!,
          );
          final newPoint = Point(
            currentPoint.x + details.delta.dx,
            currentPoint.y + details.delta.dy,
          );
          final newLatLng = camera.pointToLatLng(newPoint);

          if (newLatLng != null && mounted) {
            context.read<MapLocationBloc>().add(
              UpdateMarkerPositionEvent(newLatLng),
            );
          }
        } catch (e) {}
      },
      child: Icon(
        Icons.location_on,
        size: MapConstants.markerSize,
        color: Colors.red,
        shadows: const [
          Shadow(color: Colors.black26, blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Positioned(
      top: 0,
      left: 0,
      right: 0,
      child: LocationSearchBar(
        controller: _searchController,
        onSearch: (query) {
          if (mounted) {
            context.read<MapLocationBloc>().add(SearchLocationEvent(query));
          }
        },
        onClear: () {
          if (mounted) {
            context.read<MapLocationBloc>().add(const ClearSearchEvent());
          }
        },
      ),
    );
  }

  Widget _buildSearchResults(BuildContext context, MapLocationState state) {
    return Positioned(
      top: 70.h,
      left: 16.w,
      right: 16.w,
      child: Container(
        constraints: BoxConstraints(maxHeight: 300.h),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12.r),
          child: ListView.separated(
            shrinkWrap: true,
            padding: EdgeInsets.symmetric(vertical: 8.h),
            itemCount: state.searchResults.length,
            separatorBuilder: (context, index) => Divider(
              height: 1,
              color: context.colors.textSecondary.withOpacity(0.2),
            ),
            itemBuilder: (context, index) {
              final result = state.searchResults[index];
              return ListTile(
                leading: Icon(
                  Icons.location_on_outlined,
                  color: context.colors.textSecondary,
                ),
                title: Text(
                  result.displayName,
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: context.colors.textPrimary,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                onTap: () {
                  if (mounted) {
                    context.read<MapLocationBloc>().add(
                      SelectSearchResultEvent(result),
                    );
                    _searchController.clear();
                    FocusScope.of(context).unfocus();
                  }
                },
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentLocationButton(
    BuildContext context,
    MapLocationState state,
  ) {
    return Positioned(
      top: 140.h,
      right: 16.w,
      child: FloatingActionButton(
        heroTag: 'current_location',
        mini: true,
        onPressed: state.isLoadingLocation || !mounted
            ? null
            : () {
                FocusScope.of(context).unfocus();
                context.read<MapLocationBloc>().add(
                  const GetCurrentLocationEvent(),
                );
              },
        backgroundColor: context.colors.surface,
        child: state.isLoadingLocation
            ? SizedBox(
                width: 24.w,
                height: 24.w,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(context.colors.primary),
                ),
              )
            : Icon(Icons.my_location, color: context.colors.primary),
      ),
    );
  }

  Widget _buildAddressInfoCard(
    BuildContext context,
    MapLocationState state,
    AppLocalizations l10n,
  ) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: EdgeInsets.all(20.w),
        decoration: BoxDecoration(
          color: context.colors.surface,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.1),
              blurRadius: 12,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40.w,
                  height: 4.h,
                  decoration: BoxDecoration(
                    color: context.colors.textSecondary.withOpacity(0.3),
                    borderRadius: BorderRadius.circular(2.r),
                  ),
                ),
              ),
              SizedBox(height: 16.h),
              Row(
                children: [
                  Icon(
                    Icons.location_on,
                    size: 24.r,
                    color: context.colors.primary,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    l10n.selectedLocation,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: context.colors.textPrimary,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12.h),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildAddressContent(context, state, l10n, isDarkMode),
              ),
              SizedBox(height: 16.h),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: state.hasAddress && mounted
                      ? () {
                          context.read<MapLocationBloc>().add(
                            const ConfirmLocationEvent(),
                          );
                          Navigator.pop(context, state.currentAddress);
                        }
                      : null,
                  icon: Icon(Icons.check_circle_outline, size: 20.r),
                  label: Text(
                    l10n.confirmLocation,
                    style: TextStyle(
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isDarkMode ? Colors.white : Colors.black,
                    foregroundColor: isDarkMode ? Colors.black : Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 14.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.r),
                    ),
                    elevation: 0,
                    disabledBackgroundColor: Colors.grey.shade300,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAddressContent(
    BuildContext context,
    MapLocationState state,
    AppLocalizations l10n,
    bool isDarkMode,
  ) {
    if (state.status == MapLocationStatus.geocoding) {
      return Row(
        key: const ValueKey('loading'),
        children: [
          SizedBox(
            width: 16.w,
            height: 16.w,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              valueColor: AlwaysStoppedAnimation(context.colors.primary),
            ),
          ),
          SizedBox(width: 12.w),
          Text(
            l10n.loadingAddress,
            style: TextStyle(
              fontSize: 14.sp,
              color: context.colors.textSecondary,
            ),
          ),
        ],
      );
    } else if (state.hasAddress) {
      return Container(
        key: const ValueKey('address'),
        width: double.infinity,
        padding: EdgeInsets.all(12.w),
        decoration: BoxDecoration(
          color: isDarkMode
              ? Colors.white.withOpacity(0.05)
              : Colors.black.withOpacity(0.03),
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(
            color: context.colors.textSecondary.withOpacity(0.2),
          ),
        ),
        child: Text(
          state.currentAddress!.displayName,
          style: TextStyle(
            fontSize: 14.sp,
            color: context.colors.textPrimary,
            height: 1.4,
          ),
        ),
      );
    } else {
      return Text(
        key: const ValueKey('placeholder'),
        l10n.tapMapToSelectLocation,
        style: TextStyle(fontSize: 14.sp, color: context.colors.textSecondary),
      );
    }
  }
}
