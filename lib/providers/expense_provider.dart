import 'package:flutter/material.dart';
import '../models/expense_model.dart';
import '../services/expense_service.dart';
import '../services/notification_service.dart';

class ExpenseProvider extends ChangeNotifier {
  final ExpenseService _expenseService = ExpenseService();

  List<ExpenseModel> _expenses = [];
  List<ExpenseModel> get expenses => _expenses;

  String _searchQuery = '';
  String _selectedCategory = 'Barchasi';

  double _monthlyBudget = 1500000;
  bool _isDarkMode = false;
  bool _dailyReminderEnabled = true;

  String get searchQuery => _searchQuery;
  String get selectedCategory => _selectedCategory;
  double get monthlyBudget => _monthlyBudget;
  bool get isDarkMode => _isDarkMode;
  bool get dailyReminderEnabled => _dailyReminderEnabled;

  double get totalExpenses {
    return filteredExpenses.fold(0.0, (sum, item) => sum + item.amount);
  }

  List<String> get categories {
    final set = <String>{'Barchasi'};
    for (final expense in _expenses) {
      set.add(expense.category);
    }
    return set.toList();
  }

  List<ExpenseModel> get filteredExpenses {
    return _expenses.where((expense) {
      final matchesSearch =
          expense.title.toLowerCase().contains(_searchQuery.toLowerCase());

      final matchesCategory = _selectedCategory == 'Barchasi' ||
          expense.category == _selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  Future<void> loadExpenses() async {
    _expenses = await _expenseService.getExpenses();
    _monthlyBudget = await _expenseService.getBudget();
    _isDarkMode = await _expenseService.getDarkMode();
    _dailyReminderEnabled = await _expenseService.getDailyReminderEnabled();
    await _checkBudgetNotification();
    notifyListeners();
  }

  void setSearchQuery(String value) {
    _searchQuery = value;
    notifyListeners();
  }

  void setCategory(String value) {
    _selectedCategory = value;
    notifyListeners();
  }

  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = 'Barchasi';
    notifyListeners();
  }

  Future<void> setBudget(double value) async {
    _monthlyBudget = value;
    await _expenseService.saveBudget(value);
    await _checkBudgetNotification();
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    await _expenseService.saveDarkMode(value);
    notifyListeners();
  }

  Future<void> setDailyReminderEnabled(bool value) async {
    _dailyReminderEnabled = value;
    await _expenseService.saveDailyReminderEnabled(value);

    if (value) {
      await NotificationService.instance.scheduleDailyReminder(
        hour: 20,
        minute: 0,
      );
    } else {
      await NotificationService.instance.cancelDailyReminder();
    }

    notifyListeners();
  }

  Future<bool> addExpense(ExpenseModel expense) async {
    try {
      await _expenseService.addExpense(expense);
      await loadExpenses();
      return true;
    } catch (e) {
      debugPrint('Add expense error: $e');
      return false;
    }
  }

  Future<bool> updateExpense(ExpenseModel expense) async {
    try {
      await _expenseService.updateExpense(expense);
      await loadExpenses();
      return true;
    } catch (e) {
      debugPrint('Update expense error: $e');
      return false;
    }
  }

  Future<void> deleteExpense(String id) async {
    await _expenseService.deleteExpense(id);
    await loadExpenses();
  }

  double _currentMonthTotal() {
    final now = DateTime.now();

    return _expenses
        .where((e) => e.date.year == now.year && e.date.month == now.month)
        .fold(0.0, (sum, e) => sum + e.amount);
  }

  Future<void> _checkBudgetNotification() async {
    final now = DateTime.now();
    final currentMonthKey =
        '${now.year}-${now.month.toString().padLeft(2, '0')}';

    final total = _currentMonthTotal();
    final lastAlertMonth = await _expenseService.getLastBudgetAlertMonth();

    if (_monthlyBudget > 0 && total > _monthlyBudget) {
      if (lastAlertMonth != currentMonthKey) {
        await NotificationService.instance.showBudgetExceededNotification(
          total: total,
          budget: _monthlyBudget,
        );
        await _expenseService.saveLastBudgetAlertMonth(currentMonthKey);
      }
    } else {
      if (lastAlertMonth == currentMonthKey) {
        await _expenseService.clearLastBudgetAlertMonth();
      }
    }
  }
}