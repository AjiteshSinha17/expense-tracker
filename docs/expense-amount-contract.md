# Expense amount contract

The current entry form (`lib/widget/ne_expense.dart`) trims the title and amount, parses the amount as a double, rejects non-finite and non-positive values, and requires a selected date. The category defaults to leisure. The amount field has a five-character limit and a decimal input formatter; the title field has a 50-character limit.

## Regression scenarios (not executed)

| Input | Expected submission behavior |
| --- | --- |
| Empty or whitespace title | Reject |
| Zero amount | Reject |
| Non-finite amount reaching the parser | Reject |
| Valid positive amount and selected date | Add expense |
| Missing date | Reject |

Check pasted text and decimal editing separately: the anchored filtering expression is not a substitute for whole-value validation. The five-character limit includes the decimal separator, so it is not a five-digit monetary limit.

## Monetary precision

`Expense.amount` and `ExpenseBucket.totalExpenses` use double. Binary floating-point arithmetic can introduce rounding differences (for example, 0.1 + 0.2). For a future currency-aware implementation, consider storing integer minor units with an explicit currency and rounding policy. Do not silently reinterpret existing values. The current dollar prefix is a display label, not currency conversion.

No runtime behavior was changed; these observations are based on source inspection.
