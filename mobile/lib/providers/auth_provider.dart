import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api/api_client.dart';
import '../core/api/api_endpoints.dart';
import 'animals_provider.dart';
import 'dashboard_provider.dart';
import 'expenses_provider.dart';
import 'reproduction_provider.dart';

class AuthState {
  final bool isAuthenticated;
  final bool isInitializing;
  final bool isLoading;
  final String? error;
  final Map<String, dynamic>? user;

  const AuthState({
    required this.isAuthenticated,
    this.isInitializing = false,
    this.isLoading = false,
    this.error,
    this.user,
  });

  AuthState copyWith({
    bool? isAuthenticated,
    bool? isInitializing,
    bool? isLoading,
    String? error,
    bool clearError = false,
    Map<String, dynamic>? user,
  }) {
    return AuthState(
      isAuthenticated: isAuthenticated ?? this.isAuthenticated,
      isInitializing: isInitializing ?? this.isInitializing,
      isLoading: isLoading ?? this.isLoading,
      error: clearError ? null : (error ?? this.error),
      user: user ?? this.user,
    );
  }
}

class AuthNotifier extends Notifier<AuthState> {
  final ApiClient _api = ApiClient();

  @override
  AuthState build() {
    Future.microtask(() => checkAuth());
    return const AuthState(
      isAuthenticated: false,
      isInitializing: true,
      isLoading: false,
    );
  }

  void _refreshAppDataProviders() {
    ref.invalidate(dashboardProvider);
    ref.invalidate(animalsListProvider);
    ref.invalidate(pregnanciesProvider);
    ref.invalidate(matingsProvider);
    ref.invalidate(expensesProvider);
    ref.invalidate(sectorsProvider);
    ref.invalidate(breedsProvider);
  }

  Future<void> checkAuth() async {
    final hasToken = await _api.hasToken();
    if (!hasToken) {
      state = const AuthState(
        isAuthenticated: false,
        isInitializing: false,
        isLoading: false,
      );
      return;
    }

    try {
      final res = await _api.dio.get(ApiEndpoints.me);
      state = AuthState(
        isAuthenticated: true,
        isInitializing: false,
        isLoading: false,
        user: res.data as Map<String, dynamic>?,
      );
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) {
        await _api.clearToken();
        state = const AuthState(
          isAuthenticated: false,
          isInitializing: false,
          isLoading: false,
        );
      } else {
        // Mode hors-ligne temporaire : conserver la session si un jeton existe
        state = const AuthState(
          isAuthenticated: true,
          isInitializing: false,
          isLoading: false,
        );
      }
    } catch (_) {
      state = const AuthState(
        isAuthenticated: false,
        isInitializing: false,
        isLoading: false,
      );
    }
  }

  Future<bool> login(String email, String password) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final formData = FormData.fromMap({
        'username': email.trim(),
        'password': password,
      });

      final res = await _api.dio.post(
        ApiEndpoints.login,
        data: formData,
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      final token = res.data['access_token'] as String;
      final user = res.data['user'] as Map<String, dynamic>?;

      await _api.setToken(token);
      state = AuthState(
        isAuthenticated: true,
        isInitializing: false,
        isLoading: false,
        user: user,
      );
      _refreshAppDataProviders();
      return true;
    } on DioException catch (e) {
      final response = e.response;
      final responseData = response?.data;
      final detail = responseData is Map ? responseData['detail'] : null;
      final message = switch (response?.statusCode) {
        null => switch (e.type) {
          DioExceptionType.connectionTimeout =>
            'Délai de connexion dépassé. Vérifiez que le serveur est démarré.',
          DioExceptionType.receiveTimeout =>
            'Le serveur met trop de temps à répondre.',
          DioExceptionType.sendTimeout =>
            'Délai d’envoi dépassé. Vérifiez votre connexion.',
          DioExceptionType.connectionError =>
            'Impossible de joindre le serveur. Vérifiez son adresse et votre connexion.',
          _ => 'Une erreur réseau est survenue pendant la connexion.',
        },
        401 || 403 => detail?.toString() ?? 'Email ou mot de passe incorrect',
        final statusCode =>
          detail?.toString() ?? 'Erreur du serveur (HTTP $statusCode).',
      };
      state = state.copyWith(isLoading: false, error: message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isLoading: false,
        error: 'Une erreur inattendue est survenue pendant la connexion.',
      );
      return false;
    }
  }

  Future<bool> register({
    required String fullName,
    required String email,
    required String password,
    String? phone,
    String role = 'admin',
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _api.dio.post(
        ApiEndpoints.register,
        data: {
          'full_name': fullName.trim(),
          'email': email.trim(),
          'password': password,
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
          'role': role,
        },
      );

      final token = res.data['access_token'] as String;
      final user = res.data['user'] as Map<String, dynamic>?;

      await _api.setToken(token);
      state = AuthState(
        isAuthenticated: true,
        isInitializing: false,
        isLoading: false,
        user: user,
      );
      _refreshAppDataProviders();
      return true;
    } on DioException catch (e) {
      final detail = e.response?.data is Map
          ? (e.response?.data['detail'] ??
              'Erreur lors de la création du compte')
          : 'Erreur lors de la création du compte';
      state = state.copyWith(isLoading: false, error: detail.toString());
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de joindre le serveur',
      );
      return false;
    }
  }

  Future<bool> updateProfile({
    String? fullName,
    String? email,
    String? phone,
    String? password,
  }) async {
    state = state.copyWith(isLoading: true, clearError: true);
    try {
      final res = await _api.dio.put(
        ApiEndpoints.me,
        data: {
          if (fullName != null) 'full_name': fullName.trim(),
          if (email != null) 'email': email.trim(),
          if (phone != null) 'phone': phone.trim(),
          if (password != null && password.isNotEmpty) 'password': password,
        },
      );
      state = state.copyWith(
        isLoading: false,
        user: res.data as Map<String, dynamic>?,
      );
      return true;
    } on DioException catch (e) {
      final detail = e.response?.data is Map
          ? (e.response?.data['detail'] ?? 'Erreur lors de la mise à jour')
          : 'Erreur lors de la mise à jour';
      state = state.copyWith(isLoading: false, error: detail.toString());
      return false;
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Impossible de joindre le serveur',
      );
      return false;
    }
  }

  Future<List<Map<String, dynamic>>> fetchTeamUsers() async {
    try {
      final res = await _api.dio.get(ApiEndpoints.users);
      final list = res.data as List<dynamic>;
      return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
    } catch (_) {
      return [];
    }
  }

  Future<bool> createTeamMember({
    required String fullName,
    required String email,
    required String password,
    required String role,
    String? phone,
  }) async {
    try {
      await _api.dio.post(
        ApiEndpoints.users,
        data: {
          'full_name': fullName.trim(),
          'email': email.trim(),
          'password': password,
          'role': role,
          if (phone != null && phone.trim().isNotEmpty) 'phone': phone.trim(),
        },
      );
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    await _api.clearToken();
    state = const AuthState(
      isAuthenticated: false,
      isInitializing: false,
      isLoading: false,
    );
  }
}

final authProvider = NotifierProvider<AuthNotifier, AuthState>(() {
  return AuthNotifier();
});
