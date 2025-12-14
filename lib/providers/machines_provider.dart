import 'package:flutter/material.dart';
import '../database/database_helper.dart';
import '../models/machine.dart';

class MachinesProvider with ChangeNotifier {
  List<Machine> _machines = [];
  bool _isLoading = false;
  String _searchQuery = '';

  List<Machine> get machines => _machines;
  bool get isLoading => _isLoading;

  Future<void> loadMachines() async {
    _isLoading = true;
    notifyListeners();

    try {
      _machines = await DatabaseHelper.instance.getMachines(
        searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
      );
    } catch (e) {
      print('Error loading machines: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    loadMachines();
  }

  Future<void> addMachine(Machine machine) async {
    await DatabaseHelper.instance.insertMachine(machine);
    await loadMachines();
  }

  Future<void> updateMachine(Machine machine) async {
    await DatabaseHelper.instance.updateMachine(machine);
    await loadMachines();
  }

  Future<void> deleteMachine(int id) async {
    await DatabaseHelper.instance.deleteMachine(id);
    await loadMachines();
  }

  Future<Machine?> getMachine(int id) async {
    return await DatabaseHelper.instance.getMachine(id);
  }
}
