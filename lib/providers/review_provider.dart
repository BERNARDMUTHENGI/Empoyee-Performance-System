import 'package:flutter/material.dart';
import '../data/local/database_helper.dart';
import '../data/models/performance_review.dart';

class ReviewProvider extends ChangeNotifier {
  final DatabaseHelper _db = DatabaseHelper.instance;
  List<PerformanceReview> _reviews = [];
  bool _isLoading = false;

  List<PerformanceReview> get reviews => _reviews;
  bool get isLoading => _isLoading;

  Future<void> loadReviews() async {
    _isLoading = true;
    notifyListeners();
    _reviews = await _db.getReviews();
    _isLoading = false;
    notifyListeners();
  }

  Future<bool> addReview(PerformanceReview review) async {
    try {
      await _db.insertReview(review);
      await loadReviews();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateReview(PerformanceReview review) async {
    try {
      await _db.updateReview(review);
      await loadReviews();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> deleteReview(int id) async {
    try {
      await _db.deleteReview(id);
      await loadReviews();
      return true;
    } catch (e) {
      return false;
    }
  }

  List<PerformanceReview> getReviewsForEmployee(int employeeId) {
    return _reviews.where((r) => r.employeeId == employeeId).toList();
  }

  double getAverageRatingForEmployee(int employeeId) {
    final employeeReviews = getReviewsForEmployee(employeeId);
    if (employeeReviews.isEmpty) return 0;
    final sum = employeeReviews.fold<int>(0, (total, r) => total + r.rating);
    return sum / employeeReviews.length;
  }
}