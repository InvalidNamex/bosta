import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:http/http.dart' as http;
import 'reports_event.dart';
import 'reports_state.dart';

class ReportsBloc extends Bloc<ReportsEvent, ReportsState> {
  ReportsBloc() : super(const ReportsInitial()) {
    on<LoadReport>(_onLoadReport);
    on<ClearReport>(_onClearReport);
  }

  Future<void> _onLoadReport(
    LoadReport event,
    Emitter<ReportsState> emit,
  ) async {
    emit(const ReportsLoading());

    try {
      final url = Uri.parse(
        'http://10.10.90.140:7778/reports/rwservlet?cmdkey=waterp&report=moshtrk.rdf&paramform=NO&USER_CITY=1&briza=${event.brizaNumber}',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        // Check if the response is a PDF
        final contentType = response.headers['content-type'] ?? '';
        if (contentType.contains('pdf') ||
            response.bodyBytes.length > 4 &&
                response.bodyBytes[0] == 0x25 && // %
                response.bodyBytes[1] == 0x50 && // P
                response.bodyBytes[2] == 0x44 && // D
                response.bodyBytes[3] == 0x46) {
          // F
          emit(
            ReportsLoaded(
              pdfBytes: response.bodyBytes,
              brizaNumber: event.brizaNumber,
            ),
          );
        } else {
          emit(const ReportsError('الملف المستلم ليس ملف PDF'));
        }
      } else {
        emit(ReportsError('فشل في تحميل التقرير: ${response.statusCode}'));
      }
    } catch (e) {
      emit(ReportsError('حدث خطأ: ${e.toString()}'));
    }
  }

  void _onClearReport(ClearReport event, Emitter<ReportsState> emit) {
    emit(const ReportsInitial());
  }
}
