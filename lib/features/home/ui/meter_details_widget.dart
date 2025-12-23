import 'package:flutter/material.dart';
import '../model/meter_model.dart';
import '../bloc/home_bloc.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class MeterDetailsWidget extends StatefulWidget {
  final Meter meter;

  const MeterDetailsWidget({super.key, required this.meter});

  @override
  State<MeterDetailsWidget> createState() => _MeterDetailsWidgetState();
}

class _MeterDetailsWidgetState extends State<MeterDetailsWidget> {
  late TextEditingController _numberController;
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _readingController;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  void _initControllers() {
    _numberController = TextEditingController(text: widget.meter.meterNumber);
    _nameController = TextEditingController(text: widget.meter.meterName ?? '');
    _addressController = TextEditingController(
      text: widget.meter.address ?? '',
    );
    _readingController = TextEditingController(
      text: widget.meter.reading ?? '',
    );
  }

  @override
  void didUpdateWidget(covariant MeterDetailsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.meter != widget.meter) {
      _initControllers();
    }
  }

  @override
  void dispose() {
    _numberController.dispose();
    _nameController.dispose();
    _addressController.dispose();
    _readingController.dispose();
    super.dispose();
  }

  void _save() {
    final updatedMeter = widget.meter.copyWith(
      meterNumber: _numberController.text,
      meterName: _nameController.text.isEmpty ? null : _nameController.text,
      address: _addressController.text.isEmpty ? null : _addressController.text,
      reading: _readingController.text.isEmpty ? null : _readingController.text,
    );
    context.read<HomeBloc>().add(UpdateMeterDetails(updatedMeter));
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _numberController,
                    decoration: const InputDecoration(labelText: 'رقم العداد'),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'اسم المشترك'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _addressController,
              decoration: const InputDecoration(labelText: 'العنوان'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _readingController,
              decoration: const InputDecoration(labelText: 'القراءة'),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _save,
                icon: const Icon(Icons.save),
                label: const Text('حفظ التعديلات'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
