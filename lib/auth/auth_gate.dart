import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../screens/home_admin_screen.dart';
import '../screens/home_user_screen.dart';
import 'login_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        // Loading auth
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        // Belum login
        if (!authSnapshot.hasData) {
          return const LoginScreen();
        }

        final user = authSnapshot.data!;
        final uid = user.uid;

        return FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          future: FirebaseFirestore.instance
              .collection('users')
              .doc(uid)
              .get(),
          builder: (context, userSnapshot) {
            // Loading Firestore
            if (userSnapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: CircularProgressIndicator()),
              );
            }

            // ERROR FIRESTORE (INI YANG SEBELUMNYA TIDAK DITANGANI)
            if (userSnapshot.hasError) {
              return Scaffold(
                body: Center(
                  child: Text(
                    'Firestore error:\n${userSnapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              );
            }

            // Data tidak ada
            if (!userSnapshot.hasData || !userSnapshot.data!.exists) {
              return const Scaffold(
                body: Center(
                  child: Text(
                    'Data user tidak ditemukan di Firestore',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              );
            }

            final data = userSnapshot.data!.data()!;
            final role = data['role'];

            debugPrint('AUTHGATE UID: $uid');
            debugPrint('AUTHGATE ROLE: $role');

            if (role == 'admin') {
              return const HomeAdminScreen();
            }

            return const HomeUserScreen();
          },
        );
      },
    );
  }
}