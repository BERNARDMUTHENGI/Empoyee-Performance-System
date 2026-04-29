import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
import '../providers/employee_provider.dart';
import '../providers/review_provider.dart';
import '../core/constants/app_colors.dart';
import 'employee_list_screen.dart';
import 'add_review_screen.dart';
import 'review_list_screen.dart';
import 'add_employee_screen.dart'; // add this

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;

  final List<Widget> _screens = [
    const DashboardContent(),
    const EmployeeListScreen(),
    const ReviewListScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (index) => setState(() => _selectedIndex = index),
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primary,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.dashboard), label: 'Dashboard'),
          BottomNavigationBarItem(icon: Icon(Icons.people), label: 'Employees'),
          BottomNavigationBarItem(icon: Icon(Icons.reviews), label: 'Reviews'),
        ],
      ),
      floatingActionButton: _selectedIndex == 1
          ? FloatingActionButton(
              child: const Icon(Icons.add),
              onPressed: () => _navigateToAddEmployee(context),
            )
          : _selectedIndex == 2
              ? FloatingActionButton(
                  child: const Icon(Icons.add),
                  onPressed: () => _navigateToAddReview(context),
                )
              : null,
    );
  }

 void _navigateToAddEmployee(BuildContext context) {
  Navigator.push(context, MaterialPageRoute(builder: (_) => const AddEmployeeScreen()));
}

  void _navigateToAddReview(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AddReviewScreen()),
    );
  }
}

class DashboardContent extends StatelessWidget {
  const DashboardContent({super.key});

  @override
  Widget build(BuildContext context) {
    final empProvider = Provider.of<EmployeeProvider>(context);
    final reviewProvider = Provider.of<ReviewProvider>(context);
    final employees = empProvider.employees;
    final reviews = reviewProvider.reviews;

    // Calculate average rating per employee for chart
    final List<ChartData> chartData = [];
    for (var emp in employees) {
      final empReviews = reviews.where((r) => r.employeeId == emp.id).toList();
      if (empReviews.isNotEmpty) {
        final avg = empReviews.map((r) => r.rating).reduce((a, b) => a + b) / empReviews.length;
        chartData.add(ChartData(emp.name, avg));
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Performance Dashboard')),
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
                    const Text('Total Employees', style: TextStyle(fontSize: 16, color: Colors.grey)),
                    const SizedBox(height: 8),
                    Text('${employees.length}', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Average Rating by Employee', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            if (chartData.isEmpty)
              const Center(child: Text('No review data yet. Add reviews to see charts.'))
            else
              SizedBox(
                height: 300,
                child: SfCartesianChart(
                  primaryXAxis: CategoryAxis(),
                  title: ChartTitle(text: 'Performance Ratings'),
                  legend: Legend(isVisible: true),
                  series: <CartesianSeries<ChartData, String>>[
                    ColumnSeries<ChartData, String>(
                      dataSource: chartData,
                      xValueMapper: (ChartData data, _) => data.name,
                      yValueMapper: (ChartData data, _) => data.rating,
                      name: 'Avg Rating (1-5)',
                      color: AppColors.primary,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class ChartData {
  final String name;
  final double rating;
  ChartData(this.name, this.rating);
}