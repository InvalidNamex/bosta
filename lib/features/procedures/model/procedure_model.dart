import 'package:equatable/equatable.dart';

class Procedure extends Equatable {
  final int? id;
  final String procedure;

  const Procedure({this.id, required this.procedure});

  Procedure copyWith({int? id, String? procedure}) {
    return Procedure(id: id ?? this.id, procedure: procedure ?? this.procedure);
  }

  Map<String, dynamic> toMap() {
    return {'id': id, 'procedure': procedure};
  }

  factory Procedure.fromMap(Map<String, dynamic> map) {
    return Procedure(id: map['id'], procedure: map['procedure']);
  }

  @override
  List<Object?> get props => [id, procedure];
}
