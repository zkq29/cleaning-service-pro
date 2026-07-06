import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class TimeSlotCrudScreen extends StatefulWidget {
  const TimeSlotCrudScreen({super.key});

  @override
  State<TimeSlotCrudScreen> createState() => _TimeSlotCrudScreenState();
}

class _TimeSlotCrudScreenState extends State<TimeSlotCrudScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _timeController = TextEditingController();

  int _convertToTimeValue(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 100 + int.parse(parts[1]);
  }

  bool _isValidTime(String time) {
    final regex = RegExp(r'^([01]\d|2[0-3]):[0-5]\d$');
    return regex.hasMatch(time);
  }

  // ================= ADD =================
  Future<void> _addTimeSlot() async {
    final input = _timeController.text.trim();

    if (!_isValidTime(input)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Format jam harus HH:mm (contoh 07:00)'),
        ),
      );
      return;
    }

    final timeValue = _convertToTimeValue(input);

    await _firestore.collection('time_slots').add({
      'time': input,
      'timeValue': timeValue,
      'isActive': true,
      'createdAt': Timestamp.now(),
    });

    _timeController.clear();
  }

  // ================= EDIT =================
  Future<void> _editTimeSlot(String id, String oldTime) async {
    final controller = TextEditingController(text: oldTime);

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Jam'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.datetime,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9:]')),
          ],
          decoration: const InputDecoration(
            hintText: 'HH:mm (contoh 07:00)',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              final input = controller.text.trim();

              if (!_isValidTime(input)) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Format jam harus HH:mm'),
                  ),
                );
                return;
              }

              await _firestore
                  .collection('time_slots')
                  .doc(id)
                  .update({
                'time': input,
                'timeValue': _convertToTimeValue(input),
              });

              Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  // ================= TOGGLE =================
  Future<void> _toggleStatus(String id, bool current) async {
    await _firestore.collection('time_slots').doc(id).update({
      'isActive': !current,
    });
  }

  // ================= DELETE =================
  Future<void> _deleteTimeSlot(String id) async {
    await _firestore.collection('time_slots').doc(id).delete();
  }

  @override
  void dispose() {
    _timeController.dispose();
    super.dispose();
  }

  // ================= UI =================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kelola Jam Layanan')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            /// ===== INPUT JAM =====
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _timeController,
                    keyboardType: TextInputType.datetime,
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(RegExp(r'[0-9:]')),
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Jam',
                      hintText: 'Contoh: 07:00',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _addTimeSlot,
                  child: const Text('Tambah'),
                ),
              ],
            ),

            const SizedBox(height: 20),

            /// ===== LIST JAM =====
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('time_slots')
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
                    return const Center(
                      child: Text('Belum ada jam'),
                    );
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                      final doc = docs[i];
                      final data =
                          doc.data() as Map<String, dynamic>;

                      final bool isActive = data['isActive'];

                      return Card(
                        child: ListTile(
                          title: Text(data['time']),
                          subtitle: Text(
                            isActive ? 'Aktif' : 'Nonaktif',
                            style: TextStyle(
                              color:
                                  isActive ? Colors.green : Colors.red,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          leading: Switch(
                            value: isActive,
                            onChanged: (_) =>
                                _toggleStatus(doc.id, isActive),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.edit),
                                onPressed: isActive
                                    ? () => _editTimeSlot(
                                          doc.id,
                                          data['time'],
                                        )
                                    : null,
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete),
                                onPressed: () =>
                                    _deleteTimeSlot(doc.id),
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