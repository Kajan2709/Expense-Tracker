import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/material.dart';

void main() {
  runApp(const MaterialApp(home: ExpenseApp()));
}

// MODEL CLASS (Important for real projects)
class Expense {
  final String name;
  final int amount;

  Expense({required this.name, required this.amount});
}

class ExpenseApp extends StatefulWidget {
  const ExpenseApp({super.key});

  @override
  State<ExpenseApp> createState() => _ExpenseAppState();
}

class _ExpenseAppState extends State<ExpenseApp> {
  int totalSpent = 0;
  int currentItemCost = 0;

  List<Expense> expenses = [];

  final TextEditingController _itemController = TextEditingController();

  @override
  void dispose() {
    _itemController.dispose();
    super.dispose();
  }

  void addExpense() {
    if (_itemController.text.isEmpty || currentItemCost == 0) return;

    setState(() {
      expenses.add(
        Expense(
          name: _itemController.text,
          amount: currentItemCost,
        ),
      );

      totalSpent += currentItemCost;
      currentItemCost = 0;
      _itemController.clear();
    });
  }

  void deleteExpense(int index) {
    setState(() {
      totalSpent -= expenses[index].amount;
      expenses.removeAt(index);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.greenAccent[100],
      appBar: AppBar(
        title: const Text('Expense Tracker Project'),
        backgroundColor: Colors.green,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // TOTAL
            Text(
              'Total: Rs. $totalSpent',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: totalSpent > 10000 ? Colors.red : Colors.black,
              ),
            ),

            const SizedBox(height: 20),

            // INPUT
            TextField(
              controller: _itemController,
              decoration: const InputDecoration(
                labelText: 'Item Name',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'Item Cost: Rs. $currentItemCost',
              style: const TextStyle(fontSize: 18),
            ),

            const SizedBox(height: 10),

            // BUTTONS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildAmountButton(10),
                _buildAmountButton(100),
                _buildAmountButton(1000),
              ],
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: addExpense,
              child: const Text('Add Expense'),
            ),

            const SizedBox(height: 20),

            const Text(
              'History',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            // LIST
            Expanded(
              child: expenses.isEmpty
                  ? const Center(child: Text('No expenses yet'))
                  : ListView.builder(
                      itemCount: expenses.length,
                      itemBuilder: (context, index) {
                        final item = expenses[index];

                        return Card(
                          child: ListTile(
                            title: Text(item.name),
                            subtitle: Text('Rs. ${item.amount}'),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => deleteExpense(index),
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountButton(int value) {
    return ElevatedButton(
      onPressed: () => setState(() => currentItemCost += value),
      child: Text('+ Rs. $value'),
    );
  }
}