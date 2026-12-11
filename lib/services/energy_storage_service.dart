import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/appliance.dart';
import '../models/tariff.dart';
import '../models/energy_history.dart';

class EnergyStorageService {
  static const String _keyAppliances = 'smart_energy_appliances_v2';
  static const String _keyTariff = 'smart_energy_tariff_v2';
  static const String _keyMonthlyBudget = 'smart_energy_budget_v2';
  static const String _keyDarkMode = 'smart_energy_dark_mode_v2';
  static const String _keyHistory = 'smart_energy_history_v2';

  final SharedPreferences _prefs;

  EnergyStorageService(this._prefs);

  static Future<EnergyStorageService> init() async {
    final prefs = await SharedPreferences.getInstance();
    return EnergyStorageService(prefs);
  }

  // --- Appliance Methods (ZERO static data by default) ---
  List<Appliance> loadAppliances() {
    final String? jsonString = _prefs.getString(_keyAppliances);
    if (jsonString == null || jsonString.isEmpty) {
      return []; // Pure clean state for new user!
    }
    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((item) => Appliance.fromMap(item)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> saveAppliances(List<Appliance> appliances) async {
    final List<Map<String, dynamic>> mapList =
        appliances.map((app) => app.toMap()).toList();
    final String jsonString = json.encode(mapList);
    return await _prefs.setString(_keyAppliances, jsonString);
  }

  // --- Tariff Methods ---
  Tariff loadTariff() {
    final String? jsonString = _prefs.getString(_keyTariff);
    if (jsonString == null || jsonString.isEmpty) {
      return Tariff(mode: TariffMode.flat, flatRate: 8.0);
    }
    try {
      return Tariff.fromJson(jsonString);
    } catch (e) {
      return Tariff(mode: TariffMode.flat, flatRate: 8.0);
    }
  }

  Future<bool> saveTariff(Tariff tariff) async {
    return await _prefs.setString(_keyTariff, tariff.toJson());
  }

  // --- Monthly Budget Methods ---
  double loadMonthlyBudget() {
    return _prefs.getDouble(_keyMonthlyBudget) ?? 2500.0;
  }

  Future<bool> saveMonthlyBudget(double budget) async {
    return await _prefs.setDouble(_keyMonthlyBudget, budget);
  }

  // --- Theme Mode Methods ---
  bool loadDarkMode() {
    return _prefs.getBool(_keyDarkMode) ?? false;
  }

  Future<bool> saveDarkMode(bool isDark) async {
    return await _prefs.setBool(_keyDarkMode, isDark);
  }

  // --- History Records ---
  List<DailyHistoryRecord> loadHistory() {
    final String? jsonString = _prefs.getString(_keyHistory);
    if (jsonString == null || jsonString.isEmpty) {
      return [];
    }
    try {
      final List<dynamic> jsonList = json.decode(jsonString);
      return jsonList.map((item) => DailyHistoryRecord.fromMap(item)).toList();
    } catch (e) {
      return [];
    }
  }

  Future<bool> saveHistory(List<DailyHistoryRecord> history) async {
    final List<Map<String, dynamic>> mapList =
        history.map((h) => h.toMap()).toList();
    return await _prefs.setString(_keyHistory, json.encode(mapList));
  }

  // --- Clear All Local Data ---
  Future<bool> clearAllData() async {
    await _prefs.remove(_keyAppliances);
    await _prefs.remove(_keyTariff);
    await _prefs.remove(_keyMonthlyBudget);
    await _prefs.remove(_keyHistory);
    return true;
  }
}
