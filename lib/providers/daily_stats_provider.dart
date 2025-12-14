import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/daily_stat.dart';

class DailyStatsProvider with ChangeNotifier {
  List<DailyStat> _dailyStats = [];
  bool _isLoading = false;
  String _searchQuery = '';
  int? _filterMachineId;
  DateTime? _filterSpecificDate;
  DateTime? _filterDateFrom;
  DateTime? _filterDateTo;

  List<DailyStat> get dailyStats => _dailyStats;
  bool get isLoading => _isLoading;
  int? get filterMachineId => _filterMachineId;
  DateTime? get filterSpecificDate => _filterSpecificDate;
  DateTime? get filterDateFrom => _filterDateFrom;
  DateTime? get filterDateTo => _filterDateTo;

  Future<void> loadDailyStats() async {
    _isLoading = true;
    notifyListeners();

    try {
      _dailyStats = await DatabaseHelper.instance.getDailyStats(
        searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
        machineId: _filterMachineId,
        specificDate: _filterSpecificDate,
        dateFrom: _filterDateFrom,
        dateTo: _filterDateTo,
      );
    } catch (e) {
      print('Error loading daily stats: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    loadDailyStats();
  }

  void setMachineFilter(int? machineId) {
    _filterMachineId = machineId;
    loadDailyStats();
  }

  void setSpecificDateFilter(DateTime? date) {
    _filterSpecificDate = date;
    _filterDateFrom = null;
    _filterDateTo = null;
    loadDailyStats();
  }

  void setDateRangeFilter(DateTime? from, DateTime? to) {
    _filterDateFrom = from;
    _filterDateTo = to;
    _filterSpecificDate = null;
    loadDailyStats();
  }

  void clearFilters() {
    _filterMachineId = null;
    _filterSpecificDate = null;
    _filterDateFrom = null;
    _filterDateTo = null;
    loadDailyStats();
  }

  Future<void> addDailyStat(DailyStat stat) async {
    await DatabaseHelper.instance.insertDailyStat(stat);
    await loadDailyStats();
  }

  Future<void> updateDailyStat(DailyStat stat) async {
    await DatabaseHelper.instance.updateDailyStat(stat);
    await loadDailyStats();
  }

  Future<void> deleteDailyStat(int id) async {
    await DatabaseHelper.instance.deleteDailyStat(id);
    await loadDailyStats();
  }

  Future<DailyStat?> getDailyStat(int id) async {
    return await DatabaseHelper.instance.getDailyStat(id);
  }
}
