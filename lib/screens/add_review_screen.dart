import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/employee_provider.dart';
import '../providers/review_provider.dart';
import '../data/models/performance_review.dart';
import '../widgets/rating_stars.dart';

class AddReviewScreen extends StatefulWidget {
  final int? employeeId;

  const AddReviewScreen({super.key, this.employeeId});

  @override
  State<AddReviewScreen> createState() => _AddReviewScreenState();
}

class _AddReviewScreenState extends State<AddReviewScreen> {
  final _formKey = GlobalKey<FormState>();
  int _selectedEmployeeId = 0;
  int _rating = 3;
  final _commentsController = TextEditingController();
  final _goalsController = TextEditingController();
  final _reviewerController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final empProvider = Provider.of<EmployeeProvider>(context);
    final employees = empProvider.employees;

    if (employees.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Add Review')),
        body: const Center(child: Text('No employees found. Please add an employee first.')),
      );
    }

    if (widget.employeeId != null) {
      _selectedEmployeeId = widget.employeeId!;
    } else if (_selectedEmployeeId == 0 && employees.isNotEmpty) {
      _selectedEmployeeId = employees.first.id!;
    }

    return Scaffold(
      appBar: AppBar(title: const Text('New Performance Review')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              if (widget.employeeId == null)
                DropdownButtonFormField<int>(
                  initialValue: _selectedEmployeeId,
                  decoration: const InputDecoration(labelText: 'Employee', prefixIcon: Icon(Icons.person)),
                  items: employees.map((e) {
                    return DropdownMenuItem(value: e.id, child: Text(e.name));
                  }).toList(),
                  onChanged: (v) => setState(() => _selectedEmployeeId = v!),
                  validator: (v) => v == null ? 'Select employee' : null,
                ),
              const SizedBox(height: 16),
              const Text('Rating', style: TextStyle(fontWeight: FontWeight.bold)),
              RatingStars(
                rating: _rating,
                onRatingChanged: (r) => setState(() => _rating = r),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _commentsController,
                decoration: const InputDecoration(labelText: 'Comments', prefixIcon: Icon(Icons.comment)),
                maxLines: 3,
                validator: (v) => v!.isEmpty ? 'Please add comments' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _goalsController,
                decoration: const InputDecoration(labelText: 'Goals for next period (optional)', prefixIcon: Icon(Icons.flag)),
                maxLines: 2,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _reviewerController,
                decoration: const InputDecoration(labelText: 'Reviewer Name', prefixIcon: Icon(Icons.badge)),
                validator: (v) => v!.isEmpty ? 'Reviewer name required' : null,
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    final review = PerformanceReview(
                      employeeId: _selectedEmployeeId,
                      reviewDate: DateTime.now(),
                      rating: _rating,
                      comments: _commentsController.text,
                      goals: _goalsController.text.isEmpty ? null : _goalsController.text,
                      reviewer: _reviewerController.text,
                    );
                    final success = await Provider.of<ReviewProvider>(context, listen: false)
                        .addReview(review);
                    if (success && mounted) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Review saved')),
                      );
                    }
                  }
                },
                icon: const Icon(Icons.save),
                label: const Text('Save Review'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}