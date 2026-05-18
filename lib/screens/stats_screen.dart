import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  Map<String, double> _getCategoryTotals(List expenses) {
    final Map<String, double> data = {};
    for (var expense in expenses) {
      data[expense.category] = (data[expense.category] ?? 0) + expense.amount;
    }
    return data;
  }

  List<double> _getWeeklyExpenses(List expenses) {
    final now = DateTime.now();
    final List<double> weekly = List.filled(7, 0);

    for (var expense in expenses) {
      final difference = now.difference(expense.date).inDays;
      if (difference >= 0 && difference < 7) {
        final index = 6 - difference;
        weekly[index] += expense.amount;
      }
    }

    return weekly;
  }

  String _getTopCategory(Map<String, double> categoryTotals) {
    if (categoryTotals.isEmpty) return "Ma'lumot yo‘q";

    String topCategory = '';
    double maxAmount = 0;

    categoryTotals.forEach((category, amount) {
      if (amount > maxAmount) {
        maxAmount = amount;
        topCategory = category;
      }
    });

    return topCategory;
  }

  double _getAverageDailyExpense(List<double> weeklyData) {
    final total = weeklyData.fold(0.0, (sum, item) => sum + item);
    return total / 7;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final expenses = provider.expenses;
    final categoryTotals = _getCategoryTotals(expenses);
    final weeklyData = _getWeeklyExpenses(expenses);
    final totalExpense = expenses.fold<double>(0, (sum, e) => sum + e.amount);
    final topCategory = _getTopCategory(categoryTotals);
    final avgDaily = _getAverageDailyExpense(weeklyData);

    final categoryEntries = categoryTotals.entries.toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Statistika"),
        centerTitle: true,
      ),
      body: expenses.isEmpty
          ? const Center(
              child: Text(
                "Statistika uchun ma'lumot yo‘q",
                style: TextStyle(fontSize: 16),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _InfoCard(
                          title: "Jami xarajat",
                          value: "${totalExpense.toStringAsFixed(0)} so'm",
                          icon: Icons.account_balance_wallet,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InfoCard(
                          title: "Top kategoriya",
                          value: topCategory,
                          icon: Icons.star,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _InfoCard(
                    title: "Kunlik o‘rtacha",
                    value: "${avgDaily.toStringAsFixed(0)} so'm",
                    icon: Icons.analytics,
                    fullWidth: true,
                  ),
                  const SizedBox(height: 24),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Kategoriya bo‘yicha taqsimot",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    height: 260,
                    child: PieChart(
                      PieChartData(
                        sectionsSpace: 3,
                        centerSpaceRadius: 45,
                        sections: List.generate(categoryEntries.length, (index) {
                          final item = categoryEntries[index];
                          final percent = totalExpense == 0
                              ? 0
                              : (item.value / totalExpense) * 100;

                          return PieChartSectionData(
                            value: item.value,
                            title: "${percent.toStringAsFixed(1)}%",
                            radius: 80,
                            titleStyle: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          );
                        }),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  Column(
                    children: categoryEntries.map((item) {
                      final percent = totalExpense == 0
                          ? 0
                          : (item.value / totalExpense) * 100;

                      return Card(
                        child: ListTile(
                          title: Text(item.key),
                          subtitle: Text("${percent.toStringAsFixed(1)} %"),
                          trailing: Text(
                            "${item.value.toStringAsFixed(0)} so'm",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      );
                    }).toList(),
                  ),

                  const SizedBox(height: 24),

                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "Oxirgi 7 kun xarajatlari",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  SizedBox(
                    height: 260,
                    child: LineChart(
                      LineChartData(
                        gridData: const FlGridData(show: true),
                        borderData: FlBorderData(show: false),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          rightTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: false),
                          ),
                          leftTitles: const AxisTitles(
                            sideTitles: SideTitles(showTitles: true),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              getTitlesWidget: (value, meta) {
                                const days = ['-6', '-5', '-4', '-3', '-2', '-1', 'Bugun'];
                                final index = value.toInt();
                                if (index >= 0 && index < days.length) {
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      days[index],
                                      style: const TextStyle(fontSize: 10),
                                    ),
                                  );
                                }
                                return const SizedBox();
                              },
                            ),
                          ),
                        ),
                        lineBarsData: [
                          LineChartBarData(
                            isCurved: true,
                            spots: List.generate(
                              weeklyData.length,
                              (index) => FlSpot(index.toDouble(), weeklyData[index]),
                            ),
                            barWidth: 4,
                            dotData: const FlDotData(show: true),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final bool fullWidth;

  const _InfoCard({
    required this.title,
    required this.value,
    required this.icon,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: Colors.indigo.shade50,
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Colors.indigo,
            child: Icon(icon, color: Colors.white),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}