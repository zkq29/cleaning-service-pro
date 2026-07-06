import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class PaymentMethodCrudScreen extends StatefulWidget {
  const PaymentMethodCrudScreen({super.key});

  @override
  State<PaymentMethodCrudScreen> createState() =>
      _PaymentMethodCrudScreenState();
}

class _PaymentMethodCrudScreenState extends State<PaymentMethodCrudScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _nameController = TextEditingController();

  final List<String> _iconOptions = [
    'assets/images/payment_methods/icon_bank.jpg',
    'assets/images/payment_methods/icon_cash.jpg',
    'assets/images/payment_methods/icon_qris.jpg',
    'assets/images/payment_methods/icon_e-wallet.jpg',
  ];

  String? _selectedIcon;

  // ================= ADD =================
  Future<void> _addPaymentMethod() async {
    if (_nameController.text.trim().isEmpty || _selectedIcon == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi")),
      );
      return;
    }

    await _firestore.collection('payment_methods').add({
      'name': _nameController.text.trim(),
      'icon': _selectedIcon,
      'isActive': true,
      'createdAt': Timestamp.now(),
    });

    _nameController.clear();
    setState(() => _selectedIcon = null);
  }

  // ================= DELETE =================
  Future<void> _deletePaymentMethod(String id) async {
    await _firestore.collection('payment_methods').doc(id).delete();
  }

  // ================= TOGGLE =================
  Future<void> _toggleStatus(String id, bool current) async {
    await _firestore.collection('payment_methods').doc(id).update({
      'isActive': !current,
    });
  }

  // ================= EDIT =================
  void _editPaymentMethod(DocumentSnapshot doc) {
    final nameCtrl = TextEditingController(text: doc['name']);
    String icon = doc['icon'];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Metode Pembayaran"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameCtrl,
              decoration: const InputDecoration(
                labelText: "Nama Metode",
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: icon,
              decoration: const InputDecoration(
                labelText: "Icon Pembayaran",
              ),
              items: _iconOptions.map((e) {
                return DropdownMenuItem(
                  value: e,
                  child: Row(
                    children: [
                      Image.asset(e, width: 32),
                      const SizedBox(width: 8),
                      Text(e.split('/').last),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (v) => icon = v!,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              await _firestore
                  .collection('payment_methods')
                  .doc(doc.id)
                  .update({
                'name': nameCtrl.text.trim(),
                'icon': icon,
              });
              Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kelola Metode Pembayaran")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ===== ADD FORM =====
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: "Nama Metode",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              value: _selectedIcon,
              hint: const Text("Pilih Icon Pembayaran"),
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: _iconOptions.map((e) {
                return DropdownMenuItem(
                  value: e,
                  child: Row(
                    children: [
                      Image.asset(e, width: 32),
                      const SizedBox(width: 8),
                      Text(e.split('/').last),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (v) => setState(() => _selectedIcon = v),
            ),

            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _addPaymentMethod,
              child: const Text("Tambah Metode Pembayaran"),
            ),

            const Divider(height: 30),

            // ===== LIST =====
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('payment_methods')
                    .orderBy('createdAt')
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError) {
                    return Text(
                      'Error: ${snapshot.error}',
                      style: const TextStyle(color: Colors.red),
                    );
                  }

                  if (!snapshot.hasData ||
                      snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text("Belum ada metode pembayaran"),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                      final doc = docs[i];
                      final data =
                          doc.data() as Map<String, dynamic>;

                      return Card(
                        child: ListTile(
                          leading: Image.asset(
                            data['icon'],
                            width: 40,
                          ),
                          title: Text(data['name']),
                          subtitle: Text(
                            data['isActive']
                                ? 'Aktif'
                                : 'Nonaktif',
                            style: TextStyle(
                              color: data['isActive']
                                  ? Colors.green
                                  : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Switch(
                                value: data['isActive'],
                                onChanged: (_) => _toggleStatus(
                                  doc.id,
                                  data['isActive'],
                                ),
                              ),
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: data['isActive']
                                    ? () =>
                                        _editPaymentMethod(doc)
                                    : null,
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () =>
                                    _deletePaymentMethod(doc.id),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}