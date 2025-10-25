import 'package:equatable/equatable.dart';
import '../../domain/entities/shorts_entity.dart';

/// Base class for all short-related events.
///
/// These events are dispatched to the ShortBloc to trigger state changes.
abstract class ShortEvent extends Equatable {
  const ShortEvent();

  @override
  List<Object?> get props => [];
}

/// Event to load all shorts, typically used on initial load.
class LoadShortsEvent extends ShortEvent {}

/// Event to refresh all shorts from the API, ignoring cache.
class RefreshShortsEvent extends ShortEvent {}

/// Event to search through shorts using the provided query.
class SearchShortsEvent extends ShortEvent {
  final String query;

  const SearchShortsEvent({required this.query});

  @override
  List<Object?> get props => [query];
}

/// Event to clear current search and show all shorts.
class ClearSearchEvent extends ShortEvent {}

/// Event to fetch a specific short by its ID.
class GetShortEvent extends ShortEvent {
  final String id;

  const GetShortEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

/// Event to add a new short.
class AddShortEvent extends ShortEvent {
  final ShortEntity short;

  const AddShortEvent({required this.short});

  @override
  List<Object?> get props => [short];
}

/// Event to update an existing short.
class UpdateShortEvent extends ShortEvent {
  final ShortEntity short;

  const UpdateShortEvent({required this.short});

  @override
  List<Object?> get props => [short];
}

/// Event to delete a short by its ID.
class DeleteShortEvent extends ShortEvent {
  final String id;

  const DeleteShortEvent({required this.id});

  @override
  List<Object?> get props => [id];
}

/// Event to set shorts directly in the bloc.
///
/// Typically used when shorts are fetched from another source
/// like the AdminDataBloc.
class SetShortsEvent extends ShortEvent {
  final List<ShortEntity> shorts;

  const SetShortsEvent(this.shorts);

  @override
  List<Object?> get props => [shorts];
}