import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/procedures_bloc.dart';
import '../model/procedure_model.dart';

class ProceduresScreen extends StatelessWidget {
  const ProceduresScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الإجراءات')),
      body: BlocBuilder<ProceduresBloc, ProceduresState>(
        builder: (context, state) {
          if (state is ProceduresLoading) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is ProceduresLoaded) {
            if (state.procedures.isEmpty) {
              return const Center(child: Text('لا توجد إجراءات'));
            }
            return ListView.builder(
              itemCount: state.procedures.length,
              itemBuilder: (context, index) {
                final procedure = state.procedures[index];
                return ListTile(
                  title: Text(procedure.procedure),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () =>
                            _showProcedureDialog(context, procedure: procedure),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _confirmDelete(context, procedure),
                      ),
                    ],
                  ),
                );
              },
            );
          } else if (state is ProceduresError) {
            return Center(child: Text(state.message));
          }
          return const Center(child: Text('شيء ما خطأ'));
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showProcedureDialog(context),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showProcedureDialog(BuildContext context, {Procedure? procedure}) {
    final TextEditingController controller = TextEditingController(
      text: procedure?.procedure,
    );
    final isEditing = procedure != null;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEditing ? 'تعديل إجراء' : 'إضافة إجراء'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'اسم الإجراء'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                if (isEditing) {
                  context.read<ProceduresBloc>().add(
                    UpdateProcedure(procedure.copyWith(procedure: text)),
                  );
                } else {
                  context.read<ProceduresBloc>().add(AddProcedure(text));
                }
                Navigator.pop(ctx);
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _confirmDelete(BuildContext context, Procedure procedure) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تأكيد الحذف'),
        content: Text('هل أنت متأكد من حذف "${procedure.procedure}"؟'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              context.read<ProceduresBloc>().add(
                DeleteProcedure(procedure.id!),
              );
              Navigator.pop(ctx);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('حذف'),
          ),
        ],
      ),
    );
  }
}
