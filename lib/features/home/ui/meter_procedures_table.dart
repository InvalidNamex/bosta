import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/meter_procedure_model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/home_bloc.dart';
import '../../procedures/bloc/procedures_bloc.dart';

class MeterProceduresTable extends StatelessWidget {
  final int meterId;
  final List<MeterProcedure> meterProcedures;

  const MeterProceduresTable({
    super.key,
    required this.meterId,
    required this.meterProcedures,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'المخالفات / الإجراءات',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.add_circle,
                    size: 30,
                    color: Colors.blue,
                  ),
                  onPressed: () => _showAddDialog(context),
                  tooltip: 'إضافة سطر',
                ),
              ],
            ),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: MediaQuery.of(context).size.width - 64,
                ),
                child: DataTable(
                  columnSpacing: 20,
                  columns: const [
                    DataColumn(label: Text('الإجراء')),
                    DataColumn(label: Text('التاريخ')),
                    DataColumn(label: Text('حذف')),
                  ],
                  rows: meterProcedures.map((mp) {
                    final dateStr = mp.createdAt != null
                        ? DateFormat('dd/MM/yyyy').format(mp.createdAt!)
                        : '-';
                    return DataRow(
                      cells: [
                        DataCell(Text(mp.procedureName)),
                        DataCell(Text(dateStr)),
                        DataCell(
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => context.read<HomeBloc>().add(
                              RemoveMeterProcedureEvent(mp.id, meterId),
                            ),
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    // We need to load procedures to select from.
    // Assuming ProceduresBloc is loaded.
    context.read<ProceduresBloc>().add(LoadProcedures());

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة إجراء للعداد'),
        content: BlocBuilder<ProceduresBloc, ProceduresState>(
          builder: (context, state) {
            if (state is ProceduresLoaded) {
              if (state.procedures.isEmpty) {
                return const Text('لا توجد إجراءات متاحة. أضف إجراءات أولاً.');
              }
              return SizedBox(
                width: double.maxFinite,
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: state.procedures.length,
                  itemBuilder: (context, index) {
                    final proc = state.procedures[index];
                    return ListTile(
                      title: Text(proc.procedure),
                      onTap: () {
                        context.read<HomeBloc>().add(
                          AddMeterProcedureEvent(meterId, proc.id!),
                        );
                        Navigator.pop(ctx);
                      },
                    );
                  },
                ),
              );
            } else if (state is ProceduresLoading) {
              return const Center(child: CircularProgressIndicator());
            } else {
              return const Text('خطأ في تحميل الإجراءات');
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
        ],
      ),
    );
  }
}
