import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Local storage service for persistent data
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;

  /// Initialize storage service
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  /// Ensure preferences are initialized
  Future<SharedPreferences> get prefs async {
    if (_prefs == null) {
      await init();
    }
    return _prefs!;
  }

  /// Save string value
  Future<bool> setString(String key, String value) async {
    final p = await prefs;
    return p.setString(key, value);
  }

  /// Get string value
  Future<String?> getString(String key) async {
    final p = await prefs;
    return p.getString(key);
  }

  /// Save integer value
  Future<bool> setInt(String key, int value) async {
    final p = await prefs;
    return p.setInt(key, value);
  }

  /// Get integer value
  Future<int?> getInt(String key) async {
    final p = await prefs;
    return p.getInt(key);
  }

  /// Save boolean value
  Future<bool> setBool(String key, bool value) async {
    final p = await prefs;
    return p.setBool(key, value);
  }

  /// Get boolean value
  Future<bool?> getBool(String key) async {
    final p = await prefs;
    return p.getBool(key);
  }

  /// Save double value
  Future<bool> setDouble(String key, double value) async {
    final p = await prefs;
    return p.setDouble(key, value);
  }

  /// Get double value
  Future<double?> getDouble(String key) async {
    final p = await prefs;
    return p.getDouble(key);
  }

  /// Save object as JSON
  Future<bool> setObject(String key, Map<String, dynamic> value) async {
    final jsonString = json.encode(value);
    return setString(key, jsonString);
  }

  /// Get object from JSON
  Future<Map<String, dynamic>?> getObject(String key) async {
    final jsonString = await getString(key);
    if (jsonString == null) return null;
    try {
      return json.decode(jsonString) as Map<String, dynamic>;
    } catch (e) {
      return null;
    }
  }

  /// Save list of strings
  Future<bool> setStringList(String key, List<String> value) async {
    final p = await prefs;
    return p.setStringList(key, value);
  }

  /// Get list of strings
  Future<List<String>?> getStringList(String key) async {
    final p = await prefs;
    return p.getStringList(key);
  }

  /// Remove value by key
  Future<bool> remove(String key) async {
    final p = await prefs;
    return p.remove(key);
  }

  /// Clear all stored data
  Future<bool> clear() async {
    final p = await prefs;
    return p.clear();
  }

  /// Check if key exists
  Future<bool> containsKey(String key) async {
    final p = await prefs;
    return p.containsKey(key);
  }

  /// Get all keys
  Future<Set<String>> getKeys() async {
    final p = await prefs;
    return p.getKeys();
  }
}

