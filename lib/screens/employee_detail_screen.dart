import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../data/models/employee.dart';
import '../providers/employee_provider.dart';
import '../providers/review_provider.dart';
import 'add_review_screen.dart';
import 'review_detail_screen.dart';

class EmployeeDetailScreen extends StatelessWidget {
  final Employee employee;

  const EmployeeDetailScreen({super.key, required this.employee});

  @override
  Widget build(BuildContext context) {
    final reviewProvider = Provider.of<ReviewProvider>(context);
    final reviews = reviewProvider.getReviewsForEmployee(employee.id!);
    final avgRating = reviewProvider.getAverageRatingForEmployee(employee.id!);

    return Scaffold(
      appBar: AppBar(title: Text(employee.name)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: CircleAvatar(
                radius: 50,
                backgroundColor: Colors.blue.shade100,
                child: Text(employee.name[0], style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold)),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    _infoRow('Position', employee.position),
                    _infoRow('Department', employee.department),
                    _infoRow('Email', employee.email),
                    _infoRow('Average Rating', avgRating > 0 ? avgRating.toStringAsFixed(1) : 'No reviews yet'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => AddReviewScreen(employeeId: employee.id!)),
                    ),
                    icon: const Icon(Icons.rate_review),
                    label: const Text('New Review'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () async {
                      final confirm = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('Delete Employee'),
                          content: const Text('All reviews for this employee will also be deleted. Continue?'),
                          actions: [
                            TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
                            TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Delete')),
                          ],
                        ),
                      );
                      if (confirm == true) {
                        // Delete reviews first (optional: you can cascade delete)
                        for (var review in reviews) {
                          await Provider.of<ReviewProvider>(context, listen: false)
                              .deleteReview(review.id!);
                        }
                        await Provider.of<EmployeeProvider>(context, listen: false)
                            .deleteEmployee(employee.id!);
                        if (context.mounted) Navigator.pop(context);
                      }
                    },
                    icon: const Icon(Icons.delete),
                    label: const Text('Delete'),
                    style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Performance History', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            if (reviews.isEmpty)
              const Center(child: Text('No reviews yet. Tap "New Review" to add.'))
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: reviews.length,
                itemBuilder: (context, index) {
                  final rev = reviews[index];
                  return Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: _getRatingColor(rev.rating),
                        child: Text(rev.rating.toString()),
                      ),
                      title: Text('Reviewed on ${rev.reviewDate.toLocal().toString().split(' ')[0]}'),
                      subtitle: Text('Rating: ${rev.rating}/5 • Reviewer: ${rev.reviewer}'),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ReviewDetailScreen(review: rev)),
                      ),
                    ),
                  );
                },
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
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(fontWeight: FontWeight.bold))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Color _getRatingColor(int rating) {
    if (rating >= 4) return Colors.green;
    if (rating >= 3) return Colors.orange;
    return Colors.red;
  }
}