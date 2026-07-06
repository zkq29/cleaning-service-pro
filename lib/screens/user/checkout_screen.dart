import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';

import 'order_detail_screen.dart';
import 'order_history_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final String customerName;
  final String address;
  final String phone;
  final String date;
  final String timeSlot;
  final String categoryName;
  final String serviceName;
  final int totalPrice;

  final String pinLocation;
  final String pinAddress;
  final String note;

  const CheckoutScreen({
    super.key,
    required this.customerName,
    required this.address,
    required this.phone,
    required this.date,
    required this.timeSlot,
    required this.categoryName,
    required this.serviceName,
    required this.totalPrice,
    required this.pinLocation,
    required this.pinAddress,
    required this.note,
  });

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  String? selectedPaymentMethodId;
  String? selectedPaymentMethodName;

  final NumberFormat currencyFormat =
      NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

  Future<void> _checkout() async {
    if (selectedPaymentMethodId == null) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final orderRef = await FirebaseFirestore.instance.collection('orders').add({
      'customerId': user.uid,
      'customerName': widget.customerName,
      'address': widget.address,
      'phone': widget.phone,
      'date': widget.date,
      'timeSlot': widget.timeSlot,
      'categoryName': widget.categoryName,
      'serviceName': widget.serviceName,
      'totalPrice': widget.totalPrice,
      'pinLocation': widget.pinLocation,
      'pinAddress': widget.pinAddress,
      'note': widget.note,
      'paymentMethodName': selectedPaymentMethodName,
      'status': 'pending',
      'createdAt': Timestamp.now(),
    });

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle,
                color: Colors.green, size: 80),
            const SizedBox(height: 12),
            const Text(
              "Pemesanan Berhasil",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              "Total Pembayaran:\n${currencyFormat.format(widget.totalPrice)}",
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        OrderDetailScreen(orderId: orderRef.id),
                  ),
                );
              },
              child: const Text("Lihat Detail Pesanan"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final paymentRef =
        FirebaseFirestore.instance.collection('payment_methods');

    return Container(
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
      child: Scaffold(
        backgroundColor: Colors.transparent, // 🔥 penting
        body: SafeArea(
          child: Column(
            children: [
              AppBar(
                title: const Text('Checkout'),
                backgroundColor: Colors.transparent,
                elevation: 0,
                foregroundColor: Colors.black,
              ),

              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Detail Pemesan",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      _infoRow("Nama", widget.customerName),
                      _infoRow("Alamat", widget.address),
                      _infoRow("No HP", widget.phone),
                      const Divider(),

                      const Text("Detail Pesanan",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      _infoRow("Tanggal", widget.date),
                      _infoRow("Jam", widget.timeSlot),
                      _infoRow("Kategori", widget.categoryName),
                      _infoRow("Layanan", widget.serviceName),
                      _infoRow("Total",
                          currencyFormat.format(widget.totalPrice)),
                      const Divider(),

                      const Text("Metode Pembayaran",
                          style: TextStyle(
                              fontSize: 16, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),

                      StreamBuilder<QuerySnapshot>(
                        stream: paymentRef.snapshots(),
                        builder: (context, snapshot) {
                          if (!snapshot.hasData) {
                            return const CircularProgressIndicator();
                          }

                          return Column(
                            children: snapshot.data!.docs.map((doc) {
                              final data =
                                  doc.data() as Map<String, dynamic>;

                              return RadioListTile<String>(
                                value: doc.id,
                                groupValue: selectedPaymentMethodId,
                                title: Text(data['name']),
                                secondary: data['icon'] != null
                                    ? Image.asset(
                                        data['icon'],
                                        width: 36,
                                        height: 36,
                                      )
                                    : null,
                                onChanged: (value) {
                                  setState(() {
                                    selectedPaymentMethodId = value;
                                    selectedPaymentMethodName =
                                        data['name'];
                                  });
                                },
                              );
                            }).toList(),
                          );
                        },
                      ),

                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),

        /// 🔥 TOMBOL CHECKOUT PERSIS SEPERTI ORDER FORM
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: ElevatedButton(
                onPressed:
                    selectedPaymentMethodId != null ? _checkout : null,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size.fromHeight(50),
                ),
                child: const Text('Checkout'),
              ),
            ),

            BottomNavigationBar(
              backgroundColor: const Color(0xFF1565C0),
              selectedItemColor: Colors.white,
              unselectedItemColor: Colors.white70,
              items: const [
                BottomNavigationBarItem(
                    icon: Icon(Icons.home), label: 'Home'),
                BottomNavigationBarItem(
                    icon: Icon(Icons.history), label: 'Riwayat'),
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
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Expanded(
              flex: 3,
              child: Text(label,
                  style: const TextStyle(color: Colors.black))),
          Expanded(flex: 7, child: Text(value)),
        ],
      ),
    );
  }
}