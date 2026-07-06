import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'service_list_screen.dart';

class CategoryCrudScreen extends StatefulWidget {
  const CategoryCrudScreen({super.key});

  @override
  State<CategoryCrudScreen> createState() => _CategoryCrudScreenState();
}

class _CategoryCrudScreenState extends State<CategoryCrudScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _descController = TextEditingController();

  final List<String> _assetOptions = [
    'assets/images/categories/rumah.jpg',
    'assets/images/categories/apartemen.jpg',
    'assets/images/categories/kantor.jpg',
  ];

  final List<String> _coverOptions = [
    'assets/images/categories/cover_rumah.jpg',
    'assets/images/categories/cover_apartemen.jpg',
    'assets/images/categories/cover_kantor.jpg',
  ];

  String? _selectedAsset;
  String? _selectedCover;

  // ADD
  Future<void> _addCategory() async {
    if (_nameController.text.isEmpty ||
        _descController.text.isEmpty ||
        _selectedAsset == null ||
        _selectedCover == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Semua field wajib diisi")),
      );
      return;
    }

    await _firestore.collection('service_categories').add({
      'name': _nameController.text.trim(),
      'description': _descController.text.trim(),
      'asset': _selectedAsset,
      'coverAsset': _selectedCover,
      'createdAt': Timestamp.now(),
    });

    _nameController.clear();
    _descController.clear();
    setState(() {
      _selectedAsset = null;
      _selectedCover = null;
    });
  }

  // DELETE
  Future<void> _deleteCategory(String id) async {
    await _firestore.collection('service_categories').doc(id).delete();
  }

  // EDIT
  void _editCategory(DocumentSnapshot doc) {
    final nameCtrl = TextEditingController(text: doc['name']);
    final descCtrl = TextEditingController(text: doc['description']);

    String asset = doc['asset'];
    String cover = doc['coverAsset'];

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Edit Kategori"),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(controller: nameCtrl),
              const SizedBox(height: 8),
              TextField(
                controller: descCtrl,
                minLines: 3,
                maxLines: 5,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  labelText: "Deskripsi",
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                value: asset,
                decoration: const InputDecoration(labelText: "Icon"),
                items: _assetOptions.map((e) {
                  return DropdownMenuItem(
                    value: e,
                    child: Row(
                      children: [
                        Image.asset(e, width: 40),
                        const SizedBox(width: 8),
                        Text(e.split('/').last),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (v) => asset = v!,
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                value: cover,
                decoration: const InputDecoration(labelText: "Cover"),
                items: _coverOptions.map((e) {
                  return DropdownMenuItem(
                    value: e,
                    child: Text(e.split('/').last),
                  );
                }).toList(),
                onChanged: (v) => cover = v!,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Batal"),
          ),
          ElevatedButton(
            onPressed: () async {
              await _firestore
                  .collection('service_categories')
                  .doc(doc.id)
                  .update({
                'name': nameCtrl.text.trim(),
                'description': descCtrl.text.trim(),
                'asset': asset,
                'coverAsset': cover,
              });
              Navigator.pop(context);
            },
            child: const Text("Simpan"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Kelola Kategori Layanan")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: "Nama Kategori"),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _descController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: "Deskripsi"),
            ),
            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: _selectedAsset,
              hint: const Text("Pilih Icon"),
              items: _assetOptions.map((e) {
                return DropdownMenuItem(
                  value: e,
                  child: Text(e.split('/').last),
                );
              }).toList(),
              onChanged: (v) => setState(() => _selectedAsset = v),
            ),

            const SizedBox(height: 8),

            DropdownButtonFormField<String>(
              value: _selectedCover,
              hint: const Text("Pilih Cover"),
              items: _coverOptions.map((e) {
                return DropdownMenuItem(
                  value: e,
                  child: Text(e.split('/').last),
                );
              }).toList(),
              onChanged: (v) => setState(() => _selectedCover = v),
            ),

            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _addCategory,
              child: const Text("Tambah Kategori"),
            ),
            const Divider(),

            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore.collection('service_categories').snapshots(),
                builder: (context, snapshot) {
                  if (!snapshot.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  final docs = snapshot.data!.docs;

                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (_, i) {
                      final doc = docs[i];
                      final data = doc.data() as Map<String, dynamic>;

                      return ListTile(
                        leading: Image.asset(data['asset'], width: 40),
                        title: Text(data['name']),
                        subtitle: Text(data['description']),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => ServiceListScreen(
                                categoryId: doc.id,
                                categoryName: data['name'],
                              ),
                            ),
                          );
                        },
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              onPressed: () => _editCategory(doc),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete),
                              onPressed: () => _deleteCategory(doc.id),
                            ),
                          ],
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}