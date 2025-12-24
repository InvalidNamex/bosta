import 'dart:typed_data';
import 'package:equatable/equatable.dart';

abstract class ReportsState extends Equatable {
  const ReportsState();

  @override
  List<Object?> get props => [];
}

class ReportsInitial extends ReportsState {
  const ReportsInitial();
}

class ReportsLoading extends ReportsState {
  const ReportsLoading();
}

class ReportsLoaded extends ReportsState {
  final Uint8List pdfBytes;
  final String brizaNumber;

  const ReportsLoaded({required this.pdfBytes, required this.brizaNumber});

  @override
  List<Object?> get props => [pdfBytes, brizaNumber];
}

class ReportsError extends ReportsState {
  final String message;

  const ReportsError(this.message);

  @override
  List<Object?> get props => [message];
}
