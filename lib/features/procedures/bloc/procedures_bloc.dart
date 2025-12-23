import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../../../core/database/database_helper.dart';
import '../model/procedure_model.dart';

// Events
abstract class ProceduresEvent extends Equatable {
  const ProceduresEvent();
  @override
  List<Object> get props => [];
}

class LoadProcedures extends ProceduresEvent {}

class AddProcedure extends ProceduresEvent {
  final String procedureName;
  const AddProcedure(this.procedureName);
  @override
  List<Object> get props => [procedureName];
}

class UpdateProcedure extends ProceduresEvent {
  final Procedure procedure;
  const UpdateProcedure(this.procedure);
  @override
  List<Object> get props => [procedure];
}

class DeleteProcedure extends ProceduresEvent {
  final int id;
  const DeleteProcedure(this.id);
  @override
  List<Object> get props => [id];
}

// States
abstract class ProceduresState extends Equatable {
  const ProceduresState();
  @override
  List<Object> get props => [];
}

class ProceduresInitial extends ProceduresState {}

class ProceduresLoading extends ProceduresState {}

class ProceduresLoaded extends ProceduresState {
  final List<Procedure> procedures;
  const ProceduresLoaded(this.procedures);
  @override
  List<Object> get props => [procedures];
}

class ProceduresError extends ProceduresState {
  final String message;
  const ProceduresError(this.message);
  @override
  List<Object> get props => [message];
}

// Bloc
class ProceduresBloc extends Bloc<ProceduresEvent, ProceduresState> {
  final DatabaseHelper databaseHelper;

  ProceduresBloc({required this.databaseHelper}) : super(ProceduresInitial()) {
    on<LoadProcedures>(_onLoadProcedures);
    on<AddProcedure>(_onAddProcedure);
    on<UpdateProcedure>(_onUpdateProcedure);
    on<DeleteProcedure>(_onDeleteProcedure);
  }

  Future<void> _onLoadProcedures(
    LoadProcedures event,
    Emitter<ProceduresState> emit,
  ) async {
    emit(ProceduresLoading());
    try {
      final List<Map<String, dynamic>> maps = await databaseHelper
          .readAllProcedures();
      final procedures = maps.map((e) => Procedure.fromMap(e)).toList();
      emit(ProceduresLoaded(procedures));
    } catch (e) {
      emit(ProceduresError('Failed to load procedures: $e'));
    }
  }

  Future<void> _onAddProcedure(
    AddProcedure event,
    Emitter<ProceduresState> emit,
  ) async {
    try {
      await databaseHelper.createProcedure({'procedure': event.procedureName});
      add(LoadProcedures());
    } catch (e) {
      emit(ProceduresError('Failed to add procedure: $e'));
    }
  }

  Future<void> _onUpdateProcedure(
    UpdateProcedure event,
    Emitter<ProceduresState> emit,
  ) async {
    try {
      await databaseHelper.updateProcedure(event.procedure.toMap());
      add(LoadProcedures());
    } catch (e) {
      emit(ProceduresError('Failed to update procedure: $e'));
    }
  }

  Future<void> _onDeleteProcedure(
    DeleteProcedure event,
    Emitter<ProceduresState> emit,
  ) async {
    try {
      await databaseHelper.deleteProcedure(event.id);
      add(LoadProcedures());
    } catch (e) {
      emit(ProceduresError('Failed to delete procedure: $e'));
    }
  }
}
