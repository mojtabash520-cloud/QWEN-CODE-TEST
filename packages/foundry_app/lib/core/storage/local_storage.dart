import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

/// Local storage service using SharedPreferences
class LocalStorage {
  LocalStorage._();
  
  static final LocalStorage _instance = LocalStorage._();
  static LocalStorage get instance => _instance;
  
  SharedPreferences? _prefs;
  
  Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }
  
  // Generic methods
  Future<bool> saveString(String key, String value) async {
    return await _prefs?.setString(key, value) ?? false;
  }
  
  String? getString(String key) {
    return _prefs?.getString(key);
  }
  
  Future<bool> saveInt(String key, int value) async {
    return await _prefs?.setInt(key, value) ?? false;
  }
  
  int? getInt(String key) {
    return _prefs?.getInt(key);
  }
  
  Future<bool> saveBool(String key, bool value) async {
    return await _prefs?.setBool(key, value) ?? false;
  }
  
  bool? getBool(String key) {
    return _prefs?.getBool(key);
  }
  
  Future<bool> saveJson(String key, Map<String, dynamic> value) async {
    return await saveString(key, jsonEncode(value));
  }
  
  Map<String, dynamic>? getJson(String key) {
    final data = getString(key);
    if (data == null) return null;
    return jsonDecode(data) as Map<String, dynamic>;
  }
  
  Future<bool> remove(String key) async {
    return await _prefs?.remove(key) ?? false;
  }
  
  Future<bool> clear() async {
    return await _prefs?.clear() ?? false;
  }
  
  // Player data
  Future<bool> savePlayerData(Map<String, dynamic> data) async {
    return await saveJson(AppConstants.playerDataKey, data);
  }
  
  Map<String, dynamic>? getPlayerData() {
    return getJson(AppConstants.playerDataKey);
  }
  
  // Factory blueprint
  Future<bool> saveFactoryBlueprint(String blueprint) async {
    return await saveString(AppConstants.factoryBlueprintKey, blueprint);
  }
  
  String? getFactoryBlueprint() {
    return getString(AppConstants.factoryBlueprintKey);
  }
  
  // Settings
  Future<bool> saveSettings(Map<String, dynamic> settings) async {
    return await saveJson(AppConstants.settingsKey, settings);
  }
  
  Map<String, dynamic>? getSettings() {
    return getJson(AppConstants.settingsKey);
  }
  
  // Last session time
  Future<bool> saveLastSessionTime(DateTime time) async {
    return await saveInt(AppConstants.lastSessionTimeKey, time.millisecondsSinceEpoch);
  }
  
  DateTime? getLastSessionTime() {
    final ms = getInt(AppConstants.lastSessionTimeKey);
    if (ms == null) return null;
    return DateTime.fromMillisecondsSinceEpoch(ms);
  }
}
