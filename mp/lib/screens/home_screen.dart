import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../helpers/database_helper.dart';
import '../models/contact.dart';
import '../services/firebase_service.dart';
import '../services/company_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  List<Contact> contacts = [];
  bool loading = true;
  String keyword = '';
  
  final _companyService = CompanyService();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // โหลดข้อมูลเสร็จแล้วเช็ค First Run ต่อ
    _initLoad().then((_) => _checkFirstRun());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _refresh();
    }
  }

  Future<void> _initLoad() async {
    await _reloadLocalData();
    try {
      FirebaseService()
          .fullSync()
          .timeout(const Duration(seconds: 5))
          .then((_) => _reloadLocalData())
          .catchError((e) {
            print("Auto-sync timeout: $e");
          });
    } catch (e) {
      print("Init load error: $e");
    }
  }

  // 🔥 ฟังก์ชันนี้คือตัวที่หายไปครับ ผมเติมให้แล้ว 🔥
  Future<void> _reloadLocalData() async {
    if (!mounted) return;
    
    // โหลดข้อมูลตาม keyword (ถ้ามีค้นหา)
    final data = keyword.isEmpty
        ? await DatabaseHelper().getContacts()
        : await DatabaseHelper().searchContacts(keyword);

    if (mounted) {
      setState(() {
        contacts = data;
        loading = false;
      });
    }
  }

  // --- Challenge B: First Run Logic ---
  Future<void> _checkFirstRun() async {
    final prefs = await SharedPreferences.getInstance();
    bool isFirstRun = prefs.getBool('isFirstRun') ?? true;

    if (isFirstRun) {
      print("First Run: Importing Data...");
      try {
        // 1. ลงเครื่อง
        int count = await _fetchAndSaveApiContacts();
        
        // 2. ถ้ามีข้อมูลใหม่ ให้ยิงขึ้น Firebase ทันที
        if (count > 0) {
           await FirebaseService().fullSync(); 
        }

        await _reloadLocalData();
        
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Welcome! Imported & Synced company directory.')),
          );
        }
      } catch (e) {
        print("Auto import error: $e");
      }
      // บันทึกว่าไม่ใช่ครั้งแรกแล้ว
      await prefs.setBool('isFirstRun', false);
    }
  }

  // --- Helper Function: Fetch & Deduplicate (Challenge A) ---
  Future<int> _fetchAndSaveApiContacts() async {
    List<Contact> apiContacts = await _companyService.fetchCompanyContacts();
    int count = 0;

    for (var newContact in apiContacts) {
      // เช็คว่าชื่อซ้ำไหม
      bool exists = contacts.any((c) => c.name == newContact.name);
      
      if (!exists) {
        // บันทึกลงเครื่อง (isSynced = 0)
        await DatabaseHelper().insertContact(newContact);
        count++;
      }
    }
    return count;
  }

  // --- Challenge C: Pull-to-Refresh ---
  Future<void> _refresh() async {
    try {
      // 1. ดึงจาก API ลงเครื่องก่อน
      await _fetchAndSaveApiContacts();

      // 2. แล้วค่อยสั่ง Sync (ส่งของใหม่ขึ้น Cloud)
      await FirebaseService().fullSync().timeout(const Duration(seconds: 5));
      
    } catch (e) {
      print("Sync error: $e");
    }
    await _reloadLocalData();
  }

  // ปุ่มกด Import (Manual)
  void _importContacts() async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Checking company directory...')),
      );

      // 1. ลงเครื่อง
      int newCount = await _fetchAndSaveApiContacts();

      if (newCount > 0) {
        // 2. สั่ง Sync ขึ้น Firebase ต่อทันที
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
             const SnackBar(content: Text('Syncing new contacts to Cloud...')),
          );
        }
        await FirebaseService().fullSync();
      }

      await _reloadLocalData();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(newCount > 0 
              ? 'Imported & Synced $newCount new contacts!' 
              : 'No new contacts found.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: $e')));
      }
    }
  }

  Widget _avatar(String path) {
    if (path.startsWith('assets/')) {
      return CircleAvatar(backgroundImage: AssetImage(path));
    }
    final f = File(path);
    if (f.existsSync()) {
      return CircleAvatar(backgroundImage: FileImage(f));
    }
    return const CircleAvatar(backgroundImage: AssetImage('assets/images/default.jpg'));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Contacts'),
        actions: [
          IconButton(
            icon: const Icon(Icons.cloud_download),
            tooltip: 'Import Company Directory',
            onPressed: _importContacts,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Search...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (val) {
                keyword = val;
                _reloadLocalData();
              },
            ),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refresh,
              child: loading
                  ? const Center(child: CircularProgressIndicator())
                  : ListView.builder(
                      itemCount: contacts.length,
                      itemBuilder: (ctx, i) {
                        final c = contacts[i];
                        return Dismissible(
                          key: Key(c.id.toString()),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            color: Colors.red,
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          onDismissed: (direction) async {
                            await DatabaseHelper().deleteContact(c.id!);
                            try {
                               await FirebaseService().deleteFromFirebase(c.id!);
                            } catch (e) {
                               print("Delete cloud failed: $e");
                            }
                            setState(() {
                              contacts.removeAt(i);
                            });
                            _reloadLocalData();
                          },
                          child: ListTile(
                            leading: _avatar(c.photoPath),
                            title: Text(c.name),
                            subtitle: Row(
                              children: [
                                Text(c.phoneNumber),
                                const SizedBox(width: 8),
                                Icon(
                                  c.isSynced == 1 ? Icons.check_circle : Icons.cloud_upload,
                                  size: 14,
                                  color: c.isSynced == 1 ? Colors.green : Colors.grey,
                                )
                              ],
                            ),
                            onTap: () async {
                              await Navigator.pushNamed(context, '/view_person', arguments: c);
                              _refresh();
                            },
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.pushNamed(context, '/add_person');
          _refresh();
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}