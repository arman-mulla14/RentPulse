import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/hosteller.dart';
import '../models/rent_record.dart';
import '../utils/app_colors.dart';

class RentProvider with ChangeNotifier {
  List<Hosteller> _hostellers = [];
  List<RentRecord> _records = [];
  bool _isDarkMode = true;

  RentProvider() {
    loadData();
  }

  bool get isDarkMode => _isDarkMode;

  void toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    AppColors.isDarkMode = _isDarkMode;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', _isDarkMode);
    
    notifyListeners();
  }

  Future<void> loadData() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Load theme preference
    _isDarkMode = prefs.getBool('isDarkMode') ?? true;
    AppColors.isDarkMode = _isDarkMode;
    
    final hostellersJson = prefs.getStringList('hostellers');
    if (hostellersJson != null) {
      _hostellers = hostellersJson.map((e) => Hosteller.fromJson(jsonDecode(e))).toList();
    }
    
    final recordsJson = prefs.getStringList('records');
    if (recordsJson != null) {
      _records = recordsJson.map((e) => RentRecord.fromJson(jsonDecode(e))).toList();
    }
    
    notifyListeners();
  }

  Future<void> saveData() async {
    final prefs = await SharedPreferences.getInstance();
    
    final hostellersJson = _hostellers.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList('hostellers', hostellersJson);
    
    final recordsJson = _records.map((e) => jsonEncode(e.toJson())).toList();
    await prefs.setStringList('records', recordsJson);
  }

  List<Hosteller> get hostellers => _hostellers;
  List<RentRecord> get records => _records;

  int get totalPeople => _hostellers.length;
  int get totalPaidPeople => _hostellers.where((h) => h.status == PaymentStatus.paid).length;
  int get totalDuePeople => _hostellers.where((h) => h.status == PaymentStatus.due).length;

  double get totalExpectedRent => _hostellers.fold(0, (sum, item) => sum + item.monthlyRent);
  
  double get collectedRent => _hostellers
      .where((h) => h.status == PaymentStatus.paid)
      .fold(0, (sum, item) => sum + item.monthlyRent);

  double get dueRent => _hostellers
      .where((h) => h.status == PaymentStatus.due)
      .fold(0, (sum, item) => sum + item.monthlyRent);

  void addHosteller(Hosteller hosteller) {
    _hostellers.add(hosteller);
    saveData();
    notifyListeners();
  }

  void updateHostellerStatus(String id, PaymentStatus newStatus) {
    final index = _hostellers.indexWhere((h) => h.id == id);
    if (index != -1) {
      _hostellers[index] = _hostellers[index].copyWith(status: newStatus);
      saveData();
      notifyListeners();
    }
  }

  void updateHosteller(Hosteller updatedHosteller) {
    final index = _hostellers.indexWhere((h) => h.id == updatedHosteller.id);
    if (index != -1) {
      _hostellers[index] = updatedHosteller;
      saveData();
      notifyListeners();
    }
  }

  void removeHosteller(String id) {
    _hostellers.removeWhere((h) => h.id == id);
    saveData();
    notifyListeners();
  }

  void removeRecord(String id) {
    _records.removeWhere((r) => r.id == id);
    saveData();
    notifyListeners();
  }

  void generateNewMonth() {
    final now = DateTime.now();
    final currentMonthYear = DateFormat('MMMM yyyy').format(now);

    for (int i = 0; i < _hostellers.length; i++) {
      final h = _hostellers[i];
      
      // 1. Create a historical record for the current state
      _records.add(RentRecord(
        id: DateTime.now().millisecondsSinceEpoch.toString() + i.toString(),
        hostellerId: h.id,
        hostellerName: h.name,
        roomNumber: h.roomNumber,
        monthYear: currentMonthYear,
        amount: h.monthlyRent,
        status: h.status,
        recordDate: now,
      ));

      // 2. Reset hosteller for the new month:
      // Status becomes pending or due (let's say due, since it's the 30th and they need to pay)
      // Next due date becomes the 30th of the next month
      DateTime nextMonth = DateTime(now.year, now.month + 1, 30);
      
      _hostellers[i] = h.copyWith(
        status: PaymentStatus.due,
        nextDueDate: nextMonth,
      );
    }

    // Sort records descending by date
    _records.sort((a, b) => b.recordDate.compareTo(a.recordDate));
    
    saveData();
    notifyListeners();
  }

  Map<String, dynamic> getMonthStats(String monthYear) {
    final monthRecords = _records.where((r) => r.monthYear == monthYear).toList();
    
    double totalExpected = 0;
    double collected = 0;
    double due = 0;
    int totalCount = monthRecords.length;
    int paidCount = 0;
    int dueCount = 0;

    for (var r in monthRecords) {
      totalExpected += r.amount;
      if (r.status == PaymentStatus.paid) {
        collected += r.amount;
        paidCount++;
      } else {
        due += r.amount;
        dueCount++;
      }
    }

    return {
      'totalExpected': totalExpected,
      'collected': collected,
      'due': due,
      'totalCount': totalCount,
      'paidCount': paidCount,
      'dueCount': dueCount,
    };
  }
  
  List<String> get availableMonths {
    final months = _records.map((r) => r.monthYear).toSet().toList();
    return months;
  }
}
