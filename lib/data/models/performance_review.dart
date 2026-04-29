class PerformanceReview {
  final int? id;
  final int employeeId;
  final DateTime reviewDate;
  final int rating;      // 1-5
  final String comments;
  final String? goals;
  final String reviewer;

  PerformanceReview({
    this.id,
    required this.employeeId,
    required this.reviewDate,
    required this.rating,
    required this.comments,
    this.goals,
    required this.reviewer,
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'employee_id': employeeId,
    'review_date': reviewDate.toIso8601String(),
    'rating': rating,
    'comments': comments,
    'goals': goals,
    'reviewer': reviewer,
  };

  factory PerformanceReview.fromMap(Map<String, dynamic> map) => PerformanceReview(
    id: map['id'],
    employeeId: map['employee_id'],
    reviewDate: DateTime.parse(map['review_date']),
    rating: map['rating'],
    comments: map['comments'],
    goals: map['goals'],
    reviewer: map['reviewer'],
  );
}