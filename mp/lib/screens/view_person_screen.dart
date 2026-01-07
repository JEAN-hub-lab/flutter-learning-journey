import 'dart:io';
import 'package:flutter/material.dart';
import '../models/contact.dart';
import '../helpers/database_helper.dart';

class ViewPersonScreen extends StatefulWidget {
  const ViewPersonScreen({super.key});

  @override
  State<ViewPersonScreen> createState() => _ViewPersonScreenState();
}

class _ViewPersonScreenState extends State<ViewPersonScreen> {
  Contact? _contact;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // รับ argument แค่ครั้งเดียว
    _contact ??=
        ModalRoute.of(context)!.settings.arguments as Contact;
  }

  /// โหลดข้อมูลล่าสุดจาก SQLite
  Future<void> _reloadContact() async {
    if (_contact?.id == null) return;

    final fresh =
        await DatabaseHelper().getContactById(_contact!.id!);

    if (fresh != null && mounted) {
      setState(() {
        _contact = fresh;
      });
    }
  }

  /// แสดงรูปแบบปลอดภัย
  Widget _avatar(String? path) {
    const double radius = 60;

    if (path == null || path.isEmpty) {
      return const CircleAvatar(
        radius: radius,
        child: Icon(Icons.person, size: 40),
      );
    }

    if (path.startsWith('assets/')) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: AssetImage(path),
      );
    }

    final file = File(path);
    if (file.existsSync()) {
      return CircleAvatar(
        radius: radius,
        backgroundImage: FileImage(file),
      );
    }

    // fallback
    return const CircleAvatar(
      radius: radius,
      backgroundImage: AssetImage('assets/images/default.jpg'),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_contact == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_contact!.name),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _avatar(_contact!.photoPath),
            const SizedBox(height: 24),

            Text(
              _contact!.name,
              style: const TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              _contact!.phoneNumber,
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 32),

            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                /// EDIT
                ElevatedButton.icon(
                  icon: const Icon(Icons.edit),
                  label: const Text('Edit'),
                  onPressed: () async {
                    await Navigator.pushNamed(
                      context,
                      '/edit_person',
                      arguments: _contact,
                    );

                    // หลังแก้ → reload จาก DB
                    await _reloadContact();
                  },
                ),

                const SizedBox(width: 16),

                /// DELETE
                ElevatedButton.icon(
                  icon: const Icon(Icons.delete),
                  label: const Text('Delete'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                  ),
                  onPressed: () async {
                    await DatabaseHelper()
                        .deleteContact(_contact!.id!);

                    if (mounted) {
                      Navigator.pop(context, true);
                    }
                  },
                ),
              ],
            )
          ],
        ),
      ),
    );
  }
}
