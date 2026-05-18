import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/expense_provider.dart';
import '../utils/app_colors.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final TextEditingController _budgetController = TextEditingController();

  @override
  void dispose() {
    _budgetController.dispose();
    super.dispose();
  }

  Future<void> _showBudgetDialog(
    BuildContext context,
    ExpenseProvider provider,
  ) async {
    _budgetController.text = provider.monthlyBudget.toStringAsFixed(0);

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Oylik budjetni o‘zgartirish"),
          content: TextField(
            controller: _budgetController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              hintText: "Masalan: 1500000",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Bekor qilish"),
            ),
            ElevatedButton(
              onPressed: () async {
                final value = double.tryParse(
                  _budgetController.text.trim().replaceAll(',', '.'),
                );

                if (value != null && value > 0) {
                  await provider.setBudget(value);
                  if (!mounted) return;
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text("Budjet muvaffaqiyatli saqlandi"),
                    ),
                  );
                }
              },
              child: const Text("Saqlash"),
            ),
          ],
        );
      },
    );
  }

  Widget _sectionTitle(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 10, top: 8),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ExpenseProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Sozlamalar"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          _sectionTitle("Asosiy"),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text("Dark mode"),
                  subtitle: const Text("Ko‘zni charchatmaydigan qorong‘i rejim"),
                  value: provider.isDarkMode,
                  onChanged: (value) async {
                    await provider.setDarkMode(value);
                  },
                  secondary: const Icon(Icons.dark_mode_rounded),
                ),
                const Divider(height: 1),
                SwitchListTile(
                  title: const Text("Daily reminder"),
                  subtitle: const Text("Har kuni xarajat yozishni eslatadi"),
                  value: provider.dailyReminderEnabled,
                  onChanged: (value) async {
                    await provider.setDailyReminderEnabled(value);
                  },
                  secondary: const Icon(Icons.notifications_active_rounded),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.account_balance_wallet_rounded),
                  title: const Text("Oylik budjet"),
                  subtitle: Text(
                    "${provider.monthlyBudget.toStringAsFixed(0)} so'm",
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showBudgetDialog(context, provider),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _sectionTitle("Ma’lumot"),
          Card(
            child: Column(
              children: const [
                ListTile(
                  leading: Icon(Icons.info_outline_rounded),
                  title: Text("Ilova haqida"),
                  subtitle: Text(
                    "SmartSpend AI — xarajatlarni tahlil qiluvchi aqlli mobil ilova.",
                  ),
                ),
                Divider(height: 1),
                ListTile(
                  leading: Icon(Icons.school_rounded),
                  title: Text("Diplom loyihasi"),
                  subtitle: Text(
                    "Muallif: Anvar\nTexnologiyalar: Flutter, Hive, Provider",
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: AppColors.primaryGradient,
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Premium tajriba",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  "Sozlamalar orqali ilovani o‘zingga moslab boshqarishing mumkin.",
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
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