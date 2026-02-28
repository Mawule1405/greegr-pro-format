import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

class SecurityService {
  static const String _storageKey = "user_private_key_taurus";

  static Future<String> getOrCreateUserKey() async {
    final prefs = await SharedPreferences.getInstance();
    String? key = prefs.getString(_storageKey);
    if (key == null) {
      key = "${const Uuid().v4()}-${DateTime.now().millisecondsSinceEpoch}";
      await prefs.setString(_storageKey, key);
    }
    return key;
  }
}