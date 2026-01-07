import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart'; // 1. เพิ่มบรรทัดนี้

import 'helpers/database_helper.dart';
import 'screens/home_screen.dart';
import 'screens/add_person_screen.dart';
import 'screens/edit_person_screen.dart';
import 'screens/view_person_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 2. แก้บรรทัดนี้ ให้มี options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await DatabaseHelper().database;

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Contact App',
      debugShowCheckedModeBanner: false,

      // หน้าแรก
      initialRoute: '/',

      // Routes
      routes: {
        '/': (_) => const HomeScreen(),
        '/add_person': (_) => const AddPersonScreen(),
        '/edit_person': (_) => const EditPersonScreen(),
        '/view_person': (_) => const ViewPersonScreen(),
      },

      // fallback กัน route error (อาจารย์ชอบ)
      onUnknownRoute: (_) => MaterialPageRoute(
        builder: (_) => const Scaffold(
          body: Center(child: Text('Page not found')),
        ),
      ),
    );
  }
}

