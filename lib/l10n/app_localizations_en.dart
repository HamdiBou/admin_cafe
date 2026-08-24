// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Cafe Admin Pro';

  @override
  String get inventoryTab => 'Inventory';

  @override
  String get analyticsTab => 'Analytics';

  @override
  String get beanBagsTab => 'Bean Bags';

  @override
  String get settingsTab => 'Settings';

  @override
  String get notificationsPanel => 'Notifications';

  @override
  String get homeScreen => 'Home';

  @override
  String get loginScreen => 'Login';

  @override
  String get username => 'Username';

  @override
  String get password => 'Password';

  @override
  String get login => 'Login';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get configureStock => 'Configure Stock';

  @override
  String get editStockItem => 'Edit Stock Item';

  @override
  String get lowStockOnly => 'Low Stock Only';

  @override
  String get searchStockItems => 'Search stock items...';

  @override
  String get quantity => 'Quantity';

  @override
  String get minAlarmThresholdLimit => 'Min Alarm Threshold Limit';

  @override
  String get unit => 'Unit (e.g. kg, cups, bags)';

  @override
  String get adjustmentReason => 'Adjustment Reason (Audit Trail)';

  @override
  String get adjustmentReasonHint => 'e.g., physical count correction, waste';

  @override
  String get adjustmentReasonRequired => 'An adjustment reason is required for manual changes';

  @override
  String get inventoryConfigCreated => 'Inventory config created!';

  @override
  String stockAdjusted(Object reason) {
    return 'Stock adjusted: reason \"$reason\" logged successfully!';
  }

  @override
  String get deleteInventoryConfig => 'Delete Inventory Config';

  @override
  String get deleteInventoryConfigConfirm => 'Are you sure you want to delete this inventory level config?';

  @override
  String get noStockItemsMatched => 'No stock items matched filter criteria.';

  @override
  String get stockLevel => 'Stock Level:';

  @override
  String get threshold => 'Threshold:';

  @override
  String get lowStock => 'LOW STOCK';

  @override
  String get manualAdjustment => 'Manual Adjustment';

  @override
  String get updatingStockFor => 'Updating stock for:';

  @override
  String get linkedArticleProduct => 'Linked Article Product';

  @override
  String get product => 'Product';

  @override
  String get quantityRequired => 'Quantity is required';

  @override
  String get enterValidNumber => 'Enter a valid number';

  @override
  String get quantityMustBePositive => 'Quantity must be positive';

  @override
  String get thresholdRequired => 'Threshold is required';

  @override
  String get thresholdMustBePositive => 'Threshold must be positive';

  @override
  String get unitRequired => 'Unit is required';

  @override
  String get profitTrackingEnabled => 'Profit Tracking Enabled';

  @override
  String get profitTrackingExplanation => 'Articles now include a \"cost\" field, enabling true profit margin calculations as (price - cost) for sellable items and cost tracking for raw materials.';

  @override
  String get profitAndSales => 'Profit & Sales';

  @override
  String get stockMatrix => 'Stock Matrix';

  @override
  String get bestSellers => 'Best-Sellers';

  @override
  String get today => 'Today';

  @override
  String get thisWeek => 'This Week';

  @override
  String get thisMonth => 'This Month';

  @override
  String get custom => 'Custom';

  @override
  String get revenueFlowOverTime => 'Revenue Flow Over Time';

  @override
  String get byQuantitySold => 'By Quantity Sold';

  @override
  String get byRevenue => 'By Revenue';

  @override
  String get minimumThresholdLimit => 'Minimum Threshold Limit:';

  @override
  String get refillRequired => 'REFILL REQUIRED';

  @override
  String get healthy => 'HEALTHY';

  @override
  String get cafeAdminHub => 'Cafe Admin Hub';

  @override
  String get manageMonitorSupervise => 'Manage, monitor and supervise coffee shop activities';

  @override
  String get adminLogin => 'Admin Login';

  @override
  String get pinQuickLogin => 'PIN Quick Login';

  @override
  String get adminEmail => 'Admin Email';

  @override
  String get enterEmployeePin => 'Enter employee PIN';

  @override
  String get signIn => 'Sign In';

  @override
  String get demoSandboxNotice => 'For testing in sandbox, you can login with PIN (e.g. 1234 or mock)';

  @override
  String get pleaseEnterEmailPassword => 'Please enter email and password';

  @override
  String get pleaseEnterValidPin => 'Please enter a valid PIN';
}
