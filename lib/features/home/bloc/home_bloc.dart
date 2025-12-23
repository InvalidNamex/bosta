import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/database/database_helper.dart';
import '../model/meter_model.dart';
import '../model/meter_procedure_model.dart';

// Events
abstract class HomeEvent extends Equatable {
  const HomeEvent();
  @override
  List<Object?> get props => [];
}

class SearchMeters extends HomeEvent {
  final String query;
  const SearchMeters(this.query);
  @override
  List<Object> get props => [query];
}

class SelectMeter extends HomeEvent {
  final Meter meter;
  const SelectMeter(this.meter);
  @override
  List<Object> get props => [meter];
}

class ClearSelection extends HomeEvent {}

class UpdateMeterDetails extends HomeEvent {
  final Meter meter;
  const UpdateMeterDetails(this.meter);
  @override
  List<Object> get props => [meter];
}

class RefreshMeterProcedures extends HomeEvent {
  final int meterId;
  const RefreshMeterProcedures(this.meterId);
  @override
  List<Object> get props => [meterId];
}

class AddMeterProcedureEvent extends HomeEvent {
  final int meterId;
  final int procedureId;
  const AddMeterProcedureEvent(this.meterId, this.procedureId);
  @override
  List<Object> get props => [meterId, procedureId];
}

class RemoveMeterProcedureEvent extends HomeEvent {
  final int id;
  final int meterId;
  const RemoveMeterProcedureEvent(this.id, this.meterId);
  @override
  List<Object> get props => [id, meterId];
}

class AddMeter extends HomeEvent {
  final Meter meter;
  const AddMeter(this.meter);
  @override
  List<Object> get props => [meter];
}

class CheckDatabaseStatus extends HomeEvent {}

// States
abstract class HomeState extends Equatable {
  const HomeState();
  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final List<Meter> searchResults;
  final Meter? selectedMeter;
  final List<MeterProcedure> meterProcedures;
  final bool hasMeters;
  final String? message;

  const HomeLoaded({
    this.searchResults = const [],
    this.selectedMeter,
    this.meterProcedures = const [],
    this.hasMeters = false,
    this.message,
  });

  HomeLoaded copyWith({
    List<Meter>? searchResults,
    Meter? selectedMeter,
    List<MeterProcedure>? meterProcedures,
    bool? hasMeters,
    String? message,
  }) {
    return HomeLoaded(
      searchResults: searchResults ?? this.searchResults,
      selectedMeter: selectedMeter ?? this.selectedMeter,
      meterProcedures: meterProcedures ?? this.meterProcedures,
      hasMeters: hasMeters ?? this.hasMeters,
      message: message,
    );
  }

  @override
  List<Object?> get props => [
    searchResults,
    selectedMeter,
    meterProcedures,
    hasMeters,
    message,
  ];
}

class HomeError extends HomeState {
  final String message;
  const HomeError(this.message);
  @override
  List<Object> get props => [message];
}

// Bloc
class HomeBloc extends Bloc<HomeEvent, HomeState> {
  final DatabaseHelper databaseHelper;

  HomeBloc({required this.databaseHelper}) : super(HomeInitial()) {
    on<SearchMeters>(_onSearchMeters);
    on<SelectMeter>(_onSelectMeter);
    on<ClearSelection>(_onClearSelection);
    on<UpdateMeterDetails>(_onUpdateMeterDetails);
    on<RefreshMeterProcedures>(_onRefreshMeterProcedures);
    on<AddMeterProcedureEvent>(_onAddMeterProcedure);
    on<RemoveMeterProcedureEvent>(_onRemoveMeterProcedure);
    on<CheckDatabaseStatus>(_onCheckDatabaseStatus);
    on<AddMeter>(_onAddMeter);
  }

  Future<void> _onAddMeter(AddMeter event, Emitter<HomeState> emit) async {
    try {
      final id = await databaseHelper.createMeter(event.meter.toMap());
      final newMeter = event.meter.copyWith(id: id);

      // Immediately set hasMeters to true in the state
      if (state is HomeLoaded) {
        emit((state as HomeLoaded).copyWith(hasMeters: true));
      } else {
        emit(const HomeLoaded(hasMeters: true));
      }

      // Select the new meter
      add(SelectMeter(newMeter));
    } catch (e) {
      emit(HomeError('Failed to add meter: $e'));
    }
  }

  Future<void> _onCheckDatabaseStatus(
    CheckDatabaseStatus event,
    Emitter<HomeState> emit,
  ) async {
    try {
      final meters = await databaseHelper.readAllMeters();
      if (state is HomeLoaded) {
        emit((state as HomeLoaded).copyWith(hasMeters: meters.isNotEmpty));
      } else {
        emit(HomeLoaded(hasMeters: meters.isNotEmpty));
      }
    } catch (e) {
      // If table doesn't exist yet, it's essentially 'has no meters'
      if (e.toString().contains('no such table')) {
        if (state is HomeLoaded) {
          emit((state as HomeLoaded).copyWith(hasMeters: false));
        } else {
          emit(const HomeLoaded(hasMeters: false));
        }
      } else {
        emit(HomeError('Failed to check database: $e'));
      }
    }
  }

  Future<void> _onSearchMeters(
    SearchMeters event,
    Emitter<HomeState> emit,
  ) async {
    // Keep current state if possible, else Loading
    // Actually, for dropdown search, we might just want to return results.
    // But since we have a single state, let's update searchResults.

    // NOTE: This logic assumes we want to update the MAIN state with search results.
    // If the valid state includes a selected meter, we shouldn't wipe it out.

    HomeLoaded currentState;
    if (state is HomeLoaded) {
      currentState = state as HomeLoaded;
    } else {
      currentState = const HomeLoaded();
    }

    try {
      final List<Map<String, dynamic>> maps = await databaseHelper.searchMeters(
        event.query,
      );
      final meters = maps.map((e) => Meter.fromMap(e)).toList();
      emit(currentState.copyWith(searchResults: meters));
    } catch (e) {
      emit(HomeError('Search failed: $e'));
    }
  }

  Future<void> _onSelectMeter(
    SelectMeter event,
    Emitter<HomeState> emit,
  ) async {
    final bool currentHasMeters = state is HomeLoaded
        ? (state as HomeLoaded).hasMeters
        : true;

    emit(HomeLoading());
    try {
      final procedures = await _fetchProcedures(event.meter.id!);
      emit(
        HomeLoaded(
          selectedMeter: event.meter,
          meterProcedures: procedures,
          hasMeters: currentHasMeters,
          searchResults: const [],
        ),
      );
    } catch (e) {
      emit(HomeError('Failed to select meter: $e'));
    }
  }

  Future<void> _onClearSelection(
    ClearSelection event,
    Emitter<HomeState> emit,
  ) async {
    if (state is HomeLoaded) {
      emit(HomeLoaded(hasMeters: (state as HomeLoaded).hasMeters));
    } else {
      emit(HomeInitial());
    }
  }

  Future<void> _onUpdateMeterDetails(
    UpdateMeterDetails event,
    Emitter<HomeState> emit,
  ) async {
    if (state is HomeLoaded) {
      final currentState = state as HomeLoaded;
      try {
        await databaseHelper.updateMeter(event.meter.toMap());
        emit(
          currentState.copyWith(
            selectedMeter: event.meter,
            message: 'تم الحفظ بنجاح',
          ),
        );
      } catch (e) {
        emit(HomeError('Failed to update meter: $e'));
      }
    }
  }

  Future<void> _onRefreshMeterProcedures(
    RefreshMeterProcedures event,
    Emitter<HomeState> emit,
  ) async {
    if (state is HomeLoaded) {
      final currentState = state as HomeLoaded;
      try {
        final procedures = await _fetchProcedures(event.meterId);
        emit(currentState.copyWith(meterProcedures: procedures));
      } catch (e) {
        // Just ignore or show snackbar?
      }
    }
  }

  Future<void> _onAddMeterProcedure(
    AddMeterProcedureEvent event,
    Emitter<HomeState> emit,
  ) async {
    if (state is HomeLoaded) {
      try {
        await databaseHelper.createMeterProcedure({
          'meter_id': event.meterId,
          'procedure_id': event.procedureId,
        });
        add(RefreshMeterProcedures(event.meterId));
      } catch (e) {
        emit(HomeError('Failed to add procedure: $e'));
      }
    }
  }

  Future<void> _onRemoveMeterProcedure(
    RemoveMeterProcedureEvent event,
    Emitter<HomeState> emit,
  ) async {
    if (state is HomeLoaded) {
      try {
        await databaseHelper.deleteMeterProcedure(event.id);
        add(RefreshMeterProcedures(event.meterId));
      } catch (e) {
        emit(HomeError('Failed to remove procedure: $e'));
      }
    }
  }

  Future<List<MeterProcedure>> _fetchProcedures(int meterId) async {
    final List<Map<String, dynamic>> maps = await databaseHelper
        .readMeterProcedures(meterId);
    return maps.map((e) => MeterProcedure.fromMap(e)).toList();
  }
}
