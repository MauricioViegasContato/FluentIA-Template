import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class GamificationService extends ChangeNotifier {
  // Stats
  int _xp = 0;
  int _level = 1;
  int _streak = 0;
  int _coins = 0; 
  String _lastLoginDate = "";
  
  // Persistence Lists
  List<String> _unlockedScenarios = ["free_talk", "cafe"]; 
  List<String> _inventory = [];

  // Getters
  int get xp => _xp;
  int get level => _level;
  int get streak => _streak;
  int get coins => _coins;
  List<String> get unlockedScenarios => _unlockedScenarios;
  List<String> get inventory => _inventory;

  // Constants
  static const int XP_PER_MESSAGE = 15;
  static const int XP_PER_LEVEL = 500;
  static const int COINS_PER_SESSION = 50;
  static const int BONUS_COINS_LEVELUP = 50;

  GamificationService() {
    _loadStats();
  }

  Future<void> _loadStats() async {
    final prefs = await SharedPreferences.getInstance();
    _xp = prefs.getInt('xp') ?? 0;
    _level = prefs.getInt('level') ?? 1;
    _streak = prefs.getInt('streak') ?? 0;
    _coins = prefs.getInt('coins') ?? 100; // New users start with 100
    _lastLoginDate = prefs.getString('lastLogin') ?? "";
    _unlockedScenarios = prefs.getStringList('unlockedScenarios') ?? ["free_talk", "cafe"];
    _inventory = prefs.getStringList('inventory') ?? [];
    
    _checkStreak();
    notifyListeners();
  }

  Future<void> _checkStreak() async {
    final now = DateTime.now();
    final today = "${now.year}-${now.month}-${now.day}";

    if (_lastLoginDate != today) {
        if (_lastLoginDate.isNotEmpty) {
           final last = DateTime.parse(_lastLoginDate);
           final difference = now.difference(last).inDays;
           
           if (difference == 1) {
             _streak++;
           } else if (difference > 1) {
             _streak = 1;
           }
        } else {
          _streak = 1;
        }
        
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('lastLogin', today);
        await prefs.setInt('streak', _streak);
        _lastLoginDate = today;
        notifyListeners();
    }
  }

  Future<void> addXp(int amount) async {
    _xp += amount;
    
    // Level Up Logic
    if (_xp >= _level * XP_PER_LEVEL) {
      _level++;
      _xp = 0; 
      _coins += BONUS_COINS_LEVELUP;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('xp', _xp);
    await prefs.setInt('level', _level);
    await prefs.setInt('coins', _coins);
    notifyListeners();
  }

  Future<void> completeSession() async {
    _coins += COINS_PER_SESSION;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('coins', _coins);
    notifyListeners();
  }

  Future<bool> unlockScenario(String scenarioId, int cost) async {
    if (_coins >= cost) {
      _coins -= cost;
      _unlockedScenarios.add(scenarioId);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('coins', _coins);
      await prefs.setStringList('unlockedScenarios', _unlockedScenarios);
      notifyListeners();
      return true;
    }
    return false;
  }
  
  Future<bool> buyItem(String itemId, int cost) async {
    if (_coins >= cost && !_inventory.contains(itemId)) {
      _coins -= cost;
      _inventory.add(itemId);
      
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('coins', _coins);
      await prefs.setStringList('inventory', _inventory);
      notifyListeners();
      return true;
    }
    return false;
  }
  
  bool isUnlocked(String scenarioId) {
    return _unlockedScenarios.contains(scenarioId);
  }
}
