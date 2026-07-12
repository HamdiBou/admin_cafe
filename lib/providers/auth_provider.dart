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

  Future<bool> loginWithPin(String pin) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      // In a real app, you'd hash the PIN and compare with pin_hash
      // For now, we'll use Supabase auth with a custom approach
      // This is a simplified version - in production, use proper PIN hashing
      
      // Query employees with matching PIN hash
      // Note: In production, you should hash the PIN before comparing
      final response = await _supabaseService.client
          .from('employees')
          .select()
          .eq('pin_hash', _hashPin(pin))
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
      _error = 'Login failed: $e';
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
        // Check if user is admin
        final employeeResponse = await _supabaseService.client
            .from('employees')
            .select()
            .eq('id', response.user!.id)
            .eq('role', 'admin')
            .eq('active', true)
            .maybeSingle();

        if (employeeResponse != null) {
          _currentUser = Employee.fromJson(employeeResponse);
          notifyListeners();
          return true;
        } else {
          await _supabaseService.client.auth.signOut();
          _error = 'Admin access required';
          notifyListeners();
          return false;
        }
      }
      return false;
    } catch (e) {
      _error = 'Login failed: $e';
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

  String _hashPin(String pin) {
    // In production, use a proper hashing algorithm like bcrypt
    // This is a simplified version for demonstration
    return 'hashed_$pin';
  }
}