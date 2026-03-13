import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../providers/document_provider.dart';

class MedicalGalleryScreen extends StatelessWidget {
  const MedicalGalleryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final docProvider = Provider.of<DocumentProvider>(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7FA),
      appBar: AppBar(
        title: const Text("Tıbbi Belge Kasası"),
        centerTitle: true,
      ),
      body: docProvider.documents.isEmpty
          ? _buildEmptyState()
          : GridView.builder(
              padding: const EdgeInsets.all(20),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 15,
                mainAxisSpacing: 15,
                childAspectRatio: 0.75,
              ),
              itemCount: docProvider.documents.length,
              itemBuilder: (context, index) {
                final doc = docProvider.documents[index];
                return _buildDocumentCard(context, doc);
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDocumentSheet(context),
        label: const Text("Yeni Belge"),
        icon: const Icon(Icons.add_a_photo_rounded),
        backgroundColor: const Color(0xFF0056b3),
        foregroundColor: Colors.white,
      ),
    );
  }

  Widget _buildDocumentCard(BuildContext context, dynamic doc) {
    return Card(
      elevation: 2,
      shadowColor: Colors.black12,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: InkWell(
        onTap: () {
          // İleride buraya resme tıklayınca tam ekran açma eklenebilir
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  Image.file(
                    File(doc.imagePath),
                    fit: BoxFit.cover,
                    width: double.infinity,
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () => Provider.of<DocumentProvider>(context, listen: false).deleteDocument(doc.id),
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
                        child: const Icon(Icons.delete_outline, color: Colors.red, size: 18),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    doc.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0056b3).withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      doc.category,
                      style: const TextStyle(color: Color(0xFF0056b3), fontSize: 10, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDocumentSheet(BuildContext context) {
    final TextEditingController titleController = TextEditingController();
    String selectedCategory = "Tahlil";
    XFile? pickedFile;
    final ImagePicker picker = ImagePicker();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) => Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
          ),
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
            left: 25, right: 25, top: 25,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 50, height: 5, decoration: BoxDecoration(color: Colors.grey[300], borderRadius: BorderRadius.circular(10)))),
                const SizedBox(height: 20),
                const Text("Belge Bilgileri", style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                const SizedBox(height: 20),
                TextField(
                  controller: titleController,
                  decoration: InputDecoration(
                    hintText: "Belge Adı (örn: Kan Sayımı 2026)",
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
                  ),
                ),
                const SizedBox(height: 20),
                const Text("Kategori", style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: ["Tahlil", "Reçete", "Rapor"].map((cat) {
                    return ChoiceChip(
                      label: Text(cat),
                      selected: selectedCategory == cat,
                      onSelected: (val) => setModalState(() => selectedCategory = cat),
                      selectedColor: const Color(0xFF0056b3).withOpacity(0.2),
                      labelStyle: TextStyle(color: selectedCategory == cat ? const Color(0xFF0056b3) : Colors.black87),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 25),
                if (pickedFile == null)
                  Row(
                    children: [
                      Expanded(
                        child: _buildSourceButton(
                          icon: Icons.camera_alt_rounded,
                          label: "Kamera",
                          onTap: () async {
                            final file = await picker.pickImage(source: ImageSource.camera, imageQuality: 70);
                            setModalState(() => pickedFile = file);
                          },
                        ),
                      ),
                      const SizedBox(width: 15),
                      Expanded(
                        child: _buildSourceButton(
                          icon: Icons.photo_library_rounded,
                          label: "Galeri",
                          onTap: () async {
                            final file = await picker.pickImage(source: ImageSource.gallery, imageQuality: 70);
                            setModalState(() => pickedFile = file);
                          },
                        ),
                      ),
                    ],
                  )
                else
                  ClipRRect(
                    borderRadius: BorderRadius.circular(15),
                    child: Stack(
                      children: [
                        Image.file(File(pickedFile!.path), height: 150, width: double.infinity, fit: BoxFit.cover),
                        Positioned(right: 10, top: 10, child: IconButton(onPressed: () => setModalState(() => pickedFile = null), icon: const Icon(Icons.cancel, color: Colors.white))),
                      ],
                    ),
                  ),
                const SizedBox(height: 30),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.isNotEmpty && pickedFile != null) {
                      Provider.of<DocumentProvider>(context, listen: false).addDocument(
                        titleController.text,
                        pickedFile!.path,
                        selectedCategory,
                      );
                      HapticFeedback.mediumImpact();
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0056b3),
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                  ),
                  child: const Text("Kasaya Ekle", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSourceButton({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(color: Colors.grey[100], borderRadius: BorderRadius.circular(15)),
        child: Column(
          children: [Icon(icon, color: const Color(0xFF0056b3)), const SizedBox(height: 8), Text(label)],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_copy_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          Text("Kasanız Boş", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.grey[600])),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text("Tahlil, reçete ve raporlarınızı burada güvenle saklayabilirsiniz.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey[500])),
          ),
        ],
      ),
    );
  }
}