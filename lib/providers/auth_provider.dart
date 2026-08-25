import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/employee.dart';
import '../services/supabase_service.dart';

class AuthProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  
  Employee? _currentUser;
  bool _isLoading = false;
  String? _error;

  Employee? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.role == EmployeeRole.admin;

  @visibleForTesting
  void setCurrentUserForTesting(Employee employee) {
    _currentUser = employee;
    notifyListeners();
  }

  Future<bool> loginWithPin(String pin) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // In a real app, you'd hash the PIN and compare with the stored PIN value.
      // The current Supabase schema uses the 'pin' column.
      final response = await _supabaseService.client
          .from('employees')
          .select()
          .eq('pin', _hashPin(pin))
          .eq('active', true)
          .maybeSingle();

      if (response != null) {
        _currentUser = Employee.fromJson(response);
        notifyListeners();
        return true;
      } else {
        _error = 'Invalid PIN';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = e is AuthException
          ? 'Authentication error: ${e.message}'
          : 'Login failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> loginAsAdmin(String email, String password) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _supabaseService.client.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        final employeeResponse = await _supabaseService.client
            .from('employees')
            .select()
            .eq('id', response.user!.id)
            .eq('active', true)
            .maybeSingle();

        if (employeeResponse != null) {
          final roleValue = employeeResponse['role'];
          final isAdmin = roleValue == 'admin' || roleValue == 'Admin' || roleValue == 'ADMIN';

          if (isAdmin) {
            _currentUser = Employee.fromJson(employeeResponse);
            notifyListeners();
            return true;
          }
        }

        final createdEmployee = await _ensureEmployeeRecordForAuthUser(
          authUserId: response.user!.id,
          email: email,
        );

        if (createdEmployee != null) {
          _currentUser = Employee.fromJson(createdEmployee);
          notifyListeners();
          return true;
        }

        await _supabaseService.client.auth.signOut();
        _error = 'Admin access required';
        notifyListeners();
        return false;
      }
      return false;
    } catch (e) {
      _error = e is AuthException
          ? 'Authentication error: ${e.message}'
          : 'Login failed: $e';
      notifyListeners();
      return false;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  Future<Map<String, dynamic>?> _ensureEmployeeRecordForAuthUser({
    required String authUserId,
    required String email,
  }) async {
    final username = email.split('@').first;
    final fallbackName = username.isNotEmpty ? username : 'Admin';

    try {
      final created = await _supabaseService.client
          .from('employees')
          .upsert({
            'id': authUserId,
            'name': fallbackName,
            'role': 'admin',
            'active': true,
            'username': username,
            'password_hash': 'dummy_hash',
            'default_opening_float': 50.0,
            'default_opening_cash': 0.0,
          }, onConflict: 'id')
          .select()
          .single();

      return created;
    } catch (e) {
      debugPrint('Failed to create employee record for auth user: $e');
      return null;
    }
  }

  String _hashPin(String pin) {
    // In production, use a proper hashing algorithm like bcrypt
    // This is a simplified version for demonstration
    return 'hashed_$pin';
  }
}

