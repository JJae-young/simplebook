import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/account_item.dart';

class AccountStorage {
  static const String key = "account_items";

  static Future<List<AccountItem>> loadItems() async {
    final prefs = await SharedPreferences.getInstance();
    String? jsonString = prefs.getString(key);

    if (jsonString == null) return [];

    List list = jsonDecode(jsonString);
    return list.map((e) => AccountItem.fromJson(e)).toList();
  }

  static Future<void> saveItems(List<AccountItem> items) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = jsonEncode(items.map((e) => e.toJson()).toList());
    prefs.setString(key, jsonString);
  }
}
