import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/account_item.dart';

class AccountStorage {
  static const String key = "account_items";

  // 저장
  static Future<void> saveItems(List<AccountItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    String jsonString = jsonEncode(items.map((e) => e.toJson()).toList());
    await prefs.setString(key, jsonString);
  }

  // 불러오기
  static Future<List<AccountItem>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonString = prefs.getString(key);

    if (jsonString == null) return [];

    List<dynamic> decoded = jsonDecode(jsonString);
    return decoded.map((e) => AccountItem.fromJson(e)).toList();
  }
}
