import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:http/http.dart' as http;

import 'checkout_screen.dart';
import 'order_history_screen.dart';

class OrderFormScreen extends StatefulWidget {
  final String categoryId;
  final String categoryName;
  final String categoryImage;

  final String serviceId;
  final int quantity;
  final int totalPrice;
  final int totalDuration;

  const OrderFormScreen({
    super.key,
    required this.categoryId,
    required this.categoryName,
    required this.categoryImage,
    required this.serviceId,
    required this.quantity,
    required this.totalPrice,
    required this.totalDuration,
  });

  @override
  State<OrderFormScreen> createState() => _OrderFormScreenState();
}

class _OrderFormScreenState extends State<OrderFormScreen> {
  final _formKey = GlobalKey<FormState>();

  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _noteController = TextEditingController();

  DateTime? selectedDate;
  String? selectedTimeSlot;

  LatLng? pickedLocation;
  String? pickedAddress;

  String? serviceName;
  bool isLoadingService = true;
  bool isReverseLoading = false;

  final MapController mapController = MapController();

  bool _autoValidate = false;

  @override
  void initState() {
    super.initState();
    _fetchServiceName();

    _nameController.addListener(() => setState(() {}));
    _addressController.addListener(() => setState(() {}));
    _phoneController.addListener(() => setState(() {}));
    _noteController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _fetchServiceName() async {
    final doc = await FirebaseFirestore.instance
        .collection('service_categories')
        .doc(widget.categoryId)
        .collection('services')
        .doc(widget.serviceId)
        .get();

    setState(() {
      serviceName = doc.exists ? doc['name'] : 'Layanan Tidak Ditemukan';
      isLoadingService = false;
    });
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (date != null) {
      setState(() => selectedDate = date);
    }
  }

  Future<void> _getCurrentLocation() async {
    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.deniedForever) {
      await Geolocator.openAppSettings();
      return;
    }

    Position position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    if (position.accuracy > 30) {
      debugPrint('GPS accuracy too low: ${position.accuracy}');
    }

    pickedLocation = LatLng(position.latitude, position.longitude);
    mapController.move(pickedLocation!, 16);
    await _reverseGeocode(pickedLocation!);

    setState(() {});
  }

  Future<void> _reverseGeocode(LatLng latlng) async {
    setState(() => isReverseLoading = true);

    final url =
        'https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${latlng.latitude}&lon=${latlng.longitude}';

    final response = await http.get(
      Uri.parse(url),
      headers: {'User-Agent': 'FlutterApp'},
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      setState(() {
        pickedAddress = data['display_name'];
        _addressController.text = pickedAddress!;
        isReverseLoading = false;
      });
    } else {
      setState(() {
        pickedAddress = 'Alamat tidak ditemukan';
        isReverseLoading = false;
      });
    }
  }

  bool get _isFormFilled =>
      _nameController.text.isNotEmpty &&
      _addressController.text.isNotEmpty &&
      _phoneController.text.isNotEmpty &&
      selectedDate != null &&
      selectedTimeSlot != null &&
      pickedLocation != null &&
      !isLoadingService;

  void _proceedToCheckout() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          customerName: _nameController.text,
          address: _addressController.text,
          phone: _phoneController.text,
          date: DateFormat('dd-MM-yyyy').format(selectedDate!),
          timeSlot: selectedTimeSlot!,
          categoryName: widget.categoryName,
          serviceName: serviceName!,
          totalPrice: widget.totalPrice,
          pinLocation:
              '${pickedLocation!.latitude}, ${pickedLocation!.longitude}',
          pinAddress: pickedAddress ?? '',
          note: _noteController.text,
        ),
      ),
    );
  }

  void _onSubmit() {
    setState(() => _autoValidate = true);

    if (_formKey.currentState!.validate() && _isFormFilled) {
      _proceedToCheckout();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lengkapi semua data dengan benar')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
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
        backgroundColor: Colors.transparent, // penting!
        body: SafeArea(
          child: Column(
            children: [
              /// APPBAR
              AppBar(
                title: const Text('Form Pemesanan'),
                backgroundColor: Colors.transparent,
                elevation: 0,
                foregroundColor: Colors.black,
              ),

              /// CONTENT
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    autovalidateMode: _autoValidate
                        ? AutovalidateMode.always
                        : AutovalidateMode.disabled,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        /// HEADER
                        Center(
                          child: Column(
                            children: [
                              Image.asset(widget.categoryImage, height: 120),
                              const SizedBox(height: 8),
                              Text(
                                widget.categoryName,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              isLoadingService
                                  ? const CircularProgressIndicator()
                                  : Text('Layanan: $serviceName'),
                            ],
                          ),
                        ),

                        const SizedBox(height: 24),

                        /// FORM INPUT
                        TextFormField(
                          controller: _nameController,
                          decoration: const InputDecoration(
                            labelText: 'Nama Pemesan',
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Nama tidak boleh kosong';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _addressController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Alamat Lengkap',
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Alamat tidak boleh kosong';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 12),

                        TextFormField(
                          controller: _phoneController,
                          keyboardType: TextInputType.phone,
                          decoration: const InputDecoration(
                            labelText: 'No HP / WhatsApp',
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'No HP tidak boleh kosong';
                            }
                            if (value.length < 11 || value.length > 12) {
                              return 'No HP harus 11-12 karakter';
                            }
                            return null;
                          },
                        ),

                        const SizedBox(height: 12),

                        ListTile(
                          title: Text(
                            selectedDate == null
                                ? 'Pilih Tanggal'
                                : DateFormat('dd-MM-yyyy')
                                    .format(selectedDate!),
                          ),
                          trailing: const Icon(Icons.calendar_today),
                          onTap: _pickDate,
                        ),

                        const SizedBox(height: 12),

                        /// JAM TERSEDIA
                        StreamBuilder<QuerySnapshot>(
                          stream: FirebaseFirestore.instance
                              .collection('time_slots')
                              .where('isActive', isEqualTo: true)
                              .orderBy('timeValue')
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
                              return const Text('Tidak ada jam tersedia');
                            }

                            final slots = snapshot.data!.docs;

                            return DropdownButtonFormField<String>(
                              value: selectedTimeSlot,
                              decoration: const InputDecoration(
                                labelText: 'Jam yang Tersedia',
                                border: OutlineInputBorder(),
                              ),
                              items: slots.map((doc) {
                                final data =
                                    doc.data() as Map<String, dynamic>;
                                return DropdownMenuItem<String>(
                                  value: data['time'],
                                  child: Text(data['time']),
                                );
                              }).toList(),
                              onChanged: (value) {
                                setState(() {
                                  selectedTimeSlot = value;
                                });
                              },
                              validator: (value) {
                                if (value == null || value.isEmpty) {
                                  return 'Pilih jam yang tersedia';
                                }
                                return null;
                              },
                            );
                          },
                        ),

                        const SizedBox(height: 16),

                        /// CATATAN
                        TextFormField(
                          controller: _noteController,
                          maxLines: 3,
                          decoration: const InputDecoration(
                            labelText: 'Catatan (Opsional)',
                            border: OutlineInputBorder(),
                          ),
                        ),

                        const SizedBox(height: 20),

                        /// MAP
                        SizedBox(
                          height: 220,
                          child: FlutterMap(
                            mapController: mapController,
                            options: MapOptions(
                              initialCenter: LatLng(-6.2, 106.816666),
                              initialZoom: 13,
                              onTap: (_, latlng) async {
                                pickedLocation = latlng;
                                await _reverseGeocode(latlng);
                                setState(() {});
                              },
                            ),
                            children: [
                              TileLayer(
                                urlTemplate:
                                    "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                                subdomains: const ['a', 'b', 'c'],
                              ),
                              if (pickedLocation != null)
                                MarkerLayer(
                                  markers: [
                                    Marker(
                                      point: pickedLocation!,
                                      width: 40,
                                      height: 40,
                                      child: const Icon(
                                        Icons.location_on,
                                        color: Colors.red,
                                        size: 40,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 8),

                        isReverseLoading
                            ? const Text('Mencari alamat...')
                            : Text(pickedAddress ?? 'Belum memilih lokasi'),

                        const SizedBox(height: 16),

                        /// TOMBOL LOKASI DI TENGAH
                        Center(
                          child: ElevatedButton.icon(
                            onPressed: _getCurrentLocation,
                            icon: const Icon(Icons.my_location),
                            label: const Text('Gunakan Lokasi Saya'),
                          ),
                        ),

                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: ElevatedButton(
                onPressed: _isFormFilled ? _onSubmit : null,
                child: const Text('Lanjut ke Checkout'),
              ),
            ),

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
      ),
    );
  }
}