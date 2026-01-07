import 'package:sqflite/sqflite.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contact.dart';
import '../helpers/database_helper.dart';

class FirebaseService {
  static final FirebaseService _instance = FirebaseService._internal();
  factory FirebaseService() => _instance;
  FirebaseService._internal();

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference get _contactsRef => _firestore.collection('contacts');

  // PUSH LOCAL -> FIREBASE
  Future<void> syncLocalToFirebase() async {
    final db = DatabaseHelper();
    final unsyncedContacts = await db.getUnsyncedContacts();

    for (final c in unsyncedContacts) {
      if (c.id == null) continue;

      try {
        await _contactsRef.doc(c.id.toString()).set({
          'name': c.name,
          'phoneNumber': c.phoneNumber,
          'photoPath': c.photoPath,
          'updatedAt': c.updatedAt, // ✅ ใช้เวลาจริงของ Object
        });

        // Mark Synced
        await db.markAsSynced(c.id!);
        print("Synced to cloud: ${c.name}");
      } catch (e) {
        print("Sync Error (Push): $e");
      }
    }
  }

  // PULL FIREBASE -> LOCAL
  Future<void> syncFirebaseToLocal() async {
    final db = DatabaseHelper();
    try {
      final snapshot = await _contactsRef.get();

      for (final doc in snapshot.docs) {
        final data = doc.data() as Map<String, dynamic>;
        
        // สร้าง Object จาก Cloud
        final cloudContact = Contact(
          id: int.tryParse(doc.id),
          name: data['name'] ?? '',
          phoneNumber: data['phoneNumber'] ?? '',
          photoPath: data['photoPath'] ?? 'assets/images/default.jpg',
          updatedAt: data['updatedAt'] as int?,
          isSynced: 1, // มาจาก Cloud แปลว่า Sync แล้ว
        );

        // เช็คก่อน Insert/Update ว่าของใครใหม่กว่า (Conflict Resolution)
        // แต่ใน Lab นี้อนุโลมให้ทับได้เลย หรือจะเช็ค updatedAt ก็ได้
        if (cloudContact.id != null) {
          // ใช้ insertContact แบบปกติไม่ได้เพราะมันจะ reset isSynced เป็น 0
          // เราต้อง insert แบบ manual หรือแก้ DB helper (แต่ง่ายสุดคือยอม insert แล้ว mark synced)
          
          // *หมายเหตุ: เพื่อความง่ายใน Lab ใช้ Logic แบบ Upsert ธรรมดา*
          final existing = await db.getContactById(cloudContact.id!);
          
          if (existing == null || cloudContact.updatedAt >= existing.updatedAt) {
             // ถ้าไม่มีในเครื่อง หรือ บน Cloud ใหม่กว่า -> เซฟลงเครื่อง
             // เราใช้ DatabaseHelper.database โดยตรงเพื่อเลี่ยง Logic auto-unsync ใน insertContact
             final database = await db.database;
             await database.insert(
               'contacts', 
               cloudContact.toMap(),
               conflictAlgorithm: ConflictAlgorithm.replace
             );
          }
        }
      }
      print("Sync from cloud completed");
    } catch (e) {
      print("Sync Error (Pull): $e");
    }
  }

  // FULL SYNC
  Future<void> fullSync() async {
    await syncLocalToFirebase();
    await syncFirebaseToLocal();
  }

  // DELETE
  Future<void> deleteFromFirebase(int id) async {
    try {
      await _contactsRef.doc(id.toString()).delete();
    } catch (e) {
      print("Delete Error: $e");
    }
  }
}