import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import 'package:cleaning_service_pro/screens/user/order_form_screen.dart';
import 'package:cleaning_service_pro/screens/user/order_history_screen.dart';

class ServiceUserListScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;
  final String coverAsset;
  final String description;

  const ServiceUserListScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.coverAsset,
    required this.description,
  });

  @override
  State<ServiceUserListScreen> createState() => _ServiceUserListScreenState();
}

class _ServiceUserListScreenState extends State<ServiceUserListScreen> {
  static const int maxQuantity = 3;

  String? selectedServiceId;
  Map<String, dynamic>? selectedServiceData;

  int quantity = 0;
  int totalPrice = 0;
  int totalDuration = 0;

  // Format rupiah
  final NumberFormat currencyFormat =
      NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

  void _recalculate(Map<String, dynamic> service) {
    totalPrice = service['price'] * quantity;
    totalDuration = service['duration'] * quantity;
  }

  @override
  Widget build(BuildContext context) {
    final serviceRef = FirebaseFirestore.instance
        .collection('service_categories')
        .doc(widget.categoryId)
        .collection('services')
        .orderBy('createdAt');

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.white,
              Color(0xFFBBDEFB),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              /// ===== APPBAR =====
              AppBar(
                title: Text(widget.categoryName),
                backgroundColor: Colors.transparent,
                elevation: 0,
                foregroundColor: Colors.black,
              ),

              /// ===== CONTENT =====
              Expanded(
                child: Column(
                  children: [
                    /// COVER
                    Image.asset(
                      widget.coverAsset,
                      width: double.infinity,
                      height: 200,
                      fit: BoxFit.cover,
                    ),

                    /// DESKRIPSI
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        widget.description,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black,
                        ),
                      ),
                    ),

                    const Divider(height: 0),

                    /// LIST LAYANAN
                    Expanded(
                      child: StreamBuilder<QuerySnapshot>(
                        stream: serviceRef.snapshots(),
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
                              child: Text('Belum ada layanan tersedia'),
                            );
                          }

                          final docs = snapshot.data!.docs;

                          return ListView.builder(
                            padding:
                                const EdgeInsets.fromLTRB(16, 16, 16, 200),
                            itemCount: docs.length,
                            itemBuilder: (_, index) {
                              final doc = docs[index];
                              final data =
                                  doc.data() as Map<String, dynamic>;

                              final isSelected =
                                  selectedServiceId == doc.id;
                              final isDisabled =
                                  selectedServiceId != null &&
                                      selectedServiceId != doc.id;

                              return IgnorePointer(
                                ignoring: isDisabled,
                                child: Opacity(
                                  opacity: isDisabled ? 0.4 : 1,
                                  child: Card(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            data['name'],
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            // Format rupiah di sini
                                            '${currencyFormat.format(data['price'])} • ${data['duration']} menit',
                                            style: const TextStyle(
                                                color: Colors.grey),
                                          ),
                                          const SizedBox(height: 12),

                                          /// QUANTITY
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                isSelected
                                                    ? 'Dipilih'
                                                    : 'Pilih layanan',
                                                style: TextStyle(
                                                  color: isSelected
                                                      ? Colors.green
                                                      : Colors.grey,
                                                ),
                                              ),
                                              Row(
                                                children: [
                                                  IconButton(
                                                    icon: const Icon(Icons.remove),
                                                    onPressed: isSelected &&
                                                            quantity > 0
                                                        ? () {
                                                            setState(() {
                                                              quantity--;
                                                              if (quantity ==
                                                                  0) {
                                                                selectedServiceId =
                                                                    null;
                                                                selectedServiceData =
                                                                    null;
                                                                totalPrice = 0;
                                                                totalDuration =
                                                                    0;
                                                              } else {
                                                                _recalculate(
                                                                    data);
                                                              }
                                                            });
                                                          }
                                                        : null,
                                                  ),
                                                  Text(
                                                    isSelected
                                                        ? quantity.toString()
                                                        : '0',
                                                  ),
                                                  IconButton(
                                                    icon: const Icon(Icons.add),
                                                    onPressed: isSelected &&
                                                            quantity >=
                                                                maxQuantity
                                                        ? null
                                                        : () {
                                                            if (quantity >=
                                                                maxQuantity) {
                                                              ScaffoldMessenger
                                                                      .of(context)
                                                                  .showSnackBar(
                                                                const SnackBar(
                                                                  content: Text(
                                                                      'Maksimal 3 layanan'),
                                                                ),
                                                              );
                                                              return;
                                                            }

                                                            setState(() {
                                                              selectedServiceId =
                                                                  doc.id;
                                                              selectedServiceData =
                                                                  data;
                                                              quantity++;
                                                              _recalculate(
                                                                  data);
                                                            });
                                                          },
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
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
            ],
          ),
        ),
      ),

      /// ===== BOTTOM SECTION (FOOTER + NAV) =====
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          /// FOOTER TOTAL
          if (selectedServiceId != null && quantity > 0)
            Container(
              padding: const EdgeInsets.all(16),
              color: Colors.white,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        // Format rupiah total
                        'Total: ${currencyFormat.format(totalPrice)}',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '$quantity layanan • $totalDuration menit',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => OrderFormScreen(
                            categoryId: widget.categoryId,
                            categoryName: widget.categoryName,
                            categoryImage: widget.coverAsset,
                            serviceId: selectedServiceId!,
                            quantity: quantity,
                            totalPrice: totalPrice,
                            totalDuration: totalDuration,
                          ),
                        ),
                      );
                    },
                    child: const Text('Selanjutnya'),
                  ),
                ],
              ),
            ),

          /// NAVBAR
          BottomNavigationBar(
            backgroundColor: const Color(0xFF1565C0),
            selectedItemColor: Colors.white,
            unselectedItemColor: Colors.white70,
            items: const [
              BottomNavigationBarItem(
                icon: Icon(Icons.home),
                label: 'Home',
              ),
              BottomNavigationBarItem(
                icon: Icon(Icons.history),
                label: 'Riwayat',
              ),
            ],
            onTap: (index) {
              if (index == 0) {
                Navigator.popUntil(context, (route) => route.isFirst);
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                      builder: (_) => const OrderHistoryScreen()),
                );
              }
            },
          ),
        ],
      ),
    );
  }
}