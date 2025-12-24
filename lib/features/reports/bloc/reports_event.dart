import 'package:equatable/equatable.dart';

abstract class ReportsEvent extends Equatable {
  const ReportsEvent();

  @override
  List<Object?> get props => [];
}

class LoadReport extends ReportsEvent {
  final String brizaNumber;

  const LoadReport(this.brizaNumber);

  @override
  List<Object?> get props => [brizaNumber];
}

class ClearReport extends ReportsEvent {
  const ClearReport();
}
