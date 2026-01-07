import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/contact.dart';

class CompanyService {
  // ฟังก์ชันดึงข้อมูลจาก JSONPlaceholder
  Future<List<Contact>> fetchCompanyContacts() async {
    // 1. กำหนด URL (ไปที่ /users เพื่อขอรายชื่อ)
    final uri = Uri.https('jsonplaceholder.typicode.com', '/users');

    // 2. กำหนด Header (เพื่อบอกว่าเราเป็น Browser ทั่วไป กันโดนบล็อก)
    final headers = {
      'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36',
    };

    // 3. ยิง Request แบบ GET
    final response = await http.get(uri, headers: headers);

    if (response.statusCode == 200) {
      // 4. ถ้าสำเร็จ แปลง JSON เป็น List ของ Contact
      List<dynamic> list = jsonDecode(response.body);
      return list.map((json) => Contact.fromApi(json)).toList();
    } else {
      throw Exception('Failed to load company contacts');
    }
  }
}