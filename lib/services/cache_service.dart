import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class CacheService {
  static Future<void> saveData({
    required String key,
    required dynamic data,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      key,
      jsonEncode(data),
    );
  }

  static Future<dynamic> getData(String key) async {
    final prefs = await SharedPreferences.getInstance();

    final response = prefs.getString(key);

    if (response == null) {
      return null;
    }

    return jsonDecode(response);
  }

  static Future<void> removeData(String key) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(key);
  }

  static Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.clear();
  }
}