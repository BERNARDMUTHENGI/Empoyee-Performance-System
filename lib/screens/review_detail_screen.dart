import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models/performance_review.dart';
import '../providers/review_provider.dart';
import '../providers/employee_provider.dart';
import '../data/models/employee.dart';

class ReviewDetailScreen extends StatelessWidget {
  final PerformanceReview review;

  const ReviewDetailScreen({super.key, required this.review});

  @override
  Widget build(BuildContext context) {
    final empProvider = Provider.of<EmployeeProvider>(context);
    final employee = empProvider.employees.firstWhere(
      (e) => e.id == review.employeeId,
      orElse: () => Employee(
  id: null,
  name: 'Unknown',
  position: '',
  department: '',
  email: '',
  photoUrl: null,
),
    );

    return Scaffold(
      appBar: AppBar(title: const Text('Review Details')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _infoRow('Employee', employee.name),
                    _infoRow('Review Date', review.reviewDate.toLocal().toString().split(' ')[0]),
                    _infoRow('Rating', '${review.rating}/5'),
                    _infoRow('Reviewer', review.reviewer),
                    const Divider(),
                    _infoRow('Comments', review.comments),
                    if (review.goals != null) ...[
                      const Divider(),
                      const Text('Goals for next period', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 4),
                      Text(review.goals!),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _deleteReview(context),
                    icon: const Icon(Icons.delete),
                    label: const Text('Delete Review'),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _deleteReview(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Review'),
        content: const Text('This action cannot be undone.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
        ],
      ),
    );
    if (confirm == true) {
      await Provider.of<ReviewProvider>(context, listen: false).deleteReview(review.id!);
      if (context.mounted) Navigator.pop(context);
    }
  }
}