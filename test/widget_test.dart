import 'package:expense_tracker/models/expense.dart';
import 'package:expense_tracker/widget/expenses.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Expense makeExpense(double amount, Category category) => Expense(
      title: 'Test expense',
      amount: amount,
      date: DateTime(2026, 1, 1),
      category: category,
    );

void main() {
  test('Expense bucket filters and totals only its category', () {
    final expenses = [
      makeExpense(25.5, Category.food),
      makeExpense(10, Category.travel),
      makeExpense(4.5, Category.food),
    ];

    final bucket = ExpenseBucket.forCategory(expenses, Category.food);

    expect(bucket.expenses, hasLength(2));
    expect(bucket.totalExpenses, 30);
    expect(ExpenseBucket.forCategory(expenses, Category.work).totalExpenses, 0);
  });

  testWidgets('Undo restores the last deleted expense from empty state',
      (tester) async {
    // Real app screen, without relying on the generated counter template.
    await tester.pumpWidget(const MaterialApp(home: Expenses()));

    expect(find.text('Total expenses: \$4000.80'), findsOneWidget);

    Future<void> dismissFirstExpense() async {
      final item = tester.widget<Dismissible>(
        find.byType(Dismissible).first,
      );
      item.onDismissed!(DismissDirection.endToStart);
      await tester.pumpAndSettle();
    }

    await dismissFirstExpense();
    // Let the first snackbar expire before deleting the last expense.
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    await dismissFirstExpense();

    expect(find.text('NO Expense'), findsOneWidget);
    expect(find.byType(Dismissible), findsNothing);
    expect(find.text('Total expenses: \$0.00'), findsOneWidget);

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();

    expect(find.text('NO Expense'), findsNothing);
    expect(find.text('Flutter'), findsOneWidget);
    expect(find.text('Total expenses: \$2000.90'), findsOneWidget);
    expect(find.byType(Dismissible), findsOneWidget);
  });
}
