import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';

class AIAnalysisScreen extends StatefulWidget {
  const AIAnalysisScreen({super.key});

  @override
  State<AIAnalysisScreen> createState() => _AIAnalysisScreenState();
}

class _AIAnalysisScreenState extends State<AIAnalysisScreen> {
  final TextEditingController _budgetController = TextEditingController();

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Map<String, double> _categoryTotals(List expenses) {
    final map = <String, double>{};

    for (var e in expenses) {
      map[e.category] = (map[e.category] ?? 0) + e.amount;
    }

    return map;
  }

  String _topCategory(Map<String, double> data) {
    if (data.isEmpty) return "Yo‘q";

    String top = '';
    double max = 0;

    data.forEach((key, value) {
      if (value > max) {
        max = value;
        top = key;
      }
    });

    return top;
  }

  double _last7Days(List expenses) {
    final now = DateTime.now();
    double sum = 0;

    for (var e in expenses) {
      final diff = now.difference(e.date).inDays;
      if (diff >= 0 && diff < 7) {
        sum += e.amount;
      }
    }

    return sum;
  }

  double _previous7Days(List expenses) {
    final now = DateTime.now();
    double sum = 0;

    for (var e in expenses) {
      final diff = now.difference(e.date).inDays;
      if (diff >= 7 && diff < 14) {
        sum += e.amount;
      }
    }

    return sum;
  }

  double _dailyAverageCurrentMonth(List expenses) {
    final now = DateTime.now();

    final currentMonthExpenses = expenses.where((e) {
      return e.date.month == now.month && e.date.year == now.year;
    }).toList();

    if (currentMonthExpenses.isEmpty) return 0;

    final total =
        currentMonthExpenses.fold<double>(0, (sum, e) => sum + e.amount);

    return total / now.day;
  }

  double _monthlyPrediction(List expenses) {
    final now = DateTime.now();

    final currentMonthExpenses = expenses.where((e) {
      return e.date.month == now.month && e.date.year == now.year;
    }).toList();

    if (currentMonthExpenses.isEmpty) return 0;

    final daysPassed = now.day;
    final total =
        currentMonthExpenses.fold<double>(0, (sum, e) => sum + e.amount);
    final avgPerDay = total / daysPassed;
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;

    final last7 = _last7Days(currentMonthExpenses);
    final prev7 = _previous7Days(currentMonthExpenses);

    double trendFactor = 1.0;

    if (prev7 > 0) {
      trendFactor = last7 / prev7;
    }

    if (trendFactor > 1.5) trendFactor = 1.5;
    if (trendFactor < 0.7) trendFactor = 0.7;

    return avgPerDay * daysInMonth * trendFactor;
  }

  double _percentageChange(double last7, double prev7) {
    if (prev7 == 0) return 0;
    return ((last7 - prev7) / prev7) * 100;
  }

  Color _statusColor(double change) {
    if (change > 20) return Colors.red;
    if (change > 0) return Colors.orange;
    if (change < -20) return Colors.green;
    if (change < 0) return Colors.teal;
    return Colors.blue;
  }

  String _statusText(double change) {
    if (change > 20) return "Keskin oshdi";
    if (change > 0) return "Oshgan";
    if (change < -20) return "Yaxshi kamaygan";
    if (change < 0) return "Kamaygan";
    return "Barqaror";
  }

  List<String> _generateAdvice(List expenses) {
    final List<String> advice = [];

    if (expenses.isEmpty) {
      return ["Ma'lumot yetarli emas"];
    }

    final categoryData = _categoryTotals(expenses);
    final top = _topCategory(categoryData);
    final last7 = _last7Days(expenses);
    final prev7 = _previous7Days(expenses);
    final prediction = _monthlyPrediction(expenses);

    advice.add('Siz eng ko‘p "$top" kategoriyasiga pul sarflayapsiz.');

    if (prev7 == 0 && last7 > 0) {
      advice.add("Oxirgi 7 kun bo‘yicha yangi xarajat faolligi kuzatildi.");
    } else if (last7 > prev7) {
      advice.add("Oxirgi 7 kunda xarajatlaringiz oshgan.");
    } else if (last7 < prev7) {
      advice.add("Oxirgi 7 kunda xarajatlaringiz kamaygan.");
    } else {
      advice.add("Oxirgi 7 kun xarajatlari barqaror holatda.");
    }

    advice.add(
      "Oy oxirigacha taxminiy xarajat: ${prediction.toStringAsFixed(0)} so'm",
    );

    if (last7 > prev7 * 1.2 && prev7 > 0) {
      advice.add("Xarajatlar keskin oshmoqda! Nazorat qilish tavsiya etiladi.");
    }

    if (last7 < prev7 * 0.8 && prev7 > 0) {
      advice.add("Ajoyib! Siz xarajatlarni kamaytiryapsiz 👏");
    }

    if (prediction > 1500000) {
      advice.add("Oy yakunida katta summa ketishi mumkin, rejalashtirish zarur.");
    }

    if (top == 'Ovqat') {
      advice.add(
        "Ovqat xarajatlari yuqori. Haftalik budjet belgilash foydali bo‘ladi.",
      );
    }

    if (top == 'Transport') {
      advice.add(
        "Transport xarajatlari oshgan. Tejamkor yo‘nalishlarni ko‘rib chiqing.",
      );
    }

    if (top == 'O‘yin-kulgi') {
      advice.add(
        "O‘yin-kulgi xarajatlarini limit bilan boshqarish tavsiya etiladi.",
      );
    }

    return advice;
  }

  Future<void> _showBudgetDialog(BuildContext context, double currentBudget) async {
    _budgetController.text = currentBudget.toStringAsFixed(0);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Oylik budjetni kiriting"),
          content: TextField(
            controller: _budgetController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              hintText: "Masalan: 1500000",
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Bekor qilish"),
            ),
            ElevatedButton(
              onPressed: () {
                final value = double.tryParse(
                  _budgetController.text.trim().replaceAll(',', '.'),
                );

                if (value != null && value > 0) {
                  context.read<ExpenseProvider>().setBudget(value);
                  Navigator.pop(context);
                }
              },
              child: const Text("Saqlash"),
            ),
          ],
        );
      },
    );
  }

  Widget _infoCard(String title, String value, IconData icon) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
      ),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        leading: CircleAvatar(
          radius: 24,
          backgroundColor: Colors.indigo,
          child: Icon(icon, color: Colors.white),
        ),
        title: Text(
          title,
          style: const TextStyle(fontSize: 16),
        ),
        trailing: Text(
          value,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();
    final expenses = provider.expenses;

    final categoryData = _categoryTotals(expenses);
    final top = _topCategory(categoryData);
    final last7 = _last7Days(expenses);
    final prev7 = _previous7Days(expenses);
    final avg = _dailyAverageCurrentMonth(expenses);
    final prediction = _monthlyPrediction(expenses);
    final adviceList = _generateAdvice(expenses);

    final change = _percentageChange(last7, prev7);
    final color = _statusColor(change);
    final status = _statusText(change);

    final budget = provider.monthlyBudget;
    final percentUsed = budget > 0 ? prediction / budget : 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text("AI Tahlil"),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () => _showBudgetDialog(context, budget),
            icon: const Icon(Icons.edit_note),
            tooltip: "Budjetni o‘zgartirish",
          ),
        ],
      ),
      body: expenses.isEmpty
          ? const Center(
              child: Text(
                "AI uchun ma'lumot yo‘q",
                style: TextStyle(fontSize: 16),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Card(
                    color: color.withOpacity(0.12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: ListTile(
                      leading: Icon(Icons.warning_amber_rounded, color: color),
                      title: Text(
                        status,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: color,
                        ),
                      ),
                      subtitle: Text(
                        "${change.toStringAsFixed(1)} % o‘zgarish",
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  _infoCard(
                    "Top kategoriya",
                    top,
                    Icons.star,
                  ),
                  _infoCard(
                    "Oxirgi 7 kun",
                    "${last7.toStringAsFixed(0)} so'm",
                    Icons.timeline,
                  ),
                  _infoCard(
                    "Oldingi 7 kun",
                    "${prev7.toStringAsFixed(0)} so'm",
                    Icons.history,
                  ),
                  _infoCard(
                    "Kunlik o‘rtacha",
                    "${avg.toStringAsFixed(0)} so'm",
                    Icons.analytics,
                  ),
                  _infoCard(
                    "Oy prognozi",
                    "${prediction.toStringAsFixed(0)} so'm",
                    Icons.auto_graph,
                  ),
                  const SizedBox(height: 12),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(Icons.account_balance_wallet_outlined),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  "Budjet holati",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: () => _showBudgetDialog(context, budget),
                                child: const Text("O‘zgartirish"),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                          value: percentUsed.clamp(0, 1).toDouble(),
                            minHeight: 10,
                            backgroundColor: Colors.grey.shade300,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              percentUsed > 1 ? Colors.red : Colors.indigo,
                            ),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "${prediction.toStringAsFixed(0)} / ${budget.toStringAsFixed(0)} so'm",
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Foydalanilgan budjet: ${(percentUsed * 100).toStringAsFixed(1)} %",
                          ),
                          if (percentUsed > 1) ...[
                            const SizedBox(height: 8),
                            const Text(
                              "⚠️ Budjetdan oshib ketding!",
                              style: TextStyle(
                                color: Colors.red,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "AI Tavsiyalar",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ...adviceList.map(
                    (text) => Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: ListTile(
                        leading: const Icon(
                          Icons.lightbulb,
                          color: Colors.orange,
                        ),
                        title: Text(
                          text,
                          style: const TextStyle(height: 1.4),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}