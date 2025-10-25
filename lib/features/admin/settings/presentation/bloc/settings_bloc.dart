import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/settings_entity.dart';
import '../../domain/usecases/settings_usecases.dart';

// Events
abstract class SettingsEvent extends Equatable {
  const SettingsEvent();

  @override
  List<Object?> get props => [];
}

class LoadSettingsEvent extends SettingsEvent {}

class UpdateSettingsEvent extends SettingsEvent {
  final SettingsEntity settings;

  const UpdateSettingsEvent(this.settings);

  @override
  List<Object?> get props => [settings];
}

// States
abstract class SettingsState extends Equatable {
  const SettingsState();

  @override
  List<Object?> get props => [];
}

class SettingsInitial extends SettingsState {}

class SettingsLoading extends SettingsState {}

class SettingsLoaded extends SettingsState {
  final SettingsEntity settings;

  const SettingsLoaded(this.settings);

  @override
  List<Object?> get props => [settings];
}

class SettingsUpdated extends SettingsState {
  final String message;

  const SettingsUpdated(this.message);

  @override
  List<Object?> get props => [message];
}

class SettingsError extends SettingsState {
  final String message;

  const SettingsError(this.message);

  @override
  List<Object?> get props => [message];
}

// Bloc
class SettingsBloc extends Bloc<SettingsEvent, SettingsState> {
  final SettingsUseCases settingsUseCases;

  SettingsBloc({required this.settingsUseCases}) : super(SettingsInitial()) {
    on<LoadSettingsEvent>(_onLoadSettings);
    on<UpdateSettingsEvent>(_onUpdateSettings);
  }

  Future<void> _onLoadSettings(
      LoadSettingsEvent event,
      Emitter<SettingsState> emit,
      ) async {
    emit(SettingsLoading());
    try {
      final settings = await settingsUseCases.getSettings();
      emit(SettingsLoaded(settings));
    } catch (e) {
      emit(SettingsError(e.toString()));
    }
  }

  Future<void> _onUpdateSettings(
      UpdateSettingsEvent event,
      Emitter<SettingsState> emit,
      ) async {
    emit(SettingsLoading());
    try {
      final success = await settingsUseCases.updateSettings(event.settings);
      if (success) {
        emit(const SettingsUpdated('Settings updated successfully'));
        emit(SettingsLoaded(event.settings));
      } else {
        emit(const SettingsError('Failed to update settings'));
      }
    } catch (e) {
      emit(SettingsError(e.toString()));
    }
  }
}