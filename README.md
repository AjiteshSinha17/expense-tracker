# Expense Tracker

A Flutter learning project for recording and managing expenses locally in memory.

## Current behavior

- Add expenses through a modal bottom sheet.
- Display expenses in a list and remove them with an undo action in a three-second SnackBar.
- Categorize expenses as food, travel, leisure or work.
- Generate expense identifiers using UUID and format dates using intl.

The current screen initializes sample expenses and uses StatefulWidget/setState. Persistence is not implemented in the inspected screen. Category aggregation is available in the model; the main screen currently displays a chart placeholder rather than a finished chart.

## Source map

| Path | Responsibility |
| --- | --- |
| `lib/models/expense.dart` | Expense model, categories and ExpenseBucket totals |
| `lib/widget/expenses.dart` | In-memory list, add/remove and undo |
| `lib/widget/ne_expense.dart` | Expense entry widget |
| `lib/widget/expenses_items/` | Expense list and item widgets |
| `lib/widget/chart_bar/` | Chart-related widgets |

## Local development

Use Flutter with a Dart SDK compatible with `^3.5.1`.

```sh
flutter pub get
flutter analyze
flutter test
flutter run
```

## Suggested regression checks

- Adding an expense increases the list length by one.
- Removing an expense and choosing Undo restores it at its original index.
- `ExpenseBucket.forCategory` excludes expenses from other categories.
- An empty bucket totals zero; multiple amounts sum to the expected value (use a floating-point tolerance in tests).

These are suggested checks, not verified test results. No runtime changes are required to use this guide.

## Known edge case: undo after removing the final expense

Code inspection of `lib/widget/expenses.dart` shows that removing the final item sets `isEmpty` to true. The SnackBar undo callback reinserts the item but does not reset that flag, so the empty-state view can remain visible even after restoration. To reproduce manually, remove every item and immediately undo the last removal. Expected: the restored item is visible. Suggested future fix: derive the empty state directly from `_registeredExpenses.isEmpty` instead of maintaining a separate mutable flag. Add a widget regression test before changing runtime behavior. This finding is based on source inspection, not an executed test.

## Expense form lifecycle review

Source inspection of `lib/widget/ne_expense.dart` identifies two lifecycle risks: `_amount` is disposed in a method named `dispoze`, which is not the Flutter lifecycle override, and the date-picker callback calls `setState` after an asynchronous operation without checking `mounted`. A future review branch should consolidate both controller disposals into the actual `dispose()` override and guard the date-picker continuation. Exercise repeated opening and closing of the form and cancellation of the date picker; record actual results separately. These are source-review findings, not executed tests.
