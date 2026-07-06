import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ServiceFormScreen extends StatefulWidget {
  final String categoryId;
  final String? serviceId;
  final DocumentSnapshot? serviceData;

  const ServiceFormScreen({
    super.key,
    required this.categoryId,
    this.serviceId,
    this.serviceData,
  });

  @override
  State<ServiceFormScreen> createState() => _ServiceFormScreenState();
}

class _ServiceFormScreenState extends State<ServiceFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _priceController;
  late TextEditingController _durationController;

  bool get isEdit => widget.serviceId != null;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.serviceData?['name'] ?? '',
    );

    _priceController = TextEditingController(
      text: widget.serviceData?['price']?.toString() ?? '',
    );

    _durationController = TextEditingController(
      text: widget.serviceData?['duration']?.toString() ?? '',
    );
  }

  Future<void> _saveService() async {
  if (!_formKey.currentState!.validate()) return;

  try {
    final ref = FirebaseFirestore.instance
        .collection('service_categories')
        .doc(widget.categoryId)
        .collection('services');

    final data = {
      'name': _nameController.text.trim(),
      'price': int.parse(_priceController.text),
      'duration': int.parse(_durationController.text),
      'createdAt': FieldValue.serverTimestamp(),
    };

    if (isEdit) {
      await ref.doc(widget.serviceId).update(data);
    } else {
      await ref.add(data);
    }

    Navigator.pop(context);
  } catch (e) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Gagal menyimpan: $e')),
    );
  }
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Layanan' : 'Tambah Layanan'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(labelText: 'Nama Layanan'),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: _priceController,
                decoration: const InputDecoration(labelText: 'Harga'),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              TextFormField(
                controller: _durationController,
                decoration:
                    const InputDecoration(labelText: 'Durasi (menit)'),
                keyboardType: TextInputType.number,
                validator: (v) =>
                    v == null || v.isEmpty ? 'Wajib diisi' : null,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _saveService,
                child: const Text('Simpan'),
              )
            ],
          ),
        ),
      ),
    );
  }
}