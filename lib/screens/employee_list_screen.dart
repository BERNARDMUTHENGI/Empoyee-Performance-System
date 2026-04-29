import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/employee_provider.dart';
import '../providers/review_provider.dart';
import 'add_employee_screen.dart';
import 'employee_detail_screen.dart';

class EmployeeListScreen extends StatelessWidget {
  const EmployeeListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final empProvider = Provider.of<EmployeeProvider>(context);
    final reviewProvider = Provider.of<ReviewProvider>(context);
    final employees = empProvider.employees;

    return Scaffold(
      appBar: AppBar(title: const Text('Employees')),
      body: empProvider.isLoading
          ? const Center(child: CircularProgressIndicator())
          : employees.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.people_outline, size: 80, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text('No employees yet'),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: () => _addEmployee(context),
                        icon: const Icon(Icons.add),
                        label: const Text('Add First Employee'),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  itemCount: employees.length,
                  itemBuilder: (context, index) {
                    final emp = employees[index];
                    final avgRating = reviewProvider.getAverageRatingForEmployee(emp.id!);
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Text(emp.name[0], style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        title: Text(emp.name),
                        subtitle: Text('${emp.position} • ${emp.department}'),
                        trailing: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            if (avgRating > 0)
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.star, size: 16, color: Colors.amber),
                                  const SizedBox(width: 4),
                                  Text(avgRating.toStringAsFixed(1)),
                                ],
                              )
                            else
                              const Text('No reviews', style: TextStyle(fontSize: 12, color: Colors.grey)),
                          ],
                        ),
                        onTap: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => EmployeeDetailScreen(employee: emp)),
                        ),
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () => _addEmployee(context),
      ),
    );
  }

  void _addEmployee(BuildContext context) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEmployeeScreen()));
  }
}