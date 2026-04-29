import 'package:flutter/material.dart';
import '../data/local/database_helper.dart';
import '../data/models/employee.dart';

class EmployeeProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<Employee> _employees = [];
  bool _isLoading = false;

  List<Employee> get employees => _employees;
  bool get isLoading => _isLoading;

  Future<void> loadEmployees() async {
    _isLoading = true;
    notifyListeners();
    _employees = await _db.getEmployees();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addEmployee(Employee employee) async {
    try {
      await _db.insertEmployee(employee);
      await loadEmployees();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateEmployee(Employee employee) async {
    try {
      await _db.updateEmployee(employee);
      await loadEmployees();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteEmployee(int id) async {
    try {
      await _db.deleteEmployee(id);
      await loadEmployees();
      return true;
    } catch (e) {
      return false;
    }
  }
}