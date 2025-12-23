import 'package:equatable/equatable.dart';

class Meter extends Equatable {
  final int? id;
  final String meterNumber;
  final String? meterName;
  final String? address;
  final String? reading; // Stored as TEXT in DB

  const Meter({
    this.id,
    required this.meterNumber,
    this.meterName,
    this.address,
    this.reading,
  });

  Meter copyWith({
    int? id,
    String? meterNumber,
    String? meterName,
    String? address,
    String? reading,
  }) {
    return Meter(
      id: id ?? this.id,
      meterNumber: meterNumber ?? this.meterNumber,
      meterName: meterName ?? this.meterName,
      address: address ?? this.address,
      reading: reading ?? this.reading,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'meter_number': meterNumber,
      'meter_name': meterName,
      'address': address,
      'reading': reading,
    };
  }

  factory Meter.fromMap(Map<String, dynamic> map) {
    return Meter(
      id: map['id'],
      meterNumber: map['meter_number'] ?? '',
      meterName: map['meter_name'],
      address: map['address'],
      reading: map['reading'],
    );
  }

  @override
  List<Object?> get props => [id, meterNumber, meterName, address, reading];
}
