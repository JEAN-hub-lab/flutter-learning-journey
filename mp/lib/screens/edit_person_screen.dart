import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../helpers/database_helper.dart';
import '../models/contact.dart';

class EditPersonScreen extends StatefulWidget {
  const EditPersonScreen({super.key});

  @override
  State<EditPersonScreen> createState() => _EditPersonScreenState();
}

class _EditPersonScreenState extends State<EditPersonScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // ใช้ late เพื่อรอรับค่า
  late TextEditingController nameCtrl;
  late TextEditingController phoneCtrl;
  
  // ตัวแปรเก็บสถานะ
  String photoPath = 'assets/images/default.jpg';
  int? id;
  bool _isInit = true; // ตัวกันไม่ให้โหลดค่าเดิมทับตอนเลือกรูป

  final ImagePicker _picker = ImagePicker();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    
    // กันไม่ให้รันซ้ำเมื่อ setState (เช่น ตอนเลือกรูป)
    if (_isInit) {
      final c = ModalRoute.of(context)!.settings.arguments as Contact;
      id = c.id;
      nameCtrl = TextEditingController(text: c.name);
      phoneCtrl = TextEditingController(text: c.phoneNumber);
      photoPath = c.photoPath;
      _isInit = false;
    }
  }

  @override
  void dispose() {
    nameCtrl.dispose();
    phoneCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFromGallery() async {
    final XFile? img = await _picker.pickImage(
        source: ImageSource.gallery, imageQuality: 70);
    if (img != null) setState(() => photoPath = img.path);
  }

  Future<void> _pickFromCamera() async {
    final XFile? img = await _picker.pickImage(
        source: ImageSource.camera, imageQuality: 70);
    if (img != null) setState(() => photoPath = img.path);
  }

  Future<void> _chooseFromAssets() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            _buildAssetTile('A'),
            _buildAssetTile('B'),
            _buildAssetTile('C'),
          ],
        ),
      ),
    );

    if (result != null) {
      setState(() => photoPath = result);
    }
  }

  Widget _buildAssetTile(String name) {
    return ListTile(
      leading: Image.asset('assets/images/$name.jpg', width: 40, height: 40),
      title: Text('Image $name'),
      onTap: () => Navigator.pop(context, 'assets/images/$name.jpg'),
    );
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(ctx);
                _pickFromGallery();
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(ctx);
                _pickFromCamera();
              },
            ),
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text('Choose from assets'),
              onTap: () {
                Navigator.pop(ctx);
                _chooseFromAssets();
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    Widget preview = photoPath.startsWith('assets/')
        ? CircleAvatar(radius: 60, backgroundImage: AssetImage(photoPath))
        : CircleAvatar(radius: 60, backgroundImage: FileImage(File(photoPath)));

    return Scaffold(
      appBar: AppBar(title: const Text('Edit Contact')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: SingleChildScrollView(
          child: Column(
            children: [
              GestureDetector(onTap: _showPickerOptions, child: preview),
              const SizedBox(height: 12),
              ElevatedButton.icon(
                onPressed: _showPickerOptions,
                icon: const Icon(Icons.photo_camera),
                label: const Text('Change Photo'),
              ),
              const SizedBox(height: 16),
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(labelText: 'Name'),
                      validator: (v) => (v == null || v.isEmpty) ? 'Enter name' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: phoneCtrl,
                      decoration: const InputDecoration(labelText: 'Phone Number'),
                      keyboardType: TextInputType.phone,
                      validator: (v) => (v == null || v.isEmpty) ? 'Enter phone' : null,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        if (_formKey.currentState!.validate()) {
                          // สร้าง Object และระบุว่าต้อง Sync ใหม่ (isSynced: 0)
                          final updated = Contact(
                            id: id,
                            name: nameCtrl.text,
                            phoneNumber: phoneCtrl.text,
                            photoPath: photoPath,
                            isSynced: 0, // 🔥 สำคัญมากสำหรับ Lab 8
                            updatedAt: DateTime.now().millisecondsSinceEpoch,
                          );

                          await DatabaseHelper().updateContact(updated);
                          
                          if (mounted) {
                            Navigator.pop(context, updated);
                          }
                        }
                      },
                      child: const Text('Update Person'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}