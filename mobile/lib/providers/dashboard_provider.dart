import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/dashboard.dart';

final dashboardProvider = FutureProvider<DashboardData>((ref) async {
  final api = ApiClient();
  final res = await api.dio.get(ApiEndpoints.dashboard);
  return DashboardData.fromJson(res.data as Map<String, dynamic>);
});

class ReadNotificationsNotifier extends Notifier<Set<String>> {
  static const _storageKey = 'jurgui_read_notifications_v1';

  @override
  Set<String> build() {
    Future.microtask(_loadFromPrefs);
    return <String>{};
  }

  Future<void> _loadFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList(_storageKey);
    if (saved != null && saved.isNotEmpty) {
      state = {...state, ...saved};
    }
  }

  Future<void> markAsRead(String id) async {
    if (state.contains(id)) return;
    final next = {...state, id};
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, next.toList());
  }

  Future<void> markAllAsRead(Iterable<String> ids) async {
    final next = {...state, ...ids};
    state = next;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_storageKey, next.toList());
  }
}

final readNotificationsProvider =
    NotifierProvider<ReadNotificationsNotifier, Set<String>>(() {
  return ReadNotificationsNotifier();
});
