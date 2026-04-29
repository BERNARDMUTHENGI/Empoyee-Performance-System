import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/employee.dart';
import '../models/performance_review.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  DatabaseHelper._init();

  static const String _employeesKey = 'employees';
  static const String _reviewsKey = 'reviews';

  Future<SharedPreferences> get _prefs async => await SharedPreferences.getInstance();

  // -------------------- Employees --------------------
  Future<List<Employee>> getEmployees() async {
    final prefs = await _prefs;
    final String? jsonStr = prefs.getString(_employeesKey);
    if (jsonStr == null) return [];
    final List<dynamic> list = json.decode(jsonStr);
    return list.map((e) => Employee.fromMap(e as Map<String, dynamic>)).toList();
  }

  Future<void> _saveEmployees(List<Employee> employees) async {
    final prefs = await _prefs;
    final List<Map<String, dynamic>> maps = employees.map((e) => e.toMap()).toList();
    await prefs.setString(_employeesKey, json.encode(maps));
  }

  Future<int> insertEmployee(Employee employee) async {
    final employees = await getEmployees();
    final newId = employees.isEmpty ? 1 : (employees.map((e) => e.id ?? 0).reduce((a, b) => a > b ? a : b) + 1);
    final newEmp = Employee(
      id: newId,
      name: employee.name,
      position: employee.position,
      department: employee.department,
      email: employee.email,
      photoUrl: employee.photoUrl,
    );
    employees.add(newEmp);
    await _saveEmployees(employees);
    return newId;
  }

  Future<void> updateEmployee(Employee employee) async {
    final employees = await getEmployees();
    final index = employees.indexWhere((e) => e.id == employee.id);
    if (index != -1) employees[index] = employee;
    await _saveEmployees(employees);
  }

  Future<void> deleteEmployee(int id) async {
    final employees = await getEmployees();
    employees.removeWhere((e) => e.id == id);
    await _saveEmployees(employees);
  }

  // -------------------- Reviews --------------------
  Future<List<PerformanceReview>> getReviews() async {
    final prefs = await _prefs;
    final String? jsonStr = prefs.getString(_reviewsKey);
    if (jsonStr == null) return [];
    final List<dynamic> list = json.decode(jsonStr);
    return list.map((r) => PerformanceReview.fromMap(r as Map<String, dynamic>)).toList();
  }

  Future<void> _saveReviews(List<PerformanceReview> reviews) async {
    final prefs = await _prefs;
    final List<Map<String, dynamic>> maps = reviews.map((r) => r.toMap()).toList();
    await prefs.setString(_reviewsKey, json.encode(maps));
  }

  Future<int> insertReview(PerformanceReview review) async {
    final reviews = await getReviews();
    final newId = reviews.isEmpty ? 1 : (reviews.map((r) => r.id ?? 0).reduce((a, b) => a > b ? a : b) + 1);
    final newReview = PerformanceReview(
      id: newId,
      employeeId: review.employeeId,
      reviewDate: review.reviewDate,
      rating: review.rating,
      comments: review.comments,
      goals: review.goals,
      reviewer: review.reviewer,
    );
    reviews.add(newReview);
    await _saveReviews(reviews);
    return newId;
  }

  Future<void> updateReview(PerformanceReview review) async {
    final reviews = await getReviews();
    final index = reviews.indexWhere((r) => r.id == review.id);
    if (index != -1) reviews[index] = review;
    await _saveReviews(reviews);
  }

  Future<void> deleteReview(int id) async {
    final reviews = await getReviews();
    reviews.removeWhere((r) => r.id == id);
    await _saveReviews(reviews);
  }

  Future<List<PerformanceReview>> getReviewsByEmployee(int employeeId) async {
    final all = await getReviews();
    return all.where((r) => r.employeeId == employeeId).toList();
  }
}