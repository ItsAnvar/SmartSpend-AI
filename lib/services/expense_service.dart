import 'package:hive/hive.dart';
import '../models/expense_model.dart';

class ExpenseService {
  static const String boxName = 'expensesBox';

  Future<Box> _openBox() async {
    if (Hive.isBoxOpen(boxName)) {
      return Hive.box(boxName);
    }
    return await Hive.openBox(boxName);
  }

  Future<void> addExpense(ExpenseModel expense) async {
    final box = await _openBox();
    await box.put(expense.id, expense.toMap());
  }

  Future<void> updateExpense(ExpenseModel expense) async {
    final box = await _openBox();
    await box.put(expense.id, expense.toMap());
  }

  Future<List<ExpenseModel>> getExpenses() async {
    final box = await _openBox();

    final items = box.values
        .where((item) => item is Map)
        .map((item) => ExpenseModel.fromMap(Map<dynamic, dynamic>.from(item)))
        .toList();

    items.sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  Future<void> deleteExpense(String id) async {
    final box = await _openBox();
    await box.delete(id);
  }

  Future<void> saveBudget(double value) async {
    final box = await _openBox();
    await box.put('monthly_budget', value);
  }

  Future<double> getBudget() async {
    final box = await _openBox();
    final value = box.get('monthly_budget');

    if (value == null) return 1500000;
    if (value is num) return value.toDouble();
    return 1500000;
  }

  Future<void> saveLastBudgetAlertMonth(String monthKey) async {
    final box = await _openBox();
    await box.put('last_budget_alert_month', monthKey);
  }

  Future<String?> getLastBudgetAlertMonth() async {
    final box = await _openBox();
    final value = box.get('last_budget_alert_month');
    return value?.toString();
  }

  Future<void> clearLastBudgetAlertMonth() async {
    final box = await _openBox();
    await box.delete('last_budget_alert_month');
  }

  Future<void> saveDarkMode(bool value) async {
    final box = await _openBox();
    await box.put('dark_mode', value);
  }

  Future<bool> getDarkMode() async {
    final box = await _openBox();
    final value = box.get('dark_mode');

    if (value is bool) return value;
    return false;
  }

  Future<void> saveDailyReminderEnabled(bool value) async {
    final box = await _openBox();
    await box.put('daily_reminder_enabled', value);
  }

  Future<bool> getDailyReminderEnabled() async {
    final box = await _openBox();
    final value = box.get('daily_reminder_enabled');

    if (value is bool) return value;
    return true;
  }
}