import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/supabase_service.dart';
import '../models/employee.dart';

class CafeNotification {
  final String id;
  final String title;
  final String message;
  final DateTime timestamp;
  bool isRead;

  CafeNotification({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.isRead = false,
  });
}

class NotificationsProvider with ChangeNotifier {
  final SupabaseService _supabaseService = SupabaseService();
  final List<CafeNotification> _notifications = [];
  bool _isListening = false;

  // Realtime subscription channels
  RealtimeChannel? _shiftsChannel;
  RealtimeChannel? _beanBagsChannel;
  RealtimeChannel? _inventoryChannel;

  List<CafeNotification> get notifications => _notifications;
  List<CafeNotification> get unreadNotifications => _notifications.where((n) => !n.isRead).toList();
  int get unreadCount => unreadNotifications.length;

  void startSubscriptions() {
    if (_isListening) return;
    _isListening = true;

    _subscribeToShifts();
    _subscribeToBeanBags();
    _subscribeToInventory();
  }

  void stopSubscriptions() {
    _shiftsChannel?.unsubscribe();
    _beanBagsChannel?.unsubscribe();
    _inventoryChannel?.unsubscribe();
    _isListening = false;
  }

  void addNotification({required String title, required String message}) {
    final notification = CafeNotification(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      message: message,
      timestamp: DateTime.now(),
    );
    _notifications.insert(0, notification);
    notifyListeners();
  }

  void markAllAsRead() {
    for (var notification in _notifications) {
      notification.isRead = true;
    }
    notifyListeners();
  }

  void clearAll() {
    _notifications.clear();
    notifyListeners();
  }

  // Helpers to fetch names for more descriptive notifications
  Future<String> _getEmployeeName(String? employeeId) async {
    if (employeeId == null) return "Unknown Employee";
    try {
      final res = await _supabaseService.client
          .from('employees')
          .select('name')
          .eq('id', employeeId)
          .maybeSingle();
      return res != null ? (res['name'] as String) : "Unknown Employee";
    } catch (_) {
      return "Employee";
    }
  }

  Future<String> _getArticleName(String? articleId) async {
    if (articleId == null) return "Unknown Item";
    try {
      final res = await _supabaseService.client
          .from('articles')
          .select('name')
          .eq('id', articleId)
          .maybeSingle();
      return res != null ? (res['name'] as String) : "Unknown Item";
    } catch (_) {
      return "Item";
    }
  }

  // ==================== SHIFTS REALTIME ====================
  void _subscribeToShifts() {
    _shiftsChannel = _supabaseService.client
        .channel('shifts_realtime_notifs')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'shifts',
          callback: (payload) async {
            final record = payload.newRecord;
            final empId = record['employee_id'] as String?;
            final empName = await _getEmployeeName(empId);
            addNotification(
              title: "Shift Opened 🔓",
              message: "Shift opened by $empName",
            );
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'shifts',
          callback: (payload) async {
            final oldRec = payload.oldRecord;
            final newRec = payload.newRecord;

            final oldClosed = oldRec['closed_at'];
            final newClosed = newRec['closed_at'];

            if (oldClosed == null && newClosed != null) {
              final empId = newRec['employee_id'] as String?;
              final empName = await _getEmployeeName(empId);
              final closingCash = newRec['closing_cash'] ?? 0;
              addNotification(
                title: "Shift Closed 🔒",
                message: "Shift closed by $empName, closing cash: \$$closingCash",
              );
            }
          },
        )
        .subscribe();
  }

  // ==================== BEAN BAGS REALTIME ====================
  void _subscribeToBeanBags() {
    _beanBagsChannel = _supabaseService.client
        .channel('bean_bags_realtime_notifs')
        .onPostgresChanges(
          event: PostgresChangeEvent.insert,
          schema: 'public',
          table: 'bean_bags',
          callback: (payload) async {
            final record = payload.newRecord;
            final empId = record['employee_id'] as String?;
            final empName = await _getEmployeeName(empId);
            addNotification(
              title: "Bean Bag Started ☕",
              message: "New bean bag started by $empName",
            );
          },
        )
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'bean_bags',
          callback: (payload) async {
            final oldRec = payload.oldRecord;
            final newRec = payload.newRecord;

            final oldFlagged = oldRec['flagged'] as bool? ?? false;
            final newFlagged = newRec['flagged'] as bool? ?? false;

            if (!oldFlagged && newFlagged) {
              final empId = newRec['employee_id'] as String?;
              final empName = await _getEmployeeName(empId);
              addNotification(
                title: "Bean Bag Flagged ⚠️",
                message: "Bean bag flagged — yield mismatch for operator $empName",
              );
            }
          },
        )
        .subscribe();
  }

  // ==================== INVENTORY REALTIME ====================
  void _subscribeToInventory() {
    _inventoryChannel = _supabaseService.client
        .channel('inventory_realtime_notifs')
        .onPostgresChanges(
          event: PostgresChangeEvent.update,
          schema: 'public',
          table: 'inventory',
          callback: (payload) async {
            final oldRec = payload.oldRecord;
            final newRec = payload.newRecord;

            final double oldQty = (oldRec['quantity'] as num?)?.toDouble() ?? 0.0;
            final double newQty = (newRec['quantity'] as num?)?.toDouble() ?? 0.0;
            final double threshold = (newRec['min_threshold'] as num?)?.toDouble() ?? 0.0;

            // Notify ONLY when crossing threshold downwards (old.quantity > min_threshold && new.quantity <= min_threshold)
            if (oldQty > threshold && newQty <= threshold) {
              final articleId = newRec['article_id'] as String?;
              final articleName = await _getArticleName(articleId);
              final unit = newRec['unit'] ?? 'units';
              addNotification(
                title: "Stock Low 🚨",
                message: "$articleName stock low: $newQty $unit remaining",
              );
            }
          },
        )
        .subscribe();
  }

  @override
  void dispose() {
    stopSubscriptions();
    super.dispose();
  }
}
