import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/shorts_entity.dart';
import '../../domain/usecases/shorts_usecases.dart';
import 'shorts_event.dart';
import 'shorts_state.dart';

/// BLoC for managing short videos, including loading, searching, and CRUD operations.
class ShortBloc extends Bloc<ShortEvent, ShortState> {
  final ShortUseCases shortUseCases;

  /// Cache of shorts for quick access and restoring after errors
  List<ShortEntity>? _cachedShorts;

  ShortBloc({required this.shortUseCases}) : super(ShortInitial()) {
    on<LoadShortsEvent>(_onLoadShorts);
    on<RefreshShortsEvent>(_onRefreshShorts);
    on<SearchShortsEvent>(_onSearchShorts);
    on<ClearSearchEvent>(_onClearSearch);
    on<GetShortEvent>(_onGetShort);
    on<AddShortEvent>(_onAddShort);
    on<UpdateShortEvent>(_onUpdateShort);
    on<DeleteShortEvent>(_onDeleteShort);
    on<SetShortsEvent>(_onSetShorts);
  }

  /// Handles loading shorts either from cache or from the API
  Future<void> _onLoadShorts(
      LoadShortsEvent event,
      Emitter<ShortState> emit,
      ) async {
    // Use cache if available
    if (_cachedShorts != null && _cachedShorts!.isNotEmpty) {
      emit(ShortsLoaded(
        shorts: _cachedShorts!,
        filteredShorts: _cachedShorts!,
      ));
      return;
    }

    emit(const ShortLoading());
    try {
      final shorts = await shortUseCases.getShorts();
      _cachedShorts = shorts;
      emit(ShortsLoaded(
        shorts: shorts,
        filteredShorts: shorts,
      ));
    } catch (e) {
      emit(ShortError(message: e.toString()));
    }
  }

  /// Handles refreshing shorts from the API, ignoring cache
  Future<void> _onRefreshShorts(
      RefreshShortsEvent event,
      Emitter<ShortState> emit,
      ) async {
    emit(ShortLoading(shorts: _cachedShorts));

    try {
      final shorts = await shortUseCases.getShorts();
      _cachedShorts = shorts;
      emit(ShortsLoaded(
        shorts: shorts,
        filteredShorts: shorts,
      ));
    } catch (e) {
      if (_cachedShorts != null && _cachedShorts!.isNotEmpty) {
        emit(ShortError(
          message: e.toString(),
          shorts: _cachedShorts,
        ));

        // Restore previous state with cached shorts
        emit(ShortsLoaded(
          shorts: _cachedShorts!,
          filteredShorts: _cachedShorts!,
        ));
      } else {
        emit(ShortError(message: e.toString()));
      }
    }
  }

  /// Handles searching through shorts using the provided query
  void _onSearchShorts(
      SearchShortsEvent event,
      Emitter<ShortState> emit,
      ) {
    if (_cachedShorts == null || _cachedShorts!.isEmpty) {
      return;
    }

    final query = event.query.trim();

    if (query.isEmpty) {
      emit(ShortsLoaded(
        shorts: _cachedShorts!,
        filteredShorts: _cachedShorts!,
        searchQuery: '',
        isSearching: false,
      ));
      return;
    }

    final filteredShorts = _performSearch(_cachedShorts!, query);

    emit(ShortsLoaded(
      shorts: _cachedShorts!,
      filteredShorts: filteredShorts,
      searchQuery: query,
      isSearching: false,
    ));
  }

  /// Performs search on a list of shorts using a query
  List<ShortEntity> _performSearch(List<ShortEntity> shorts, String query) {
    final searchTerm = query.toLowerCase().trim();
    if (searchTerm.isEmpty) return shorts;

    return shorts.where((short) {
      final englishTitle = short.titleEn.toLowerCase();
      final nepaliTitle = short.titleNp.toLowerCase();
      final englishDescription = short.descriptionEn.toLowerCase();
      final nepaliDescription = short.descriptionNp.toLowerCase();
      final productName = short.productName.toLowerCase();

      return englishTitle.contains(searchTerm) ||
          nepaliTitle.contains(searchTerm) ||
          englishDescription.contains(searchTerm) ||
          nepaliDescription.contains(searchTerm) ||
          productName.contains(searchTerm);
    }).toList();
  }

  /// Clears current search and shows all shorts
  void _onClearSearch(
      ClearSearchEvent event,
      Emitter<ShortState> emit,
      ) {
    if (_cachedShorts != null) {
      emit(ShortsLoaded(
        shorts: _cachedShorts!,
        filteredShorts: _cachedShorts!,
        searchQuery: '',
        isSearching: false,
      ));
    }
  }

  /// Fetches a specific short by ID
  Future<void> _onGetShort(
      GetShortEvent event,
      Emitter<ShortState> emit,
      ) async {
    emit(const ShortLoading());
    try {
      final short = await shortUseCases.getShortById(event.id);
      emit(ShortLoaded(short: short));
    } catch (e) {
      emit(ShortError(message: e.toString()));
    }
  }

  /// Creates a new short
  Future<void> _onAddShort(
      AddShortEvent event,
      Emitter<ShortState> emit,
      ) async {
    emit(const ShortLoading(operation: ShortOperation.create));

    try {
      final createdShort = await shortUseCases.createShort(event.short);

      if (_cachedShorts != null) {
        _cachedShorts = [..._cachedShorts!, createdShort];
      } else {
        _cachedShorts = [createdShort];
      }

      emit(ShortOperationSuccess(
        message: 'Short created successfully',
        operation: ShortOperation.create,
        shorts: _cachedShorts!,
      ));

      emit(ShortsLoaded(
        shorts: _cachedShorts!,
        filteredShorts: _cachedShorts!,
      ));
    } catch (e) {
      emit(ShortError(
        message: e.toString(),
        shorts: _cachedShorts,
      ));

      if (_cachedShorts != null && _cachedShorts!.isNotEmpty) {
        emit(ShortsLoaded(
          shorts: _cachedShorts!,
          filteredShorts: _cachedShorts!,
        ));
      }
    }
  }

  /// Updates an existing short
  Future<void> _onUpdateShort(
      UpdateShortEvent event,
      Emitter<ShortState> emit,
      ) async {
    emit(ShortLoading(
      operation: ShortOperation.update,
      shorts: _cachedShorts,
    ));

    try {
      final updatedShort = await shortUseCases.updateShort(event.short);

      if (_cachedShorts != null) {
        final index = _cachedShorts!.indexWhere((s) => s.id == event.short.id);
        if (index != -1) {
          _cachedShorts![index] = updatedShort;
        }
      }

      emit(ShortOperationSuccess(
        message: 'Short updated successfully',
        operation: ShortOperation.update,
        shorts: _cachedShorts!,
      ));

      emit(ShortsLoaded(
        shorts: _cachedShorts!,
        filteredShorts: _cachedShorts!,
      ));
    } catch (e) {
      emit(ShortError(
        message: e.toString(),
        shorts: _cachedShorts,
      ));

      if (_cachedShorts != null && _cachedShorts!.isNotEmpty) {
        emit(ShortsLoaded(
          shorts: _cachedShorts!,
          filteredShorts: _cachedShorts!,
        ));
      }
    }
  }

  /// Deletes a short by ID
  Future<void> _onDeleteShort(
      DeleteShortEvent event,
      Emitter<ShortState> emit,
      ) async {
    emit(ShortLoading(
      operation: ShortOperation.delete,
      shorts: _cachedShorts,
    ));

    try {
      final success = await shortUseCases.deleteShort(event.id);

      if (success) {
        if (_cachedShorts != null) {
          _cachedShorts!.removeWhere((s) => s.id == event.id);
        }

        emit(ShortOperationSuccess(
          message: 'Short deleted successfully',
          operation: ShortOperation.delete,
          shorts: _cachedShorts ?? [],
        ));

        emit(ShortsLoaded(
          shorts: _cachedShorts ?? [],
          filteredShorts: _cachedShorts ?? [],
        ));
      } else {
        throw Exception('Failed to delete short');
      }
    } catch (e) {
      emit(ShortError(
        message: e.toString(),
        shorts: _cachedShorts,
      ));

      if (_cachedShorts != null && _cachedShorts!.isNotEmpty) {
        emit(ShortsLoaded(
          shorts: _cachedShorts!,
          filteredShorts: _cachedShorts!,
        ));
      }
    }
  }

  /// Sets shorts directly in the bloc
  void _onSetShorts(
      SetShortsEvent event,
      Emitter<ShortState> emit,
      ) {
    _cachedShorts = event.shorts;
    emit(ShortsLoaded(
      shorts: event.shorts,
      filteredShorts: event.shorts,
    ));
  }
}