import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../helpers/database_helper.dart';
import '../models/contact.dart';

class AddPersonScreen extends StatefulWidget {
  const AddPersonScreen({super.key});

  @override
  State<AddPersonScreen> createState() => _AddPersonScreenState();
}

class _AddPersonScreenState extends State<AddPersonScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  String _photoPath = 'assets/images/default.jpg';
  bool _saving = false;

  // -----------------------
  // IMAGE PICKERS
  // -----------------------
  Future<void> _pick(ImageSource source) async {
    final img = await _picker.pickImage(
      source: source,
      imageQuality: 70,
    );

    if (img != null && mounted) {
      setState(() => _photoPath = img.path);
    }
  }

  Future<void> _pickFromAssets() async {
    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            for (final a in ['A', 'B', 'C'])
              ListTile(
                leading: Image.asset(
                  'assets/images/$a.jpg',
                  width: 40,
                  height: 40,
                ),
                title: Text(a),
                onTap: () =>
                    Navigator.pop(context, 'assets/images/$a.jpg'),
              ),
          ],
        ),
      ),
    );

    if (result != null && mounted) {
      setState(() => _photoPath = result);
    }
  }

  void _showImageOptions() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pick(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Camera'),
              onTap: () {
                Navigator.pop(context);
                _pick(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text('Choose Asset'),
              onTap: () {
                Navigator.pop(context);
                _pickFromAssets();
              },
            ),
          ],
        ),
      ),
    );
  }

  // -----------------------
  // AVATAR PREVIEW
  // -----------------------
  Widget _avatarPreview() {
    const radius = 60.0;

    if (_photoPath.startsWith('assets/')) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: AssetImage(_photoPath),
      );
    }

    final file = File(_photoPath);
    if (file.existsSync()) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(file),
      );
    }

    return const CircleAvatar(
      radius: radius,
      child: Icon(Icons.person, size: 40),
    );
  }

  // -----------------------
  // SAVE
  // -----------------------
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _saving = true);

    final contact = Contact(
      name: _nameCtrl.text.trim(),
      phoneNumber: _phoneCtrl.text.trim(),
      photoPath: _photoPath,
    );

    await DatabaseHelper().insertContact(contact);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Contact saved')),
    );

    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Contact')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            GestureDetector(
              onTap: _showImageOptions,
              child: _avatarPreview(),
            ),
            const SizedBox(height: 12),

            TextButton.icon(
              onPressed: _showImageOptions,
              icon: const Icon(Icons.photo_camera),
              label: const Text('Change Photo'),
            ),

            const SizedBox(height: 20),

            Form(
              key: _formKey,
              child: Column(
                children: [
                  TextFormField(
                    controller: _nameCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Name'),
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter name' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _phoneCtrl,
                    decoration:
                        const InputDecoration(labelText: 'Phone'),
                    keyboardType: TextInputType.phone,
                    validator: (v) =>
                        v == null || v.isEmpty ? 'Enter phone' : null,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            ElevatedButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const CircularProgressIndicator()
                  : const Text('Save Contact'),
            ),
          ],
        ),
      ),
    );
  }
}
