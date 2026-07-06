import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'service_form_screen.dart';

class ServiceListScreen extends StatelessWidget {
  final String categoryId;
  final String categoryName;

  const ServiceListScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
  });

  String formatRupiah(num value) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(value);
  }

  @override
  Widget build(BuildContext context) {
    final categoryRef = FirebaseFirestore.instance
        .collection('service_categories')
        .doc(categoryId);

    final serviceRef = categoryRef.collection('services');

    return Scaffold(
      appBar: AppBar(
        title: Text('Layanan - $categoryName'),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ServiceFormScreen(categoryId: categoryId),
            ),
          );
        },
      ),
      body: Column(
        children: [
          // ===============================
          // HEADER KATEGORI
          // ===============================
          StreamBuilder<DocumentSnapshot>(
            stream: categoryRef.snapshots(),
            builder: (context, snapshot) {
              if (!snapshot.hasData) return const SizedBox();

              final data =
                  snapshot.data!.data() as Map<String, dynamic>;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (data['coverAsset'] != null)
                    Image.asset(
                      data['coverAsset'],
                      width: double.infinity,
                      height: 180,
                      fit: BoxFit.cover,
                    ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      data['description'] ?? '',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

          const Divider(height: 0),

          // ===============================
          // LIST LAYANAN
          // ===============================
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: serviceRef.orderBy('createdAt').snapshots(),
              builder: (context, snapshot) {
                if (snapshot.connectionState ==
                    ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (!snapshot.hasData ||
                    snapshot.data!.docs.isEmpty) {
                  return const Center(
                    child: Text('Belum ada layanan'),
                  );
                }

                final docs = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final doc = docs[index];
                    final data =
                        doc.data() as Map<String, dynamic>;

                    final price = data['price'] ?? 0;
                    final duration = data['duration'] ?? 0;

                    return Card(
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      child: ListTile(
                        title: Text(data['name']),
                        subtitle: Text(
                          '${formatRupiah(price)} • $duration menit',
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ServiceFormScreen(
                                      categoryId: categoryId,
                                      serviceId: doc.id,
                                      serviceData: doc,
                                    ),
                                  ),
                                );
                              },
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () async {
                                await doc.reference.delete();
                              },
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
    );
  }
}