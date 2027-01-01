import 'package:expense_tracker/widget/expenses_items/expenses_list.dart';
import 'package:expense_tracker/models/expense.dart'; // Make sure this contains the Category class
import 'package:flutter/material.dart';
import 'package:expense_tracker/widget/ne_expense.dart';

class Expenses extends StatefulWidget {
  const Expenses({super.key});
  @override
  State<StatefulWidget> createState() {
    return _ExpensesState();
  }
}

class _ExpensesState extends State<Expenses> {
  final List<Expense> _registeredExpenses = [
    Expense(
        title: 'Game',
        amount: 1999.9,
        date: DateTime.now(),
        category: Category.food),
    Expense(
        title: 'Flutter',
        amount: 2000.9,
        date: DateTime.now(),
        category: Category.work),
  ];

  void _addExpense(Expense expense) {
    setState(() {
      _registeredExpenses.add(expense);
    });
  }

  void _removeExpense(Expense expense) {
    final expenseIndex = _registeredExpenses.indexOf(expense);
    if (expenseIndex == -1) return;
    setState(() {
      _registeredExpenses.removeAt(expenseIndex);
    });

// for pop msg to undo and the expense has been deleted
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        duration: const Duration(seconds: 3),
        content: const Text("EXPENSE Deleted"),
        action: SnackBarAction(
          label: "UNDO",
          onPressed: () {
            if (!mounted) return;
            setState(() {
              final restoreIndex = expenseIndex > _registeredExpenses.length
                  ? _registeredExpenses.length
                  : expenseIndex;
              _registeredExpenses.insert(restoreIndex, expense);
            });
          },
        )));
  }

  double get _totalExpenses => _registeredExpenses.fold<double>(
        0,
        (total, expense) => total + expense.amount,
      );

  void _expenseoverlay() {
    showModalBottomSheet(
        isScrollControlled: true,
        context: context,
        builder: (ctx) => NewExpense(onAddExpense: _addExpense));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          title: const Text('Flutter Expense Tracker'),
          actions: [
            IconButton(onPressed: _expenseoverlay, icon: const Icon(Icons.add))
          ],
          centerTitle: true,
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Semantics(
                header: true,
                child: Text(
                  'Total expenses: \$\${_totalExpenses.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
            ),
            Expanded(
                child: _registeredExpenses.isEmpty
                    ? const Center(child: Text("NO Expense"))
                    : ExpensesList(
                        expenses: _registeredExpenses,
                        onRemoved: _removeExpense)),
          ],
        ));
  }
}
