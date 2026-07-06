import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:cleaning_service_pro/screens/admin/category_crud_screen.dart';
import 'package:cleaning_service_pro/screens/admin/time_slot_crud_screen.dart';
import 'package:cleaning_service_pro/screens/admin/payment_method_crud_screen.dart';
import 'package:cleaning_service_pro/screens/admin/admin_order_list_screen.dart';

class HomeAdminScreen extends StatelessWidget {
  const HomeAdminScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser!;
    final userRef =
        FirebaseFirestore.instance.collection('users').doc(user.uid);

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
              /// ===== HEADER ADMIN =====
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: const BoxDecoration(
                  color: Color(0xFF1565C0),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(20),
                    bottomRight: Radius.circular(20),
                  ),
                ),
                child: StreamBuilder<DocumentSnapshot>(
                  stream: userRef.snapshots(),
                  builder: (context, snapshot) {
                    final name = snapshot.hasData
                        ? (snapshot.data!.data()
                                as Map<String, dynamic>)['name'] ??
                            'Admin'
                        : 'Admin';

                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        /// KIRI: SAPAAN
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Halo,',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              Text(
                                name,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),

                        /// TENGAH: LOGO
                        Image.asset(
                          'assets/images/logo/logo_csp.png',
                          width: 46,
                          height: 46,
                        ),

                        /// KANAN: LOGOUT
                        Align(
                          alignment: Alignment.centerRight,
                          child: IconButton(
                            icon: const Icon(
                              Icons.logout,
                              color: Colors.white,
                            ),
                            tooltip: 'Logout',
                            onPressed: () {
                              FirebaseAuth.instance.signOut();
                            },
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 24),

              /// ===== DASHBOARD MENU =====
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      _dashboardCard(
                        context,
                        icon: Icons.receipt_long,
                        title: 'Pesanan Masuk',
                        subtitle: 'Kelola pesanan pelanggan',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const AdminOrderListScreen(),
                            ),
                          );
                        },
                      ),

                      _dashboardCard(
                        context,
                        icon: Icons.category,
                        title: 'Kategori Layanan',
                        subtitle: 'Kelola kategori cleaning service',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const CategoryCrudScreen(),
                            ),
                          );
                        },
                      ),

                      _dashboardCard(
                        context,
                        icon: Icons.access_time,
                        title: 'Jam Layanan',
                        subtitle: 'Atur jadwal layanan',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const TimeSlotCrudScreen(),
                            ),
                          );
                        },
                      ),

                      _dashboardCard(
                        context,
                        icon: Icons.payment,
                        title: 'Metode Pembayaran',
                        subtitle: 'Kelola metode pembayaran',
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) =>
                                  const PaymentMethodCrudScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// ===== CARD MENU DASHBOARD =====
  Widget _dashboardCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: const Color(0xFF1565C0),
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}