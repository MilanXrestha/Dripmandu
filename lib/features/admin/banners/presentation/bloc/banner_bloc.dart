import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/banner_entity.dart';
import '../../domain/usecases/banner_usecases.dart';
import 'banner_event.dart';
import 'banner_state.dart';

/// Manages banner state and handles CRUD operations with caching support.
class BannerBloc extends Bloc<BannerEvent, BannerState> {
  final BannerUseCases bannerUseCases;

  /// Cached banners to reduce API calls.
  List<BannerEntity>? _cachedBanners;

  BannerBloc({required this.bannerUseCases}) : super(BannerInitial()) {
    on<LoadBannersEvent>(_onLoadBanners);
    on<RefreshBannersEvent>(_onRefreshBanners);
    on<GetBannerEvent>(_onGetBanner);
    on<AddBannerEvent>(_onAddBanner);
    on<UpdateBannerEvent>(_onUpdateBanner);
    on<DeleteBannerEvent>(_onDeleteBanner);
    on<SetBannersEvent>(_onSetBanners);
  }

  /// Loads banners from cache if available, otherwise fetches from API.
  Future<void> _onLoadBanners(
    LoadBannersEvent event,
    Emitter<BannerState> emit,
  ) async {
    // Return cached banners if available
    if (_cachedBanners != null && _cachedBanners!.isNotEmpty) {
      emit(BannersLoaded(banners: _cachedBanners!));
      return;
    }

    emit(BannerLoading());
    try {
      final banners = await bannerUseCases.getBanners();
      _cachedBanners = banners;
      emit(BannersLoaded(banners: banners));
    } catch (e) {
      emit(BannerError(message: e.toString()));
    }
  }

  /// Forces a refresh of banners from API while maintaining current state.
  Future<void> _onRefreshBanners(
    RefreshBannersEvent event,
    Emitter<BannerState> emit,
  ) async {
    final currentBanners = _cachedBanners ?? [];

    // Show current banners while refreshing to avoid empty state
    if (currentBanners.isNotEmpty) {
      emit(BannersLoaded(banners: currentBanners));
    } else {
      emit(BannerLoading());
    }

    try {
      final banners = await bannerUseCases.getBanners();
      _cachedBanners = banners;
      emit(BannersLoaded(banners: banners));
    } catch (e) {
      // Keep showing existing banners on error
      if (currentBanners.isNotEmpty) {
        emit(BannersLoaded(banners: currentBanners));
      } else {
        emit(BannerError(message: e.toString()));
      }
    }
  }

  /// Fetches a single banner by ID, checking cache first.
  Future<void> _onGetBanner(
    GetBannerEvent event,
    Emitter<BannerState> emit,
  ) async {
    emit(BannerLoading());
    try {
      // Check cache first
      if (_cachedBanners != null) {
        final cachedBanner = _cachedBanners!.firstWhere(
          (banner) => banner.id == event.id,
          orElse: () => BannerEntity.empty(),
        );

        if (cachedBanner.id.isNotEmpty) {
          emit(BannerLoaded(banner: cachedBanner));
          return;
        }
      }

      // Fetch from API if not in cache
      final banner = await bannerUseCases.getBannerById(event.id);
      emit(BannerLoaded(banner: banner));
    } catch (e) {
      emit(BannerError(message: e.toString()));
    }
  }

  /// Creates a new banner and updates the cache.
  Future<void> _onAddBanner(
    AddBannerEvent event,
    Emitter<BannerState> emit,
  ) async {
    final currentBanners = _cachedBanners ?? [];
    emit(
      BannerOperationLoading(
        operation: BannerOperation.create,
        currentBanners: currentBanners,
      ),
    );

    try {
      final createdBanner = await bannerUseCases.createBanner(event.banner);

      // Update cache with new banner
      if (_cachedBanners != null) {
        _cachedBanners = [..._cachedBanners!, createdBanner];
      } else {
        _cachedBanners = [createdBanner];
      }

      // Emit success state for UI feedback
      emit(
        const BannerOperationSuccess(
          message: 'Banner created successfully',
          operation: BannerOperation.create,
        ),
      );

      // Then emit loaded state with updated list
      emit(BannersLoaded(banners: _cachedBanners!));
    } catch (e) {
      emit(BannerError(message: e.toString()));
      // Restore previous state on error
      if (currentBanners.isNotEmpty) {
        emit(BannersLoaded(banners: currentBanners));
      }
    }
  }

  /// Updates an existing banner and syncs the cache.
  Future<void> _onUpdateBanner(
    UpdateBannerEvent event,
    Emitter<BannerState> emit,
  ) async {
    final currentBanners = _cachedBanners ?? [];
    emit(
      BannerOperationLoading(
        operation: BannerOperation.update,
        currentBanners: currentBanners,
      ),
    );

    try {
      final updatedBanner = await bannerUseCases.updateBanner(event.banner);

      // Update banner in cache
      if (_cachedBanners != null) {
        _cachedBanners = _cachedBanners!
            .map(
              (banner) =>
                  banner.id == updatedBanner.id ? updatedBanner : banner,
            )
            .toList();
      } else {
        _cachedBanners = [updatedBanner];
      }

      emit(
        const BannerOperationSuccess(
          message: 'Banner updated successfully',
          operation: BannerOperation.update,
        ),
      );

      emit(BannersLoaded(banners: _cachedBanners!));
    } catch (e) {
      emit(BannerError(message: e.toString()));
      // Restore previous state on error
      if (currentBanners.isNotEmpty) {
        emit(BannersLoaded(banners: currentBanners));
      }
    }
  }

  /// Deletes a banner by ID and removes it from cache.
  Future<void> _onDeleteBanner(
    DeleteBannerEvent event,
    Emitter<BannerState> emit,
  ) async {
    final currentBanners = _cachedBanners ?? [];
    emit(
      BannerOperationLoading(
        operation: BannerOperation.delete,
        currentBanners: currentBanners,
      ),
    );

    try {
      final success = await bannerUseCases.deleteBanner(event.id);

      // Remove banner from cache
      if (_cachedBanners != null) {
        _cachedBanners = _cachedBanners!
            .where((banner) => banner.id != event.id)
            .toList();
      }

      emit(
        const BannerOperationSuccess(
          message: 'Banner deleted successfully',
          operation: BannerOperation.delete,
        ),
      );

      emit(BannersLoaded(banners: _cachedBanners!));
    } catch (e) {
      emit(BannerError(message: e.toString()));
      // Restore previous state on error
      if (currentBanners.isNotEmpty) {
        emit(BannersLoaded(banners: currentBanners));
      }
    }
  }

  /// Sets banners directly in the state (used for data sharing from AdminDataBloc).
  void _onSetBanners(SetBannersEvent event, Emitter<BannerState> emit) {
    _cachedBanners = event.banners;
    emit(BannersLoaded(banners: event.banners));
  }
}
