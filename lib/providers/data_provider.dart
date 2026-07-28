import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/article.dart';
import '../models/employee.dart';
import '../models/order.dart';
import '../models/shift.dart';
import '../models/bean_bag.dart';
import '../models/inventory.dart';
import '../models/settings_item.dart';
import '../services/supabase_service.dart';

class DataProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  
  // Articles
  List<Article> _articles = [];
  bool _articlesLoading = false;
  
  // Employees
  List<Employee> _employees = [];
  bool _employeesLoading = false;
  
  // Orders
  List<Order> _orders = [];
  bool _ordersLoading = false;
  
  // Shifts
  List<Shift> _shifts = [];
  bool _shiftsLoading = false;
  
  // Bean Bags
  List<BeanBag> _beanBags = [];
  bool _beanBagsLoading = false;
  RealtimeChannel? _beanBagsChannel;
  
  // Inventory
  List<InventoryItem> _inventory = [];
  bool _inventoryLoading = false;
  RealtimeChannel? _inventoryChannel;
  
  // Settings
  List<SettingsItem> _settings = [];
  bool _settingsLoading = false;

  // Dashboard
  Map<String, dynamic> _dashboardStats = {};
  bool _dashboardLoading = false;

  // Getters
  List<SettingsItem> get settings => _settings;
  bool get settingsLoading => _settingsLoading;
  List<Article> get articles => _articles;
  bool get articlesLoading => _articlesLoading;
  
  List<Employee> get employees => _employees;
  bool get employeesLoading => _employeesLoading;
  
  List<Order> get orders => _orders;
  bool get ordersLoading => _ordersLoading;
  
  List<Shift> get shifts => _shifts;
  bool get shiftsLoading => _shiftsLoading;
  
  List<BeanBag> get beanBags => _beanBags;
  bool get beanBagsLoading => _beanBagsLoading;
  List<BeanBag> get activeBeanBags => _beanBags.where((b) => b.isActive).toList();
  List<BeanBag> get flaggedBeanBags => _beanBags.where((b) => b.flagged).toList();
  
  List<InventoryItem> get inventory => _inventory;
  bool get inventoryLoading => _inventoryLoading;
  List<InventoryItem> get lowStockItems => _inventory.where((i) => i.isLowStock).toList();
  
  Map<String, dynamic> get dashboardStats => _dashboardStats;
  bool get dashboardLoading => _dashboardLoading;

  // ==================== ARTICLES ====================
  
  Future<void> loadArticles({bool activeOnly = false}) async {
    _articlesLoading = true;
    notifyListeners();
    
    try {
      _articles = await _supabaseService.getArticles(activeOnly: activeOnly);
    } catch (e) {
      debugPrint('Error loading articles: $e');
    } finally {
      _articlesLoading = false;
      notifyListeners();
    }
  }

  Future<Article?> createArticle(Article article) async {
    try {
      final newArticle = await _supabaseService.createArticle(article);
      _articles.add(newArticle);
      notifyListeners();
      return newArticle;
    } catch (e) {
      debugPrint('Error creating article: $e');
      return null;
    }
  }

  Future<bool> updateArticle(Article article) async {
    try {
      final updated = await _supabaseService.updateArticle(article);
      final index = _articles.indexWhere((a) => a.id == article.id);
      if (index != -1) {
        _articles[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Error updating article: $e');
      return false;
    }
  }

  Future<bool> deleteArticle(String id) async {
    try {
      await _supabaseService.deleteArticle(id);
      _articles.removeWhere((a) => a.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting article: $e');
      return false;
    }
  }

  // ==================== EMPLOYEES ====================
  
  Future<void> loadEmployees({bool activeOnly = false}) async {
    _employeesLoading = true;
    notifyListeners();
    
    try {
      _employees = await _supabaseService.getEmployees(activeOnly: activeOnly);
    } catch (e) {
      debugPrint('Error loading employees: $e');
    } finally {
      _employeesLoading = false;
      notifyListeners();
    }
  }

  Future<Employee?> createEmployee(Employee employee) async {
    try {
      final newEmployee = await _supabaseService.createEmployee(employee);
      _employees.add(newEmployee);
      notifyListeners();
      return newEmployee;
    } catch (e) {
      debugPrint('Error creating employee: $e');
      return null;
    }
  }

  Future<bool> updateEmployee(Employee employee) async {
    try {
      final updated = await _supabaseService.updateEmployee(employee);
      final index = _employees.indexWhere((e) => e.id == employee.id);
      if (index != -1) {
        _employees[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Error updating employee: $e');
      return false;
    }
  }

  Future<bool> deleteEmployee(String id) async {
    try {
      await _supabaseService.deleteEmployee(id);
      _employees.removeWhere((e) => e.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting employee: $e');
      return false;
    }
  }

  // ==================== ORDERS ====================
  
  Future<void> loadOrders({
    String? shiftId,
    String? employeeId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    _ordersLoading = true;
    notifyListeners();
    
    try {
      _orders = await _supabaseService.getOrders(
        shiftId: shiftId,
        employeeId: employeeId,
        startDate: startDate,
        endDate: endDate,
      );
    } catch (e) {
      debugPrint('Error loading orders: $e');
    } finally {
      _ordersLoading = false;
      notifyListeners();
    }
  }

  Future<Order?> createOrder(Order order) async {
    try {
      final newOrder = await _supabaseService.createOrder(order);
      _orders.insert(0, newOrder);
      notifyListeners();
      return newOrder;
    } catch (e) {
      debugPrint('Error creating order: $e');
      return null;
    }
  }

  // ==================== SHIFTS ====================
  
  Future<void> loadShifts({String? employeeId, bool openOnly = false}) async {
    _shiftsLoading = true;
    notifyListeners();
    
    try {
      _shifts = await _supabaseService.getShifts(employeeId: employeeId, openOnly: openOnly);
    } catch (e) {
      debugPrint('Error loading shifts: $e');
    } finally {
      _shiftsLoading = false;
      notifyListeners();
    }
  }

  Future<Shift?> createShift(Shift shift) async {
    try {
      final newShift = await _supabaseService.createShift(shift);
      _shifts.insert(0, newShift);
      notifyListeners();
      return newShift;
    } catch (e) {
      debugPrint('Error creating shift: $e');
      return null;
    }
  }

  Future<bool> updateShift(Shift shift) async {
    try {
      final updated = await _supabaseService.updateShift(shift);
      final index = _shifts.indexWhere((s) => s.id == shift.id);
      if (index != -1) {
        _shifts[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Error updating shift: $e');
      return false;
    }
  }

  // ==================== BEAN BAGS ====================
  
  Future<void> loadBeanBags({
    String? employeeId,
    String? shiftId,
    bool activeOnly = false,
  }) async {
    _beanBagsLoading = true;
    notifyListeners();
    
    try {
      _beanBags = await _supabaseService.getBeanBags(
        employeeId: employeeId,
        shiftId: shiftId,
        activeOnly: activeOnly,
      );
      
      // Subscribe to real-time updates
      _subscribeToBeanBags();
    } catch (e) {
      debugPrint('Error loading bean bags: $e');
    } finally {
      _beanBagsLoading = false;
      notifyListeners();
    }
  }

  void _subscribeToBeanBags() {
    _beanBagsChannel?.unsubscribe();
    _beanBagsChannel = _supabaseService.subscribeToBeanBags((beanBags) {
      _beanBags = beanBags;
      notifyListeners();
    });
  }

  Future<BeanBag?> createBeanBag(BeanBag beanBag) async {
    try {
      final newBeanBag = await _supabaseService.createBeanBag(beanBag);
      _beanBags.insert(0, newBeanBag);
      notifyListeners();
      return newBeanBag;
    } catch (e) {
      debugPrint('Error creating bean bag: $e');
      return null;
    }
  }

  Future<bool> updateBeanBag(BeanBag beanBag) async {
    try {
      final updated = await _supabaseService.updateBeanBag(beanBag);
      final index = _beanBags.indexWhere((b) => b.id == beanBag.id);
      if (index != -1) {
        _beanBags[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Error updating bean bag: $e');
      return false;
    }
  }

  // ==================== INVENTORY ====================
  
  Future<void> loadInventory() async {
    _inventoryLoading = true;
    notifyListeners();
    
    try {
      _inventory = await _supabaseService.getInventory();
      
      // Subscribe to real-time updates
      _subscribeToInventory();
    } catch (e) {
      debugPrint('Error loading inventory: $e');
    } finally {
      _inventoryLoading = false;
      notifyListeners();
    }
  }

  void _subscribeToInventory() {
    _inventoryChannel?.unsubscribe();
    _inventoryChannel = _supabaseService.subscribeToInventory((inventory) {
      _inventory = inventory;
      notifyListeners();
    });
  }

  Future<InventoryItem?> createInventoryItem(InventoryItem item) async {
    try {
      final newItem = await _supabaseService.createInventoryItem(item);
      _inventory.add(newItem);
      notifyListeners();
      return newItem;
    } catch (e) {
      debugPrint('Error creating inventory item: $e');
      return null;
    }
  }

  Future<bool> updateInventoryItem(InventoryItem item) async {
    try {
      final updated = await _supabaseService.updateInventoryItem(item);
      final index = _inventory.indexWhere((i) => i.id == item.id);
      if (index != -1) {
        _inventory[index] = updated;
        notifyListeners();
      }
      return true;
    } catch (e) {
      debugPrint('Error updating inventory item: $e');
      return false;
    }
  }

  Future<bool> deleteInventoryItem(String id) async {
    try {
      await _supabaseService.deleteInventoryItem(id);
      _inventory.removeWhere((i) => i.id == id);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting inventory item: $e');
      return false;
    }
  }

  // ==================== SETTINGS ====================

  Future<void> loadSettings() async {
    _settingsLoading = true;
    notifyListeners();
    try {
      _settings = await _supabaseService.getSettings();
    } catch (e) {
      debugPrint('Error loading settings: $e');
    } finally {
      _settingsLoading = false;
      notifyListeners();
    }
  }

  Future<SettingsItem?> updateSettingsItem(SettingsItem item) async {
    try {
      final updated = await _supabaseService.updateSettings(item);
      final index = _settings.indexWhere((s) => s.key == item.key);
      if (index != -1) {
        _settings[index] = updated;
      } else {
        _settings.add(updated);
      }
      notifyListeners();
      return updated;
    } catch (e) {
      debugPrint('Error saving setting: $e');
      return null;
    }
  }

  Future<bool> deleteSettingsItem(String key) async {
    try {
      await _supabaseService.deleteSettings(key);
      _settings.removeWhere((s) => s.key == key);
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Error deleting setting: $e');
      return false;
    }
  }

  // ==================== DASHBOARD ====================
  
  Future<void> loadDashboardStats() async {
    _dashboardLoading = true;
    notifyListeners();
    
    try {
      _dashboardStats = await _supabaseService.getDashboardStats();
    } catch (e) {
      debugPrint('Error loading dashboard stats: $e');
    } finally {
      _dashboardLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _beanBagsChannel?.unsubscribe();
    _inventoryChannel?.unsubscribe();
    super.dispose();
  }
}