import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:dropdown_search/dropdown_search.dart';
import '../../../core/database/database_helper.dart';
import '../bloc/home_bloc.dart';
import '../model/meter_model.dart';
import 'meter_details_widget.dart';
import 'meter_procedures_table.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الرئيسية')),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue),
              child: Text(
                'القائمة',
                style: TextStyle(color: Colors.white, fontSize: 24),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.list),
              title: const Text('الإجراءات'),
              onTap: () {
                context.push('/procedures');
              },
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf),
              title: const Text('التقارير'),
              onTap: () {
                context.push('/reports');
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('الإعدادات'),
              onTap: () {
                context.push('/settings');
              },
            ),
          ],
        ),
      ),
      body: BlocBuilder<HomeBloc, HomeState>(
        builder: (context, state) {
          if (state is HomeLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is HomeLoaded) {
            final bool hasMeters = state.hasMeters;

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasMeters) ...[
                      // Search Bar
                      DropdownSearch<Meter>(
                        compareFn: (item, selectedItem) =>
                            item.id == selectedItem.id,
                        popupProps: PopupProps.menu(
                          showSearchBox: true,
                          searchDelay: const Duration(milliseconds: 500),
                        ),
                        decoratorProps: const DropDownDecoratorProps(
                          decoration: InputDecoration(
                            labelText: "بحث عن عداد (الاسم أو الرقم)",
                            hintText: "أدخل اسم المشترك أو رقم العداد",
                          ),
                        ),
                        items: (String filter, infiniteScrollProps) async {
                          final db = DatabaseHelper.instance;
                          final res = await db.searchMeters(filter);
                          return res.map((e) => Meter.fromMap(e)).toList();
                        },
                        itemAsString: (Meter u) =>
                            "${u.meterNumber} - ${u.meterName ?? ''}",
                        onChanged: (Meter? data) {
                          if (data != null) {
                            context.read<HomeBloc>().add(SelectMeter(data));
                          } else {
                            context.read<HomeBloc>().add(ClearSelection());
                          }
                        },
                      ),
                      const SizedBox(height: 20),
                    ] else ...[
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Text(
                            'لا يوجد عدادات في قاعدة البيانات. يرجى إضافة عدادات أولاً.',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, color: Colors.grey),
                          ),
                        ),
                      ),
                    ],

                    // Content
                    if (state.selectedMeter != null) ...[
                      MeterDetailsWidget(meter: state.selectedMeter!),
                      const SizedBox(height: 8),
                      MeterProceduresTable(
                        meterId: state.selectedMeter!.id!,
                        meterProcedures: state.meterProcedures,
                      ),
                    ] else if (hasMeters) ...[
                      const Center(child: Text('اختر عداداً لعرض التفاصيل')),
                    ],
                  ],
                ),
              ),
            );
          }

          if (state is HomeError) {
            return Center(child: Text(state.message));
          }

          return const SizedBox();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddMeterDialog(context),
        backgroundColor: Colors.blue.withAlpha(150),
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  void _showAddMeterDialog(BuildContext context) {
    final numberController = TextEditingController();
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final readingController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('إضافة عداد جديد'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: numberController,
                decoration: const InputDecoration(labelText: 'رقم العداد'),
                inputFormatters: [_ArabicToEnglishNumberFormatter()],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'اسم المشترك'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addressController,
                decoration: const InputDecoration(labelText: 'العنوان'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: readingController,
                decoration: const InputDecoration(labelText: 'القراءة الحالية'),
                keyboardType: TextInputType.number,
                inputFormatters: [_ArabicToEnglishNumberFormatter()],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              if (numberController.text.isNotEmpty) {
                final newMeter = Meter(
                  meterNumber: numberController.text,
                  meterName: nameController.text.isEmpty
                      ? null
                      : nameController.text,
                  address: addressController.text.isEmpty
                      ? null
                      : addressController.text,
                  reading: readingController.text.isEmpty
                      ? null
                      : readingController.text,
                );
                context.read<HomeBloc>().add(AddMeter(newMeter));
                Navigator.pop(ctx);
              }
            },
            child: const Text('إضافة'),
          ),
        ],
      ),
    );
  }
}

/// Converts Arabic-Indic numerals (٠١٢٣٤٥٦٧٨٩) to Western numerals (0123456789)
class _ArabicToEnglishNumberFormatter extends TextInputFormatter {
  static const _arabicNumbers = [
    '٠',
    '١',
    '٢',
    '٣',
    '٤',
    '٥',
    '٦',
    '٧',
    '٨',
    '٩',
  ];
  static const _englishNumbers = [
    '0',
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
  ];

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String converted = newValue.text;
    for (int i = 0; i < _arabicNumbers.length; i++) {
      converted = converted.replaceAll(_arabicNumbers[i], _englishNumbers[i]);
    }
    return newValue.copyWith(text: converted, selection: newValue.selection);
  }
}
