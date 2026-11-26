
import 'package:flutter/material.dart';
import '../core/app_theme.dart';
import '../models/expense.dart';
import '../services/expense_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final service = ExpenseService();

  List<Expense> expenses = [];
  bool loading = true;
  String? error;
  int selectedTab = 0;

  final categories = [
    'Food', 'Transport', 'Shopping',
    'Bills', 'Health', 'Other'
  ];

  @override
  void initState() {
    super.initState();
    loadExpenses();
  }

  Future<void> loadExpenses() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final result = await service.getExpenses();
      if (!mounted) return;

      setState(() => expenses = result);
    } catch (e) {
      if (!mounted) return;
      setState(() => error = e.toString());
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  bool isThisMonth(Expense e) {
    final now = DateTime.now();
    return e.date.year == now.year &&
        e.date.month == now.month;
  }

  double get monthlyTotal => expenses
      .where(isThisMonth)
      .fold(0.0, (sum, e) => sum + e.amount);

  String money(num amount) =>
      'Rs. ${amount.toStringAsFixed(2)}';

  IconData categoryIcon(String category) {
    switch (category) {
      case 'Food':
        return Icons.restaurant;
      case 'Transport':
        return Icons.directions_bus;
      case 'Shopping':
        return Icons.shopping_bag;
      case 'Bills':
        return Icons.receipt_long;
      case 'Health':
        return Icons.favorite;
      default:
        return Icons.category;
    }
  }

  Future<void> showAddExpense() async {
    final title = TextEditingController();
    final amount = TextEditingController();
    String category = 'Food';
    bool saving = false;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, updateSheet) {
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20, 24, 20,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Add New Expense',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: title,
                      maxLength: 100,
                      decoration: const InputDecoration(
                        labelText: 'Expense title',
                        prefixIcon: Icon(Icons.edit_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: amount,
                      keyboardType:
                          const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Amount (LKR)',
                        prefixIcon:
                            Icon(Icons.payments_outlined),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      initialValue: category,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                      ),
                      items: categories.map((value) {
                        return DropdownMenuItem(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: saving
                          ? null
                          : (value) {
                              updateSheet(() {
                                category = value ?? 'Other';
                              });
                            },
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: saving
                          ? null
                          : () async {
                              final value = double.tryParse(
                                amount.text.trim(),
                              );

                              if (title.text.trim().isEmpty ||
                                  value == null ||
                                  !value.isFinite ||
                                  value <= 0) {
                                ScaffoldMessenger.of(
                                  this.context,
                                ).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Enter a valid title and amount',
                                    ),
                                  ),
                                );
                                return;
                              }

                              updateSheet(() => saving = true);

                              try {
                                await service.addExpense(
                                  title: title.text.trim(),
                                  amount: value,
                                  category: category,
                                );

                                if (!mounted) return;
                                if (sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                                await loadExpenses();
                              } catch (e) {
                                if (!mounted) return;
                                ScaffoldMessenger.of(
                                  this.context,
                                ).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      'Save failed: $e',
                                    ),
                                  ),
                                );
                                updateSheet(() => saving = false);
                              }
                            },
                      child: Text(
                        saving ? 'Saving...' : 'Save Expense',
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    title.dispose();
    amount.dispose();
  }

  Future<void> deleteExpense(Expense expense) async {
    try {
      await service.deleteExpense(expense.id);
      await loadExpenses();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Delete failed: $e')),
      );
    }
  }

  Widget summaryCard() {
    const budget = 40000.0; // Demo value
    final progress =
        (monthlyTotal / budget).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF312E81),
            Color(0xFF1E293B),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Total spent this month',
            style: TextStyle(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          Text(
            money(monthlyTotal),
            style: const TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment:
                MainAxisAlignment.spaceBetween,
            children: [
              const Text('Monthly Budget'),
              Text('${(progress * 100).toStringAsFixed(0)}%'),
            ],
          ),
          const SizedBox(height: 10),
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            borderRadius: BorderRadius.circular(8),
            backgroundColor: Colors.white12,
            color: AppColors.primary,
          ),
          const SizedBox(height: 12),
          Text(
            '${money((budget - monthlyTotal).clamp(0, budget))} remaining',
            style: const TextStyle(
              color: AppColors.muted,
            ),
          ),
        ],
      ),
    );
  }

  Widget transactionTile(Expense expense) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primary
              .withValues(alpha: 0.15),
          child: Icon(
            categoryIcon(expense.category),
            color: AppColors.primary,
          ),
        ),
        title: Text(
          expense.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${expense.category} • ${expense.date.day}/${expense.date.month}/${expense.date.year}',
          style: const TextStyle(
            color: AppColors.muted,
            fontSize: 12,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '- ${money(expense.amount)}',
              style: const TextStyle(
                color: AppColors.expense,
                fontWeight: FontWeight.w600,
              ),
            ),
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                color: AppColors.muted,
              ),
              onPressed: () => deleteExpense(expense),
            ),
          ],
        ),
      ),
    );
  }

  Widget transactionsList(List<Expense> items) {
    if (items.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(
          child: Text(
            'No expenses yet. Add your first expense!',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted),
          ),
        ),
      );
    }

    return Column(
      children: items.map(transactionTile).toList(),
    );
  }

  Widget dashboard() {
    final recent = expenses.take(5).toList();

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Welcome to FinTrack',
          style: TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Take control of your spending',
          style: TextStyle(color: AppColors.muted),
        ),
        const SizedBox(height: 24),
        summaryCard(),
        const SizedBox(height: 28),
        const Text(
          'Recent Transactions',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        transactionsList(recent),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FinTrack',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            onPressed: loadExpenses,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : error != null
              ? Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text('Unable to load expenses'),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: loadExpenses,
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                )
              : selectedTab == 0
                  ? dashboard()
                  : ListView(
                      padding: const EdgeInsets.all(20),
                      children: [
                        const Text(
                          'All Transactions',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 20),
                        transactionsList(expenses),
                      ],
                    ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        onPressed: showAddExpense,
        child: const Icon(Icons.add),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedTab,
        backgroundColor: AppColors.surface,
        indicatorColor:
            AppColors.primary.withValues(alpha: 0.25),
        onDestinationSelected: (index) {
          setState(() => selectedTab = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.receipt_long_outlined),
            selectedIcon: Icon(Icons.receipt_long),
            label: 'Transactions',
          ),
        ],
      ),
    );
  }
}
