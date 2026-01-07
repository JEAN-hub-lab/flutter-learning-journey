import 'package:internet_connection_checker/internet_connection_checker.dart';
import '../services/firebase_service.dart';

class SyncHelper {
  static final SyncHelper _instance = SyncHelper._internal();
  factory SyncHelper() => _instance;
  SyncHelper._internal();

  Future<void> syncData() async {
    bool hasInternet = await InternetConnectionChecker().hasConnection;
    if (hasInternet) {
      print("🟢 Online: Syncing...");
      await FirebaseService().fullSync();
    } else {
      print("🔴 Offline: Sync skipped");
    }
  }
}