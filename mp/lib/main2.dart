import 'package:flutter/material.dart'; // นำเข้า Material widget ที่ใช้สร้าง UI แบบ Material Design

void main() {
  runApp(const MainApp()); // เริ่มแอปโดยใช้ MainApp เป็น widget หลัก
}

class MainApp extends StatelessWidget { // สร้างคลาส MainApp แบบ StatelessWidget (ไม่มีการเปลี่ยนแปลงข้อมูลภายใน)
  const MainApp({super.key}); // คอนสตรัคเตอร์แบบ const เพื่อเพิ่มประสิทธิภาพ

  @override
  Widget build(BuildContext context) {
    return MaterialApp( // ตัวครอบแอปหลัก ใช้จัดการธีมและ navigation
      debugShowCheckedModeBanner: false, // ซ่อนแถบ debug มุมขวาบน
      theme: ThemeData( // กำหนดธีมของแอป
        colorScheme: ColorScheme.fromSwatch().copyWith(
          primary: Colors.green, // สีหลักของแอป (ใช้ใน AppBar, FloatingActionButton)
        ),
      ),
      home: const CounterArea(), // กำหนดหน้าแรกของแอปเป็น CounterArea
    );
  }
}

class CounterArea extends StatefulWidget { // StatefulWidget ใช้เมื่อมีข้อมูลที่เปลี่ยนแปลงได้
  const CounterArea({super.key}); // คอนสตรัคเตอร์แบบ const

  @override
  State<CounterArea> createState() => _CounterAreaState(); // สร้าง State ให้ widget นี้
}

class _CounterAreaState extends State<CounterArea> { // คลาส state ที่เก็บข้อมูลที่เปลี่ยนได้ เช่น _counter
  int _counter = 0; // ตัวแปรนับจำนวน เริ่มต้นที่ 0

  @override
  Widget build(BuildContext context) {
    return Scaffold( // Scaffold เป็นโครงหน้าจอหลัก มี AppBar, body, floatingActionButton
      appBar: AppBar(
        title: const Text('Counter'), // ข้อความหัวแอป
        backgroundColor: Theme.of(context).colorScheme.primary, // ใช้สี primary จาก theme (คือสีเขียว)
        foregroundColor: Colors.white, // สีตัวอักษรใน AppBar
      ),
      body: Center( // จัดให้องค์ประกอบภายในอยู่กลางหน้าจอ
        child: Column( // วาง widget เรียงจากบนลงล่าง
          mainAxisAlignment: MainAxisAlignment.center, // จัด widget ให้อยู่ตรงกลางในแนวตั้ง
          children: [
            const Text('กดปุ่มเพื่อเพิ่มการนับจำนวน'), // ข้อความอธิบายการใช้งาน
            Text(
              '$_counter', // แสดงค่าปัจจุบันของตัวแปร _counter
              style: const TextStyle(
                fontSize: 60, // ขนาดตัวอักษรใหญ่
                color: Colors.amber, // สีเหลืองของตัวเลข
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton( // ปุ่มลอยมุมขวาล่าง
        onPressed: () { // เมื่อต้องการกดปุ่ม
          setState(() { // แจ้ง Flutter ว่าข้อมูลมีการเปลี่ยนแปลง → UI จะรีเฟรชใหม่
            _counter = _counter + 1; // เพิ่มตัวนับทีละ 1
          });
        },
        child: const Icon(Icons.add), // ไอคอนเครื่องหมาย +
      ),
    );
  }
}