import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/review_provider.dart';
import '../providers/employee_provider.dart';
import 'review_detail_screen.dart';
import 'add_review_screen.dart';
import '../data/models/employee.dart';

class ReviewListScreen extends StatelessWidget {
  const ReviewListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reviewProvider = Provider.of<ReviewProvider>(context);
    final empProvider = Provider.of<EmployeeProvider>(context);
    final reviews = reviewProvider.reviews;

    return Scaffold(
      appBar: AppBar(title: const Text('All Reviews')),
      body: reviewProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : reviews.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.reviews, size: 80, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text('No reviews yet'),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => _addReview(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add First Review'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: reviews.length,
                  itemBuilder: (context, index) {
                    final rev = reviews[index];
                    final employee = empProvider.employees.firstWhere(
                      (e) => e.id == rev.employeeId,
                     orElse: () => Employee(
  id: null,
  name: 'Unknown',
  position: '',
  department: '',
  email: '',
  photoUrl: null,
),
                    );
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: _getRatingColor(rev.rating),
                          child: Text(rev.rating.toString()),
                        ),
                        title: Text(employee.name),
                        subtitle: Text('Rating: ${rev.rating}/5 • ${rev.reviewDate.toLocal().toString().split(' ')[0]}'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => ReviewDetailScreen(review: rev)),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _addReview(context),
      ),
    );
  }

  void _addReview(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AddReviewScreen()));
  }

  Color _getRatingColor(int rating) {
    if (rating >= 4) return Colors.green;
    if (rating >= 3) return Colors.orange;
    return Colors.red;
  }
}