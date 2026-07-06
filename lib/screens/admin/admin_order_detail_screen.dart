import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

class AdminOrderDetailScreen extends StatefulWidget {
  final String orderId;
  final Map<String, dynamic> orderData;

  const AdminOrderDetailScreen({
    super.key,
    required this.orderId,
    required this.orderData,
  });

  @override
  State<AdminOrderDetailScreen> createState() =>
      _AdminOrderDetailScreenState();
}

class _AdminOrderDetailScreenState
    extends State<AdminOrderDetailScreen> {
  late String selectedStatus;

  final List<Map<String, String>> statusOptions = [
    {'value': 'pending', 'label': 'Menunggu Konfirmasi'},
    {'value': 'confirmed', 'label': 'Dikonfirmasi'},
    {'value': 'on_process', 'label': 'Sedang Dikerjakan'},
    {'value': 'completed', 'label': 'Selesai'},
    {'value': 'cancelled', 'label': 'Dibatalkan'},
  ];

  String formatRupiah(num value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  @override
  void initState() {
    super.initState();
    selectedStatus = widget.orderData['status'];
  }

  Future<void> _updateStatus() async {
    await FirebaseFirestore.instance
        .collection('orders')
        .doc(widget.orderId)
        .update({
      'status': selectedStatus,
    });

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Status berhasil diperbarui')),
    );

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final data = widget.orderData;
    final totalPrice = data['totalPrice'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _info('Nama', data['customerName']),
            _info('No HP', data['phone']),
            _info('Alamat', data['address']),
            _info('Tanggal', data['date']),
            _info('Jam', data['timeSlot']),
            _info('Layanan', data['serviceName']),
            _info('Total', formatRupiah(totalPrice)),
            _info('Pembayaran', data['paymentMethodName']),
            if (data['note'] != null &&
                data['note'].toString().isNotEmpty)
              _info('Catatan', data['note']),

            const Divider(height: 32),

            const Text(
              'Status Pesanan',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: selectedStatus,
              items: statusOptions.map((e) {
                return DropdownMenuItem(
                  value: e['value'],
                  child: Text(e['label']!),
                );
              }).toList(),
              onChanged: (v) {
                if (v != null) {
                  setState(() => selectedStatus = v);
                }
              },
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: _updateStatus,
              child: const Text('Update Status'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _info(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          Text(value),
        ],
      ),
    );
  }
}