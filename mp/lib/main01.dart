import 'package:flutter/material.dart';
import 'screens/splash_screen.dart'; // import ไฟล์นี้
import 'screens/login_screen.dart'; // import ไฟล์นี้ไว้ด้วย เพราะ Splash จะเรียกใช้ตอนเปลี่ยนหน้า

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // เก็บส่วนนี้ไว้ถูกแล้วครับ จำเป็นสำหรับการใช้ Database ในอนาคต
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CancerColony AI',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Color(0xFFFFFFFF),
        fontFamily: 'Roboto', 
        // ถ้าใน pubspec.yaml ไม่ได้ลง font ไว้ มันจะใช้ Default ของเครื่อง ซึ่งไม่ error ครับ ใช้ได้เลย
      ),
      // แก้ตรงนี้ครับ ให้เริ่มที่ SplashScreen
      home: SplashScreen(), 
    );
  }
}