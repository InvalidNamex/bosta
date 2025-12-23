import 'package:equatable/equatable.dart';

class MeterProcedure extends Equatable {
  final int id; // The ID from meter_procedures table
  final int meterId;
  final int procedureId;
  final String procedureName; // Joined from procedures table
  final DateTime? createdAt;

  const MeterProcedure({
    required this.id,
    required this.meterId,
    required this.procedureId,
    required this.procedureName,
    this.createdAt,
  });

  factory MeterProcedure.fromMap(Map<String, dynamic> map) {
    return MeterProcedure(
      id: map['id'],
      meterId: map['meter_id'],
      procedureId: map['procedure_id'],
      procedureName: map['procedure_name'],
      createdAt: map['created_at'] != null
          ? DateTime.tryParse(map['created_at'])
          : null,
    );
  }

  @override
  List<Object?> get props => [
    id,
    meterId,
    procedureId,
    procedureName,
    createdAt,
  ];
}
