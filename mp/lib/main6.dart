import 'package:flutter/material.dart';
import 'package:mp/screens/ProfileScreen.dart';
import 'screens/add_person_page.dart';

void main() {
  runApp(const MyApp());
}

// Contact Model
class Contact {
  final String name;
  final String phoneNumber;
  final String imagePath;

  const Contact(this.name, this.phoneNumber, this.imagePath);
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Contact App Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const ContactListPage(title: 'Contact App'),
    );
  }
}

class ContactListPage extends StatefulWidget {
  const ContactListPage({super.key, required this.title});

  final String title;

  @override
  State<ContactListPage> createState() => _ContactListPageState();
}

class _ContactListPageState extends State<ContactListPage> {
  final List<Contact> contactList = [
    Contact("Parintorn", "062-779-8653", "assets/images/A.jpg"),
    Contact("Messi", "044-454-1545", "assets/images/B.jpg"),
    Contact("Ethan H.", "099-909-0099", "assets/images/C.jpg"),
  ];

  // ฟังก์ชันเพิ่มรายชื่อใหม่
  void addNewContact(String name, String phone) {
    setState(() {
      contactList.add(Contact(
        name,
        phone,
        "assets/images/default.jpg", // รูป default สำหรับผู้เพิ่มใหม่
      ));
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.add, color: Colors.white),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddPersonPage()),
              );

              if (result != null) {
                addNewContact(result['name'], result['phone']);
              }
            },
          ),
        ],
      ),

      body: ListView.builder(
        itemCount: contactList.length,
        itemBuilder: (context, index) {
          final contact = contactList[index];

          return ListTile(
            leading: CircleAvatar(
              backgroundImage: AssetImage(contact.imagePath),
              backgroundColor: Colors.grey[300],
            ),
            title: Text(contact.name),
            subtitle: Text(contact.phoneNumber),
            trailing: const Icon(Icons.person),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ProfileScreen(contact: contact),
                ),
              );
            },
          );
        },
      ),
    );
  }
}