import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:flutter/foundation.dart';
import '../models/article.dart';
import '../models/employee.dart';
import '../models/order.dart';
import '../models/shift.dart';
import '../models/bean_bag.dart';
import '../models/inventory.dart';
import '../models/settings_item.dart';

class SupabaseService {
  static final SupabaseService _instance = SupabaseService._internal();
  factory SupabaseService() => _instance;
  SupabaseService._internal();

  SupabaseClient get client => Supabase.instance.client;

  Future<void> _deleteWithFKCheck(String table, String id) async {
    try {
      await client.from(table).delete().eq('id', id);
    } on PostgrestException catch (e) {
      if (e.code == '23503' || e.message.contains('foreign key constraint')) {
        throw 'Cannot delete this record because it is referenced elsewhere in the system. Consider deactivating it instead by toggling "active" status.';
      }
      rethrow;
    }
  }

  // ==================== ARTICLES ====================
  
  Future<List<Article>> getArticles({bool activeOnly = false}) async {
    var query = client.from('articles').select();
    if (activeOnly) {
      query = query.eq('active', true);
    }
    final response = await query.order('name');
    return (response as List).map((json) => Article.fromJson(json)).toList();
  }

  Future<Article> createArticle(Article article) async {
    final response = await client
        .from('articles')
        .insert(article.toJson())
        .select()
        .single();
    return Article.fromJson(response);
  }

  Future<Article> updateArticle(Article article) async {
    final response = await client
        .from('articles')
        .update(article.toJson())
        .eq('id', article.id)
        .select()
        .single();
    return Article.fromJson(response);
  }

  Future<void> deleteArticle(String id) async {
    await _deleteWithFKCheck('articles', id);
  }

  // ==================== EMPLOYEES ====================
  
  Future<List<Employee>> getEmployees({bool activeOnly = false}) async {
    var query = client.from('employees').select();
    if (activeOnly) {
      query = query.eq('active', true);
    }
    final response = await query.order('name');
    return (response as List).map((json) => Employee.fromJson(json)).toList();
  }

  Future<Employee> createEmployee(Employee employee) async {
    final response = await client
        .from('employees')
        .insert(employee.toJson())
        .select()
        .single();
    return Employee.fromJson(response);
  }

  Future<Employee> updateEmployee(Employee employee) async {
    final response = await client
        .from('employees')
        .update(employee.toJson())
        .eq('id', employee.id)
        .select()
        .single();
    return Employee.fromJson(response);
  }

  Future<void> deleteEmployee(String id) async {
    await _deleteWithFKCheck('employees', id);
  }

  // ==================== ORDERS ====================
  
  Future<List<Order>> getOrders({
    String? shiftId,
    String? employeeId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    dynamic query = client.from('orders').select('*, order_items(*)');

    if (shiftId != null) query = query.eq('shift_id', shiftId);
    if (employeeId != null) query = query.eq('employee_id', employeeId);
    if (startDate != null) query = query.gte('created_at', startDate.toIso8601String());
    if (endDate != null) query = query.lte('created_at', endDate.toIso8601String());

    final response = await query.order('created_at', ascending: false);
    return (response as List).map((json) => Order.fromJson(json)).toList();
  }

  Future<Order> createOrder(Order order) async {
    final response = await client
        .from('orders')
        .insert(order.toJson())
        .select()
        .single();

    final List<OrderItem> savedItems = [];
    if (order.items.isNotEmpty) {
      final itemsJson = order.items.map((item) => item.toJson()).toList();
      final itemsResponse = await client
          .from('order_items')
          .insert(itemsJson)
          .select();
      savedItems.addAll(
        (itemsResponse as List).map((json) => OrderItem.fromJson(json)).toList()
      );
    }

    final jsonWithItems = Map<String, dynamic>.from(response);
    jsonWithItems['order_items'] = savedItems.map((e) => e.toJson()).toList();
    return Order.fromJson(jsonWithItems);
  }

  Future<double> getTotalIncome({
    String? shiftId,
    String? employeeId,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    dynamic query = client.from('orders').select('total');
    
    if (shiftId != null) query = query.eq('shift_id', shiftId);
    if (employeeId != null) query = query.eq('employee_id', employeeId);
    if (startDate != null) query = query.gte('created_at', startDate.toIso8601String());
    if (endDate != null) query = query.lte('created_at', endDate.toIso8601String());

    final response = await query;
    return (response as List).fold<double>(0.0, (double sum, item) => sum + (item['total'] as num).toDouble());
  }

  // ==================== SHIFTS ====================
  
  Future<List<Shift>> getShifts({String? employeeId, bool openOnly = false}) async {
    dynamic query = client.from('shifts').select();
    
    if (employeeId != null) query = query.eq('employee_id', employeeId);
    if (openOnly) query = query.is_('closed_at', null);

    final response = await query.order('opened_at', ascending: false);
    return (response as List).map((json) => Shift.fromJson(json)).toList();
  }

  Future<Shift> createShift(Shift shift) async {
    final response = await client
        .from('shifts')
        .insert(shift.toJson())
        .select()
        .single();
    return Shift.fromJson(response);
  }

  Future<Shift> updateShift(Shift shift) async {
    final response = await client
        .from('shifts')
        .update(shift.toJson())
        .eq('id', shift.id)
        .select()
        .single();
    return Shift.fromJson(response);
  }

  // ==================== BEAN BAGS ====================
  
  Future<List<BeanBag>> getBeanBags({
    String? employeeId,
    String? shiftId,
    bool activeOnly = false,
  }) async {
    dynamic query = client.from('bean_bags').select();
    
    if (employeeId != null) query = query.eq('employee_id', employeeId);
    if (shiftId != null) query = query.eq('shift_id', shiftId);
    if (activeOnly) query = query.is_('ended_at', null);

    final response = await query.order('started_at', ascending: false);
    return (response as List).map((json) => BeanBag.fromJson(json)).toList();
  }

  Future<BeanBag> createBeanBag(BeanBag beanBag) async {
    final response = await client
        .from('bean_bags')
        .insert(beanBag.toJson())
        .select()
        .single();
    return BeanBag.fromJson(response);
  }

  Future<BeanBag> updateBeanBag(BeanBag beanBag) async {
    final response = await client
        .from('bean_bags')
        .update(beanBag.toJson())
        .eq('id', beanBag.id)
        .select()
        .single();
    return BeanBag.fromJson(response);
  }

  RealtimeChannel subscribeToBeanBags(Function(List<BeanBag>) onUpdate) {
    return client
        .channel('bean_bags_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'bean_bags',
          callback: (payload) async {
            final beanBags = await getBeanBags();
            onUpdate(beanBags);
          },
        )
        .subscribe();
  }

  // ==================== INVENTORY ====================
  
  Future<List<InventoryItem>> getInventory() async {
    final response = await client
        .from('inventory')
        .select('*, articles(name)')
        .order('updated_at', ascending: false);
    return (response as List).map((json) => InventoryItem.fromJson(json)).toList();
  }

  Future<InventoryItem> createInventoryItem(InventoryItem item) async {
    final response = await client
        .from('inventory')
        .insert(item.toJson())
        .select()
        .single();
    return InventoryItem.fromJson(response);
  }

  Future<InventoryItem> updateInventoryItem(InventoryItem item) async {
    final response = await client
        .from('inventory')
        .update(item.toJson())
        .eq('id', item.id)
        .select()
        .single();
    return InventoryItem.fromJson(response);
  }

  Future<void> deleteInventoryItem(String id) async {
    await _deleteWithFKCheck('inventory', id);
  }

  RealtimeChannel subscribeToInventory(Function(List<InventoryItem>) onUpdate) {
    return client
        .channel('inventory_changes')
        .onPostgresChanges(
          event: PostgresChangeEvent.all,
          schema: 'public',
          table: 'inventory',
          callback: (payload) async {
            final inventory = await getInventory();
            onUpdate(inventory);
          },
        )
        .subscribe();
  }

  // ==================== SETTINGS ====================

  Future<List<SettingsItem>> getSettings() async {
    final response = await client
        .from('settings')
        .select();
    return (response as List).map((json) => SettingsItem.fromJson(json)).toList();
  }

  Future<SettingsItem> updateSettings(SettingsItem item) async {
    final response = await client
        .from('settings')
        .upsert(item.toJson())
        .select()
        .single();
    return SettingsItem.fromJson(response);
  }

  Future<void> deleteSettings(String key) async {
    await client.from('settings').delete().eq('key', key);
  }

  // ==================== DASHBOARD STATS ====================
  
  Future<Map<String, dynamic>> getDashboardStats() async {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final weekStart = todayStart.subtract(Duration(days: todayStart.weekday - 1));
    final monthStart = DateTime(now.year, now.month, 1);

    final todayIncome = await getTotalIncome(startDate: todayStart, endDate: now);
    final weekIncome = await getTotalIncome(startDate: weekStart, endDate: now);
    final monthIncome = await getTotalIncome(startDate: monthStart, endDate: now);
    
    final inventory = await getInventory();
    final lowStockItems = inventory.where((item) => item.isLowStock).toList();
    
    final activeBeanBags = await getBeanBags(activeOnly: true);
    final flaggedBeanBags = activeBeanBags.where((bag) => bag.flagged).toList();

    return {
      'todayIncome': todayIncome,
      'weekIncome': weekIncome,
      'monthIncome': monthIncome,
      'lowStockCount': lowStockItems.length,
      'lowStockItems': lowStockItems,
      'activeBeanBags': activeBeanBags,
      'flaggedBeanBags': flaggedBeanBags,
    };
  }
}
