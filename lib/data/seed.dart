import 'package:drift/drift.dart';

import '../domain/enums.dart';
import 'database.dart';

CategoriesCompanion _c(String name, String icon, [EntryKind kind = EntryKind.expense]) =>
    CategoriesCompanion.insert(name: name, kind: kind, icon: icon, locked: const Value(true));

final oneTimeIncome = _c('One-time income', 'oneTime', EntryKind.income);

/// Locked categories: never editable or deletable, only their budget is. Their
/// names are translated through the language files, like every other word.
final defaultCategories = [
  _c('Food', 'food'),
  _c('Groceries', 'groceries'),
  _c('Transport', 'transport'),
  _c('House rent', 'home'),
  _c('Bills', 'bills'),
  _c('Shopping', 'shopping'),
  _c('Health', 'health'),
  _c('Entertainment', 'entertainment'),
  _c('Education', 'education'),
  _c('Travel', 'travel'),
  _c('Credit card', 'card'),
  _c('Other', 'other'),
  _c('Salary', 'salary', EntryKind.income),
  _c('Rent received', 'rent', EntryKind.income),
  oneTimeIncome,
];
