import 'dart:io';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/constants.dart';
import '../services/database_helper.dart';

class AddEditProjectScreen extends StatefulWidget {
  final int userId;
  final Map<String, dynamic>? project; // ถ้ามีค่าส่งมา = แก้ไข, ถ้า null = สร้างใหม่

  AddEditProjectScreen({required this.userId, this.project});

  @override
  _AddEditProjectScreenState createState() => _AddEditProjectScreenState();
}

class _AddEditProjectScreenState extends State<AddEditProjectScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _nameController = TextEditingController();
  final _drugController = TextEditingController();
  final _cellController = TextEditingController();
  final _concController = TextEditingController();
  
  String? _imagePath;
  bool _isProcessing = false;
  
  // ผลลัพธ์ (ถ้าสร้างใหม่จะเป็น null จนกว่าจะเลือกรูปและ process)
  int? _colonyCount;
  double? _avgSize;

  @override
  void initState() {
    super.initState();
    if (widget.project != null) {
      // โหมดแก้ไข: เติมข้อมูลเดิมลงไป
      _nameController.text = widget.project!['project_name'];
      _drugController.text = widget.project!['drug_name'];
      _cellController.text = widget.project!['cell_line'];
      _concController.text = widget.project!['concentration'];
      _imagePath = widget.project!['image_path'];
      _colonyCount = widget.project!['colony_count'];
      _avgSize = widget.project!['avg_size'];
    }
  }

  // ฟังก์ชันเลือกรูป + Mock Process (จำลอง AI หลังบ้าน)
  void _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _imagePath = pickedFile.path;
        _isProcessing = true; // เริ่มหมุนติ้วๆ
      });

      // จำลองเวลาประมวลผล 2 วินาที
      await Future.delayed(Duration(seconds: 2));

      setState(() {
        // Mock ผลลัพธ์แบบสุ่ม (ในระบบจริงค่านี้จะมาจาก Backend)
        _colonyCount = 10 + Random().nextInt(100); 
        _avgSize = 100 + Random().nextDouble() * 500;
        _isProcessing = false;
      });
    }
  }

  void _saveProject() async {
    if (_formKey.currentState!.validate()) {
      if (_imagePath == null) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Please upload an image')));
        return;
      }

      final data = {
        'user_id': widget.userId,
        'project_name': _nameController.text,
        'drug_name': _drugController.text,
        'cell_line': _cellController.text,
        'concentration': _concController.text,
        'image_path': _imagePath,
        'colony_count': _colonyCount ?? 0,
        'avg_size': _avgSize ?? 0.0,
        'created_at': DateTime.now().toIso8601String(),
      };

      if (widget.project == null) {
        // Create
        await DatabaseHelper.instance.createProject(data);
      } else {
        // Update (ต้องใส่ id เดิมไปด้วย)
        data['id'] = widget.project!['id'];
        await DatabaseHelper.instance.updateProject(data);
      }

      Navigator.pop(context); // กลับหน้าเดิม
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.project != null;
    return Scaffold(
      backgroundColor: kBackgroundColor,
      appBar: AppBar(
        title: Text(isEdit ? "Edit Project" : "New Project", style: TextStyle(color: kTextColor)),
        backgroundColor: Colors.white,
        iconTheme: IconThemeData(color: kTextColor),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Project Details", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 16),
              
              _buildTextField("Project Name", _nameController),
              SizedBox(height: 12),
              
              Row(
                children: [
                  Expanded(child: _buildTextField("Drug Name (e.g., Isal)", _drugController)),
                  SizedBox(width: 12),
                  Expanded(child: _buildTextField("Conc. (e.g., 10uM)", _concController)),
                ],
              ),
              SizedBox(height: 12),
              _buildTextField("Cell Line (e.g., A549)", _cellController),

              SizedBox(height: 30),
              Text("Analysis Image", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              SizedBox(height: 12),

              // ส่วนเลือกรูปภาพ
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: double.infinity,
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey[400]!),
                    image: _imagePath != null 
                        ? DecorationImage(image: FileImage(File(_imagePath!)), fit: BoxFit.cover)
                        : null,
                  ),
                  child: _imagePath == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo, size: 50, color: Colors.grey),
                            Text("Tap to upload & analyze", style: TextStyle(color: Colors.grey)),
                          ],
                        )
                      : null,
                ),
              ),

              SizedBox(height: 20),

              // ส่วนแสดงผลลัพธ์ (จะโชว์เมื่อ Process เสร็จ)
              if (_isProcessing)
                Center(child: Column(children: [CircularProgressIndicator(), SizedBox(height: 10), Text("Processing Image...")])),
              
              if (!_isProcessing && _colonyCount != null)
                Container(
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(12)),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildResultItem("Colony Count", "$_colonyCount", "cells"),
                      _buildResultItem("Avg Size", "${_avgSize!.toStringAsFixed(1)}", "µm²"),
                    ],
                  ),
                ),

              SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _saveProject,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: kPrimaryColor,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(isEdit ? "Update Project" : "Save Project", style: TextStyle(fontSize: 16, color: Colors.white)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
      validator: (val) => val!.isEmpty ? 'Required' : null,
    );
  }

  Widget _buildResultItem(String title, String value, String unit) {
    return Column(
      children: [
        Text(title, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: kPrimaryColor)),
        Text(unit, style: TextStyle(color: Colors.grey[600], fontSize: 12)),
      ],
    );
  }
}