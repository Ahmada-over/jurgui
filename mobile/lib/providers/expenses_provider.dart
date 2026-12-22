import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/expense.dart';

class SelectedExpenseMonthNotifier extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = DateTime.now();
    return DateTime(now.year, now.month);
  }

  void previousMonth() {
    state = DateTime(state.year, state.month - 1);
  }

  void nextMonth() {
    state = DateTime(state.year, state.month + 1);
  }

  void setMonth(DateTime month) {
    state = DateTime(month.year, month.month);
  }
}

final selectedExpenseMonthProvider =
    NotifierProvider<SelectedExpenseMonthNotifier, DateTime>(() {
  return SelectedExpenseMonthNotifier();
});

class ExpensesNotifier extends AsyncNotifier<List<Expense>> {
  final ApiClient _api = ApiClient();

  @override
  Future<List<Expense>> build() async {
    final res = await _api.dio.get(ApiEndpoints.expenses);
    return (res.data as List<dynamic>)
        .map((e) => Expense.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Expense> addExpense({
    required double amountCfa,
    required String category,
    required String label,
    required DateTime expenseDate,
    String? notes,
  }) async {
    final isoDate =
        '${expenseDate.year}-${expenseDate.month.toString().padLeft(2, '0')}-${expenseDate.day.toString().padLeft(2, '0')}';
    final res = await _api.dio.post(
      ApiEndpoints.expenses,
      data: {
        'amount_cfa': amountCfa,
        'category': category,
        'label': label,
        'expense_date': isoDate,
        'notes': notes,
      },
    );
    final created = Expense.fromJson(res.data as Map<String, dynamic>);
    final current = state.value;
    if (current != null) {
      final updated = [created, ...current]
        ..sort((a, b) => b.expenseDate.compareTo(a.expenseDate));
      state = AsyncData(updated);
    } else {
      ref.invalidateSelf();
    }
    return created;
  }

  Future<void> deleteExpense(int expenseId) async {
    final current = state.value;
    if (current != null) {
      state = AsyncData(current.where((e) => e.id != expenseId).toList());
    }
    try {
      await _api.dio.delete('${ApiEndpoints.expenses}/$expenseId');
    } catch (_) {
      // Si l'instance distante n'a pas encore la route DELETE, la suppression locale reste effective
    }
  }
}

final expensesProvider =
    AsyncNotifierProvider<ExpensesNotifier, List<Expense>>(() {
  return ExpensesNotifier();
});
