class Contact {
  int? id;
  String name;
  String phoneNumber;
  String photoPath;
  int isSynced;  // 0=No, 1=Yes
  int updatedAt; // Timestamp

  Contact({
    this.id,
    required this.name,
    required this.phoneNumber,
    required this.photoPath,
    this.isSynced = 0,
    int? updatedAt,
  }) : updatedAt = updatedAt ?? DateTime.now().millisecondsSinceEpoch;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'phoneNumber': phoneNumber,
      'photoPath': photoPath,
      'isSynced': isSynced,
      'updatedAt': updatedAt,
    };
  }

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'] as int?,
      name: map['name'] as String,
      phoneNumber: map['phoneNumber'] as String,
      photoPath: map['photoPath'] as String? ?? 'assets/images/default.jpg',
      isSynced: (map['isSynced'] as int?) ?? 0,
      updatedAt: (map['updatedAt'] as int?) ?? DateTime.now().millisecondsSinceEpoch,
    );
  }

  factory Contact.fromApi(Map<String, dynamic> json) {
    return Contact(
      // ⚠️ เราไม่ใช้ ID จาก API เพราะเดี๋ยว SQLite จะสร้าง ID ใหม่ให้เอง (Auto Increment)
      name: json['name'],
      // API ส่งมาเป็น 'phone' แต่เราใช้ 'phoneNumber'
      phoneNumber: json['phone'],
      // API ไม่มีรูป เราเลยยัดรูป Default ให้ไปก่อน
      photoPath: 'assets/images/default.jpg',
      // กำหนดให้เป็น 0 (ยังไม่ Sync) เพื่อให้ Lab 8 Auto-Sync ทำงานต่อทีหลัง
      isSynced: 0, 
      updatedAt: DateTime.now().millisecondsSinceEpoch,
    );
  }
}

