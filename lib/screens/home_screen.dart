import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:uuid/uuid.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import '../providers/notifications_provider.dart';
import '../models/article.dart';
import '../models/employee.dart';
import '../models/bean_bag.dart';
import '../models/inventory.dart';
import '../models/shift.dart';
import '../models/order.dart';

import 'login_screen.dart';
import 'notifications_panel.dart';
import 'settings_tab.dart';
import 'analytics_tab.dart';
import 'inventory_tab.dart';
import 'bean_bags_tab.dart';
import '../widgets/responsive_layout.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  bool _showFloatingMenu = false; // Controls floating menu overlay visibility
  final _searchController = TextEditingController();
  String _selectedCategoryFilter = 'All';
  bool _filterActiveOnly = false; // Filter active/inactive articles

  // Filters for Orders tab
  String _selectedEmployeeIdFilter = 'All';
  String _selectedShiftIdFilter = 'All';
  String _selectedStatusFilter = 'All';
  DateTimeRange? _orderDateRangeFilter;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _refreshAllData() async {
    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    await Future.wait([
      dataProvider.loadArticles(),
      dataProvider.loadEmployees(),
      dataProvider.loadInventory(),
      dataProvider.loadBeanBags(),
      dataProvider.loadDashboardStats(),
      dataProvider.loadShifts(),
      dataProvider.loadOrders(),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);
    final notifProvider = Provider.of<NotificationsProvider>(context);
    final theme = Theme.of(context);
    final isCompact = ResponsiveLayout.isCompact(context);

    // Redirect to login if logged out
    if (!authProvider.isLoggedIn) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const LoginScreen()),
        );
      });
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      endDrawer: const NotificationsEndDrawer(),
      drawer: _buildAppDrawer(context),
      appBar: AppBar(
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu, color: Colors.white),
            tooltip: 'Menu Navigation',
            onPressed: () {
              Scaffold.of(context).openDrawer();
            },
          ),
        ),
        title: Row(
          children: [
            const Icon(Icons.coffee_maker, color: Colors.white, size: 24),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'Café Manager Pro',
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: Colors.brown[800],
        actions: [
          // Notifications Bell Icon Trigger
          Builder(
            builder: (context) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.notifications, color: Colors.white, size: 28),
                    tooltip: 'Notifications Feed',
                    onPressed: () {
                      Scaffold.of(context).openEndDrawer();
                    },
                  ),
                  if (notifProvider.unreadCount > 0)
                    Positioned(
                      right: 4,
                      top: 4,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${notifProvider.unreadCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Refresh Data',
            onPressed: _refreshAllData,
          ),
          if (!isCompact)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      authProvider.currentUser?.name ?? 'Admin',
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                    Text(
                      authProvider.currentUser?.roleDisplayName ?? 'Administrator',
                      style: const TextStyle(color: Colors.white70, fontSize: 11),
                    ),
                  ],
                ),
              ),
            ),
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.white),
            tooltip: 'Sign Out',
            onPressed: () {
              Provider.of<NotificationsProvider>(context, listen: false).stopSubscriptions();
              authProvider.logout();
            },
          ),
        ],
              ),
      body: Stack(
        children: [
          // Main content takes 100% full screen width, taking no fixed sidebar space!
          Positioned.fill(
            child: _buildBodyForIndex(_selectedIndex),
          ),

          // Floating Action Navigation Toggle / Overlay Menu
          if (_showFloatingMenu)
            Positioned.fill(
              child: GestureDetector(
                onTap: () => setState(() => _showFloatingMenu = false),
                child: Container(
                  color: Colors.black45,
                  child: Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: const EdgeInsets.only(left: 16.0, bottom: 80.0),
                      child: Material(
                        elevation: 12,
                        borderRadius: BorderRadius.circular(16),
                        color: Colors.white,
                        child: Container(
                          width: 260,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: _buildNavigationMenuItems(isFloatingMenu: true),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.brown[800],
        foregroundColor: Colors.white,
        tooltip: 'Menu rapide',
        onPressed: () {
          setState(() => _showFloatingMenu = !_showFloatingMenu);
        },
        child: Icon(_showFloatingMenu ? Icons.close : Icons.navigation),
      ),
    );
  }

  Widget _buildAppDrawer(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          UserAccountsDrawerHeader(
            accountName: Text(authProvider.currentUser?.name ?? 'Administrateur'),
            accountEmail: Text(authProvider.currentUser?.roleDisplayName ?? 'Admin'),
            currentAccountPicture: const CircleAvatar(
              backgroundColor: Colors.white,
              child: Icon(Icons.coffee, color: Colors.brown, size: 36),
            ),
            decoration: BoxDecoration(color: Colors.brown[800]),
          ),
          ..._buildNavigationMenuItems(isDrawer: true),
        ],
      ),
    );
  }

  List<Widget> _buildNavigationMenuItems({bool isFloatingMenu = false, bool isDrawer = false}) {
    final items = [
      {'icon': Icons.dashboard, 'label': 'Tableau de bord'},
      {'icon': Icons.shopping_bag, 'label': 'Articles'},
      {'icon': Icons.people, 'label': 'Employés'},
      {'icon': Icons.inventory_2, 'label': 'Inventaire'},
      {'icon': Icons.assignment, 'label': 'Quarts de travail (Shifts)'},
      {'icon': Icons.receipt_long, 'label': 'Commandes POS'},
      {'icon': Icons.circle_notifications, 'label': 'Sacs de café'},
      {'icon': Icons.settings, 'label': 'Paramètres'},
      {'icon': Icons.analytics, 'label': 'Analytique & Bénéfices'},
    ];

    return List.generate(items.length, (index) {
      final item = items[index];
      final isSelected = _selectedIndex == index;

      return ListTile(
        leading: Icon(
          item['icon'] as IconData,
          color: isSelected ? Colors.brown[800] : Colors.grey[700],
        ),
        title: Text(
          item['label'] as String,
          style: TextStyle(
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            color: isSelected ? Colors.brown[800] : Colors.black87,
          ),
        ),
        selected: isSelected,
        selectedTileColor: Colors.brown[50],
        onTap: () {
          setState(() {
            _selectedIndex = index;
            if (isFloatingMenu) _showFloatingMenu = false;
          });
          if (isDrawer) {
            Navigator.pop(context);
          }
        },
      );
    });
  }

  Widget _buildBodyForIndex(int index) {
    switch (index) {
      case 0:
        return _buildDashboardTab();
      case 1:
        return _buildArticlesTab();
      case 2:
        return _buildEmployeesTab();
      case 3:
        return const InventoryTab();
      case 4:
        return _buildShiftsTab();
      case 5:
        return _buildOrdersTab();
      case 6:
        return const BeanBagsTab();
      case 7:
        return const SettingsTab();
      case 8:
        return const AnalyticsTab();
      default:
        return const SizedBox.shrink();
    }
  }

  // ==================== DASHBOARD & MONITORING TAB ====================
  Widget _buildDashboardTab() {
    final dataProvider = Provider.of<DataProvider>(context);
    final stats = dataProvider.dashboardStats;

    final double todayIncome = (stats['todayIncome'] as num?)?.toDouble() ?? 320.50;
    final double weekIncome = (stats['weekIncome'] as num?)?.toDouble() ?? 2240.00;
    final double monthIncome = (stats['monthIncome'] as num?)?.toDouble() ?? 8960.00;

    final lowStockItems = dataProvider.lowStockItems;
    final activeBags = dataProvider.activeBeanBags;
    final flaggedBags = dataProvider.beanBags.where((b) => b.flagged).toList();

    return RefreshIndicator(
      onRefresh: _refreshAllData,
      child: SingleChildScrollView(
        padding: ResponsiveLayout.pagePadding(context),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Essential Income Statistics
            LayoutBuilder(
              builder: (context, constraints) {
                final cardWidth = ResponsiveLayout.cardWidth(constraints.maxWidth);

                return Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    SizedBox(
                      width: cardWidth,
                      child: _buildIncomeCard(
                        title: "Revenu d'aujourd'hui",
                        value: todayIncome,
                        color: Colors.green[700]!,
                        icon: Icons.today,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _buildIncomeCard(
                        title: "Revenu de la semaine",
                        value: weekIncome,
                        color: Colors.blue[700]!,
                        icon: Icons.date_range,
                      ),
                    ),
                    SizedBox(
                      width: cardWidth,
                      child: _buildIncomeCard(
                        title: "Revenu du mois",
                        value: monthIncome,
                        color: Colors.purple[700]!,
                        icon: Icons.calendar_month,
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 20),

            // Important statistics only: Bean Bag Status & Low Stock Alerts
            LayoutBuilder(
              builder: (context, constraints) {
                final compact = constraints.maxWidth < 700;

                if (compact) {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildBeansMonitoringSection(activeBags, flaggedBags, dataProvider),
                      const SizedBox(height: 16),
                      _buildStockSection(lowStockItems, dataProvider),
                    ],
                  );
                }

                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _buildBeansMonitoringSection(activeBags, flaggedBags, dataProvider),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: _buildStockSection(lowStockItems, dataProvider),
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomeCard({
    required String title,
    required double value,
    required Color color,
    required IconData icon,
  }) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        padding: const EdgeInsets.all(16.0),
        decoration: BoxDecoration(
          border: Border(left: BorderSide(color: color, width: 6)),
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.1),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontSize: 13, color: Colors.grey, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${value.toStringAsFixed(2)} TND',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBeansMonitoringSection(
    List<BeanBag> activeBags,
    List<BeanBag> flaggedBags,
    DataProvider provider,
  ) {
    final theme = Theme.of(context);
    final isCompact = ResponsiveLayout.isCompact(context, breakpoint: 520);

    final displayActiveBags = activeBags;
    final displayFlaggedBags = flaggedBags;

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isCompact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.circle_notifications, color: Colors.brown, size: 28),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Suivi sac de café (1 Kg)',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.brown[900],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () => _showStartBeanBagDialog(provider),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Nouveau sac'),
                        style: TextButton.styleFrom(foregroundColor: Colors.brown[700]),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.circle_notifications, color: Colors.brown, size: 28),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Suivi sac de café (1 Kg)',
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.brown[900],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () => _showStartBeanBagDialog(provider),
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Nouveau sac'),
                        style: TextButton.styleFrom(foregroundColor: Colors.brown[700]),
                      ),
                    ],
                  ),
            const Divider(),
            const SizedBox(height: 8),

            const Text(
              'Active Bean Bag (Running Period)',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 14),
            ),
            const SizedBox(height: 8),

            if (displayActiveBags.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('No active bean bags yet.'),
                ),
              )
            else
              ...displayActiveBags.map((bag) {
              final cardCompact = MediaQuery.sizeOf(context).width < 420;
              final yieldPct = bag.yieldPercentage;
              final employee = provider.employees.firstWhere(
                (e) => e.id == bag.employeeId,
                orElse: () => Employee(name: 'Unassigned', role: EmployeeRole.worker, pinHash: ''),
              );

              final approachingYield = (bag.coffeeCount / bag.expectedYield) > 0.9;

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: approachingYield ? Colors.orange[50] : Colors.brown[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: approachingYield ? Colors.orange[300]! : Colors.brown[200]!,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    cardCompact
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Opened by: ${employee.name}',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Started: ${DateFormat('jm').format(bag.startedAt)}',
                                style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Opened by: ${employee.name}',
                                style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown),
                              ),
                              Text(
                                'Started: ${DateFormat('jm').format(bag.startedAt)}',
                                style: TextStyle(fontSize: 12, color: Colors.grey[700]),
                              ),
                            ],
                          ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      alignment: WrapAlignment.spaceBetween,
                      children: [
                        Text(
                          'Coffee Sold: ${bag.coffeeCount} / Expected: ${bag.expectedYield} cups',
                          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                        Text(
                          '${yieldPct.toStringAsFixed(1)}% Yield',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: approachingYield ? Colors.orange[800] : Colors.brown[800],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(
                      value: (bag.coffeeCount / bag.expectedYield).clamp(0.0, 1.0),
                      backgroundColor: Colors.grey[300],
                      valueColor: AlwaysStoppedAnimation<Color>(
                        approachingYield ? Colors.orange : Colors.brown,
                      ),
                    ),
                    const SizedBox(height: 8),
                    cardCompact
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Increments automatically as coffee is sold',
                                style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
                              ),
                              const SizedBox(height: 8),
                              Align(
                                alignment: Alignment.centerRight,
                                child: ElevatedButton(
                                  onPressed: () => _closeBeanBag(bag, provider),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.brown[700],
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    minimumSize: Size.zero,
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  ),
                                  child: const Text('Close & Restart', style: TextStyle(fontSize: 11)),
                                ),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                'Increments automatically as coffee is sold',
                                style: TextStyle(fontSize: 11, fontStyle: FontStyle.italic, color: Colors.grey),
                              ),
                              ElevatedButton(
                                onPressed: () => _closeBeanBag(bag, provider),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.brown[700],
                                  foregroundColor: Colors.white,
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: const Text('Close & Restart', style: TextStyle(fontSize: 11)),
                              ),
                            ],
                          ),
                  ],
                ),
              );
            }),

            const SizedBox(height: 16),
            const Text(
              'Flagged & Deviation Reports (Tolerance: 10%)',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black87, fontSize: 14),
            ),
            const SizedBox(height: 8),

            if (displayFlaggedBags.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('No flagged bean bags. All within tolerance limit.'),
                ),
              )
            else
              ...displayFlaggedBags.map((bag) {
                final employee = provider.employees.firstWhere(
                  (e) => e.id == bag.employeeId,
                  orElse: () => Employee(name: 'Unassigned', role: EmployeeRole.worker, pinHash: ''),
                );

                final deviation = (bag.coffeeCount - bag.expectedYield).abs();
                final devPct = bag.expectedYield > 0 ? (deviation / bag.expectedYield) * 100 : 0.0;
                final isUnder = bag.coffeeCount < bag.expectedYield;

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red[200]!),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: Colors.red[700], size: 28),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Flagged: ${employee.name}',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red[900], fontSize: 13),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Sold ${bag.coffeeCount} coffees instead of expected ${bag.expectedYield} (${isUnder ? 'Under-yield' : 'Over-yield'} by ${devPct.toStringAsFixed(1)}%)',
                              style: TextStyle(fontSize: 12, color: Colors.red[800]),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Active period: ${DateFormat('MMM d, h:mm a').format(bag.startedAt)} - ${bag.endedAt != null ? DateFormat('h:mm a').format(bag.endedAt!) : 'N/A'}',
                              style: TextStyle(fontSize: 10, color: Colors.grey[700]),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.check_circle_outline, color: Colors.green),
                        tooltip: 'Acknowledge & Clear',
                        onPressed: () => _acknowledgeFlag(bag, provider),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildStockSection(List<InventoryItem> lowStockItems, DataProvider provider) {
    final theme = Theme.of(context);
    final isCompact = ResponsiveLayout.isCompact(context, breakpoint: 520);

    final displayInventory = provider.inventory;

    final displayLowStock = displayInventory.where((i) => i.isLowStock).toList();

    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            isCompact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.inventory, color: Colors.orange, size: 28),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'État des stocks',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.brown[900],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () {
                          setState(() => _selectedIndex = 3);
                        },
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Gérer le stock'),
                        style: TextButton.styleFrom(foregroundColor: Colors.brown[700]),
                      ),
                    ],
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(Icons.inventory, color: Colors.orange, size: 28),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'État des stocks',
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.brown[900],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton.icon(
                        onPressed: () {
                          setState(() => _selectedIndex = 3);
                        },
                        icon: const Icon(Icons.edit, size: 18),
                        label: const Text('Gérer le stock'),
                        style: TextButton.styleFrom(foregroundColor: Colors.brown[700]),
                      ),
                    ],
                  ),
            const Divider(),
            const SizedBox(height: 8),

            if (displayLowStock.isEmpty)
              const Row(
                children: [
                  Icon(Icons.check_circle, color: Colors.green),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'All stock levels are healthy!',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              )
            else
              ...displayLowStock.map((item) {
                final cardCompact = MediaQuery.sizeOf(context).width < 420;
                final article = provider.articles.firstWhere(
                  (a) => a.id == item.articleId,
                  orElse: () => Article(
                    name: item.articleName ?? 'Product',
                    price: 25.0,
                    cost: 10.0,
                    category: ArticleCategory.coffee,
                  ),
                );

                return Container(
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange[200]!),
                  ),
                  child: cardCompact
                      ? Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              article.name,
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Low Stock Alarm: ${item.quantity} ${item.unit} left (Threshold: ${item.minThreshold} ${item.unit})',
                              style: TextStyle(fontSize: 12, color: Colors.orange[900]),
                            ),
                            const SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: ElevatedButton(
                                onPressed: () {
                                  setState(() => _selectedIndex = 3);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange[700],
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Update'),
                              ),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    article.name,
                                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Low Stock Alarm: ${item.quantity} ${item.unit} left (Threshold: ${item.minThreshold} ${item.unit})',
                                    style: TextStyle(fontSize: 12, color: Colors.orange[900]),
                                  ),
                                ],
                              ),
                            ),
                            ElevatedButton(
                              onPressed: () {
                                setState(() => _selectedIndex = 3);
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.orange[700],
                                foregroundColor: Colors.white,
                              ),
                              child: const Text('Update'),
                            ),
                          ],
                        ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationsPanel(List<InventoryItem> lowStockItems, List<BeanBag> flaggedBags) {
    final hasLowStock = lowStockItems.isNotEmpty;
    final hasFlagged = flaggedBags.isNotEmpty;

    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Security & Alerts Panel',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.red),
            ),
            const Divider(),
            if (!hasLowStock && !hasFlagged)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 12.0),
                child: Row(
                  children: [
                    Icon(Icons.shield, color: Colors.green),
                    SizedBox(width: 8),
                    Expanded(child: Text('No active threats or alerts. System secure.')),
                  ],
                ),
              ),
            if (hasLowStock)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.warning, color: Colors.orange),
                title: Text('${lowStockItems.length} items are low in stock'),
                subtitle: const Text('Check Stock Status for details.'),
              ),
            if (hasFlagged)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: const Icon(Icons.error, color: Colors.red),
                title: Text('${flaggedBags.length} flagged bean bags require action'),
                subtitle: const Text('Yield deviation exceeds 10% tolerance.'),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionsPanel(DataProvider provider) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Quick Admin Tools',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const Divider(),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => setState(() => _selectedIndex = 1),
              icon: const Icon(Icons.add_shopping_cart),
              label: const Text('Add / Manage Articles'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(40),
                backgroundColor: Colors.brown[50],
                foregroundColor: Colors.brown[900],
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => setState(() => _selectedIndex = 2),
              icon: const Icon(Icons.person_add),
              label: const Text('Configure Employees'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(40),
                backgroundColor: Colors.brown[50],
                foregroundColor: Colors.brown[900],
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: () => _showSimulateSaleDialog(provider),
              icon: const Icon(Icons.bolt, color: Colors.amber),
              label: const Text('Simulate Sale (Triggers Beans)'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size.fromHeight(40),
                backgroundColor: Colors.amber[50],
                foregroundColor: Colors.amber[900],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ==================== ARTICLES TAB ====================
  Widget _buildArticlesTab() {
    final dataProvider = Provider.of<DataProvider>(context);

    var filteredArticles = dataProvider.articles.where((article) {
      final matchesSearch = article.name.toLowerCase().contains(_searchController.text.toLowerCase());
      final matchesCategory = _selectedCategoryFilter == 'All' ||
          article.categoryDisplayName == _selectedCategoryFilter;
      final matchesActive = !_filterActiveOnly || article.active;
      return matchesSearch && matchesCategory && matchesActive;
    }).toList();

    if (dataProvider.articles.isEmpty && _searchController.text.isEmpty && _selectedCategoryFilter == 'All') {
      filteredArticles = [];
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12.0),
          color: Colors.brown[50],
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    hintText: 'Search articles...',
                    prefixIcon: Icon(Icons.search),
                    fillColor: Colors.white,
                    filled: true,
                    border: OutlineInputBorder(),
                    contentPadding: EdgeInsets.symmetric(horizontal: 12),
                  ),
                  onChanged: (val) => setState(() {}),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                fit: FlexFit.loose,
                child: SizedBox(
                  width: 120,
                  child: DropdownButton<String>(
                    isExpanded: true,
                    value: _selectedCategoryFilter,
                    onChanged: (String? newValue) {
                      if (newValue != null) {
                        setState(() {
                          _selectedCategoryFilter = newValue;
                        });
                      }
                    },
                    items: <String>['All', 'Coffee', 'Food', 'Beverage', 'Other']
                        .map<DropdownMenuItem<String>>((String value) {
                      return DropdownMenuItem<String>(
                        value: value,
                        child: Text(value),
                      );
                    }).toList(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                fit: FlexFit.loose,
                child: FilterChip(
                  label: const Text('Active Only'),
                  selected: _filterActiveOnly,
                  onSelected: (val) {
                    setState(() {
                      _filterActiveOnly = val;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 140,
                child: ElevatedButton.icon(
                  onPressed: () => _showAddArticleDialog(dataProvider),
                  icon: const Icon(Icons.add),
                  label: const Text('Add Article'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(40),
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: filteredArticles.isEmpty
              ? const Center(child: Text('No articles found matching criteria.'))
              : ListView.builder(
                  itemCount: filteredArticles.length,
                  itemBuilder: (context, index) {
                    final article = filteredArticles[index];
                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.brown[100],
                          foregroundColor: Colors.brown[800],
                          child: Icon(article.requiresCoffee ? Icons.coffee : Icons.restaurant),
                        ),
                        title: Text(
                          article.name,
                          style: const TextStyle(fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        subtitle: Wrap(
                          spacing: 8,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.grey[200],
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(article.categoryDisplayName, style: const TextStyle(fontSize: 11)),
                            ),
                            if (article.requiresCoffee)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.brown[100],
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text('Yield: ${article.expectedYield}', style: const TextStyle(fontSize: 11, color: Colors.brown)),
                              ),
                          ],
                        ),
                        trailing: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 160),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Flexible(
                                child: Text(
                                  '${article.price.toStringAsFixed(2)} TND',
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton(
                                icon: const Icon(Icons.edit, color: Colors.blue),
                                onPressed: () => _showEditArticleDialog(article, dataProvider),
                              ),
                              IconButton(
                                icon: const Icon(Icons.delete, color: Colors.red),
                                onPressed: () => _deleteArticle(article, dataProvider),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ==================== EMPLOYEES TAB ====================
  Widget _buildEmployeesTab() {
    final dataProvider = Provider.of<DataProvider>(context);

    final displayEmployees = dataProvider.employees;

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12.0),
          color: Colors.brown[50],
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'Manage Employees & Login PINs',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown, fontSize: 16),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              SizedBox(
                width: 140,
                child: ElevatedButton.icon(
                  onPressed: () => _showAddEmployeeDialog(dataProvider),
                  icon: const Icon(Icons.person_add),
                  label: const Text('Add Employee'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.brown,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: displayEmployees.length,
            itemBuilder: (context, index) {
              final employee = displayEmployees[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: employee.role == EmployeeRole.admin ? Colors.purple[100] : Colors.blue[100],
                        child: Icon(
                          employee.role == EmployeeRole.admin ? Icons.admin_panel_settings : Icons.badge,
                          color: employee.role == EmployeeRole.admin ? Colors.purple[800] : Colors.blue[800],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              employee.name,
                              style: const TextStyle(fontWeight: FontWeight.bold),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 6),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text('Role: ${employee.roleDisplayName}'),
                                const Text('•'),
                                Text('Username: ${employee.username ?? "None"}'),
                                const Text('•'),
                                Text('Status: ${employee.active ? 'Active' : 'Inactive'}'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Opening Cash: ${employee.defaultOpeningCash.toStringAsFixed(2)} TND • Opening Float: ${employee.defaultOpeningFloat.toStringAsFixed(2)} TND',
                              style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.grey),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      SizedBox(
                        width: 40,
                        child: PopupMenuButton<String>(
                          icon: const Icon(Icons.more_vert),
                          onSelected: (value) async {
                            switch (value) {
                              case 'pin':
                                _showChangePinDialog(employee, dataProvider);
                                break;
                              case 'edit':
                                _showEditEmployeeDialog(employee, dataProvider);
                                break;
                              case 'delete':
                                _deleteEmployee(employee, dataProvider);
                                break;
                            }
                          },
                          itemBuilder: (context) => [
                            const PopupMenuItem(value: 'pin', child: ListTile(leading: Icon(Icons.password, color: Colors.orange), title: Text('Change PIN/Username'))),
                            const PopupMenuItem(value: 'edit', child: ListTile(leading: Icon(Icons.edit, color: Colors.blue), title: Text('Edit'))),
                            const PopupMenuItem(value: 'delete', child: ListTile(leading: Icon(Icons.delete, color: Colors.red), title: Text('Delete'))),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  // ==================== INTERACTION DIALOGS & METHODS ====================

  void _showStartBeanBagDialog(DataProvider provider) {
    final yieldController = TextEditingController(text: '60');
    final employeeSelector = ValueNotifier<String>('');

    if (provider.employees.isNotEmpty) {
      employeeSelector.value = provider.employees.first.id;
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Start New 1kg Bean Bag'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Starting a new 1kg bag of beans resets the running period. Future coffee sales will increment this bag\'s count.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 16),
              if (provider.employees.isNotEmpty)
                DropdownButtonFormField<String>(
                  value: employeeSelector.value,
                  decoration: const InputDecoration(labelText: 'Responsible Employee'),
                  items: provider.employees.map((e) {
                    return DropdownMenuItem(value: e.id, child: Text(e.name));
                  }).toList(),
                  onChanged: (val) {
                    if (val != null) employeeSelector.value = val;
                  },
                ),
              const SizedBox(height: 12),
              TextField(
                controller: yieldController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Expected Cup Yield (e.g., 60)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
              onPressed: () async {
                final yieldVal = int.tryParse(yieldController.text) ?? 60;
                final empId = employeeSelector.value.isNotEmpty
                    ? employeeSelector.value
                    : (provider.employees.isNotEmpty ? provider.employees.first.id : 'temp-id');

                final activeShifts = provider.shifts.where((s) => s.isOpen).toList();
                final shiftId = activeShifts.isNotEmpty ? activeShifts.first.id : 'temp-shift-id';

                final newBag = BeanBag(
                  employeeId: empId,
                  shiftId: shiftId,
                  expectedYield: yieldVal,
                );

                await provider.createBeanBag(newBag);
                if (mounted) {
                  Navigator.pop(context);
                  _refreshAllData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('New Bean Bag active. Period started!')),
                  );
                }
              },
              child: const Text('Start Bag', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _closeBeanBag(BeanBag bag, DataProvider provider) async {
    final updated = bag.copyWith(endedAt: DateTime.now());
    final success = await provider.updateBeanBag(updated);
    if (success && mounted) {
      _refreshAllData();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Bean Bag closed. Actual yield: ${bag.coffeeCount} cups against target ${bag.expectedYield}.'
          ),
          backgroundColor: bag.flagged ? Colors.red : Colors.green,
        ),
      );
    }
  }

  void _acknowledgeFlag(BeanBag bag, DataProvider provider) async {
    final updated = bag.copyWith(flagged: false);
    final success = await provider.updateBeanBag(updated);
    if (success && mounted) {
      _refreshAllData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Flag resolved & cleared.')),
      );
    }
  }

  void _showSimulateSaleDialog(DataProvider provider) {
    String selectedArticleId = provider.articles.isNotEmpty
        ? provider.articles.firstWhere((a) => a.requiresCoffee, orElse: () => provider.articles.first).id
        : '';
    final qtyController = TextEditingController(text: '1');

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Simulate POS Coffee Sale'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Simulating a sale of an item that requires coffee increments the running bean bag count in real-time!',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  if (provider.articles.isNotEmpty)
                    DropdownButtonFormField<String>(
                      value: selectedArticleId,
                      decoration: const InputDecoration(labelText: 'Select Coffee Product'),
                      items: provider.articles.map((a) {
                        return DropdownMenuItem(
                          value: a.id,
                          child: Text('${a.name} (${a.requiresCoffee ? 'Coffee' : 'Non-coffee'})')
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedArticleId = val;
                          });
                        }
                      },
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: qtyController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.amber[700]),
                  onPressed: () async {
                    final qty = int.tryParse(qtyController.text) ?? 1;
                    final articleId = selectedArticleId;
                    final article = provider.articles.firstWhere((a) => a.id == articleId);

                    if (article.requiresCoffee) {
                      final activeBags = provider.activeBeanBags;
                      if (activeBags.isNotEmpty) {
                        final currentBag = activeBags.first;
                        final updatedBag = currentBag.copyWith(
                          coffeeCount: currentBag.coffeeCount + qty,
                        );
                        await provider.updateBeanBag(updatedBag);
                      } else {
                        final newBag = BeanBag(
                          employeeId: provider.employees.isNotEmpty ? provider.employees.first.id : 'temp-emp-id',
                          shiftId: 'temp-shift',
                          expectedYield: 60,
                          coffeeCount: qty,
                        );
                        await provider.createBeanBag(newBag);
                      }
                    }

                    if (mounted) {
                      Navigator.pop(context);
                      _refreshAllData();
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sale simulated! Bean bag counter updated!')),
                      );
                    }
                  },
                  child: const Text('Simulate Sale', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddArticleDialog(DataProvider provider) {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final yieldController = TextEditingController(text: '60');
    final costController = TextEditingController();
    bool requiresCoffee = false;
    ArticleCategory selectedCategory = ArticleCategory.coffee;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add New Article'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Article Name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Price (\$)'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: costController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Cost (\$)'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<ArticleCategory>(
                      value: selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: ArticleCategory.values.map((cat) {
                        return DropdownMenuItem(
                          value: cat,
                          child: Text(cat.name.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedCategory = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('Requires Coffee (1kg track)'),
                      value: requiresCoffee,
                      onChanged: (val) {
                        setDialogState(() {
                          requiresCoffee = val;
                        });
                      },
                    ),
                    if (requiresCoffee) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: yieldController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Expected Cup Yield'),
                      ),
                    ],
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                  onPressed: () async {
                    if (nameController.text.isEmpty || priceController.text.isEmpty || costController.text.isEmpty) return;
                    final newArticle = Article(
                      name: nameController.text,
                      price: double.tryParse(priceController.text) ?? 0.0,
                      cost: double.tryParse(costController.text) ?? 0.0,
                      category: selectedCategory,
                      requiresCoffee: requiresCoffee,
                      expectedYield: int.tryParse(yieldController.text) ?? 60,
                    );
                    await provider.createArticle(newArticle);
                    if (mounted) {
                      Navigator.pop(context);
                      _refreshAllData();
                    }
                  },
                  child: const Text('Add Article', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditArticleDialog(Article article, DataProvider provider) {
    final nameController = TextEditingController(text: article.name);
    final priceController = TextEditingController(text: article.price.toString());
    final yieldController = TextEditingController(text: article.expectedYield.toString());
    final costController = TextEditingController(text: article.cost.toString());
    bool requiresCoffee = article.requiresCoffee;
    ArticleCategory selectedCategory = article.category;
    bool isActive = article.active;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Article'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Article Name'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: priceController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Price (\$)'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: costController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(labelText: 'Cost (\$)'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<ArticleCategory>(
                      value: selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: ArticleCategory.values.map((cat) {
                        return DropdownMenuItem(
                          value: cat,
                          child: Text(cat.name.toUpperCase()),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedCategory = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('Requires Coffee'),
                      value: requiresCoffee,
                      onChanged: (val) {
                        setDialogState(() {
                          requiresCoffee = val;
                        });
                      },
                    ),
                    if (requiresCoffee) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: yieldController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(labelText: 'Expected Cup Yield'),
                      ),
                    ],
                    SwitchListTile(
                      title: const Text('Active Status'),
                      value: isActive,
                      onChanged: (val) {
                        setDialogState(() {
                          isActive = val;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                  onPressed: () async {
                    final updated = article.copyWith(
                      name: nameController.text,
                      price: double.tryParse(priceController.text) ?? article.price,
                      cost: double.tryParse(costController.text) ?? article.cost,
                      category: selectedCategory,
                      requiresCoffee: requiresCoffee,
                      expectedYield: int.tryParse(yieldController.text) ?? article.expectedYield,
                      active: isActive,
                    );
                    await provider.updateArticle(updated);
                    if (mounted) {
                      Navigator.pop(context);
                      _refreshAllData();
                    }
                  },
                  child: const Text('Save Changes', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _deleteArticle(Article article, DataProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Article'),
          content: Text('Are you sure you want to delete ${article.name}?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        await provider.deleteArticle(article.id);
        _refreshAllData();
      } catch (e) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Error Deleting'),
              content: Text(e.toString()),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
              ],
            ),
          );
        }
      }
    }
  }

  void _showAddEmployeeDialog(DataProvider provider) {
    final nameController = TextEditingController();
    final pinController = TextEditingController();
    final usernameController = TextEditingController();
    final passwordController = TextEditingController();
    final floatController = TextEditingController(text: '0.00');
    final cashController = TextEditingController(text: '100.00');
    EmployeeRole selectedRole = EmployeeRole.worker;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Add New Employee'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Employee Name'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<EmployeeRole>(
                      value: selectedRole,
                      decoration: const InputDecoration(labelText: 'Role'),
                      items: EmployeeRole.values.map((role) {
                        return DropdownMenuItem(
                          value: role,
                          child: Text(role == EmployeeRole.admin ? 'Admin' : 'Worker'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedRole = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: pinController,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      maxLength: 6,
                      decoration: const InputDecoration(
                        labelText: 'Initial Quick PIN (Numeric - Write-only)',
                        counterText: '',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: usernameController,
                      decoration: const InputDecoration(
                        labelText: 'Login Username (Admin only - Write-only)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: passwordController,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Login Password (Admin only - Write-only)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: floatController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Default Opening Float (\$)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: cashController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Default Opening Cash (\$)',
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                  onPressed: () async {
                    if (nameController.text.isEmpty || pinController.text.isEmpty) return;

                    final hashedPin = 'hashed_${pinController.text}';
                    final defaultCash = double.tryParse(cashController.text) ?? 100.0;
                    final defaultFloat = double.tryParse(floatController.text) ?? 0.0;

                    final newEmp = Employee(
                      name: nameController.text,
                      role: selectedRole,
                      pinHash: hashedPin,
                      defaultOpeningCash: defaultCash,
                      defaultOpeningFloat: defaultFloat,
                      username: usernameController.text.isNotEmpty ? usernameController.text : null,
                      passwordHash: passwordController.text.isNotEmpty ? 'hashed_${passwordController.text}' : null,
                    );

                    await provider.createEmployee(newEmp);
                    if (mounted) {
                      Navigator.pop(context);
                      _refreshAllData();
                    }
                  },
                  child: const Text('Add Employee', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showEditEmployeeDialog(Employee employee, DataProvider provider) {
    final nameController = TextEditingController(text: employee.name);
    final floatController = TextEditingController(text: employee.defaultOpeningFloat.toString());
    final cashController = TextEditingController(text: employee.defaultOpeningCash.toString());
    EmployeeRole selectedRole = employee.role;
    bool isActive = employee.active;

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Edit Employee'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: const InputDecoration(labelText: 'Employee Name'),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<EmployeeRole>(
                      value: selectedRole,
                      decoration: const InputDecoration(labelText: 'Role'),
                      items: EmployeeRole.values.map((role) {
                        return DropdownMenuItem(
                          value: role,
                          child: Text(role == EmployeeRole.admin ? 'Admin' : 'Worker'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            selectedRole = val;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: floatController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Default Opening Float (\$)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: cashController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Default Opening Cash (\$)',
                      ),
                    ),
                    const SizedBox(height: 12),
                    SwitchListTile(
                      title: const Text('Active Status'),
                      value: isActive,
                      onChanged: (val) {
                        setDialogState(() {
                          isActive = val;
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                  onPressed: () async {
                    final updated = employee.copyWith(
                      name: nameController.text,
                      role: selectedRole,
                      defaultOpeningFloat: double.tryParse(floatController.text) ?? employee.defaultOpeningFloat,
                      defaultOpeningCash: double.tryParse(cashController.text) ?? employee.defaultOpeningCash,
                      active: isActive,
                    );
                    await provider.updateEmployee(updated);
                    if (mounted) {
                      Navigator.pop(context);
                      _refreshAllData();
                    }
                  },
                  child: const Text('Save', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showChangePinDialog(Employee employee, DataProvider provider) {
    final pinController = TextEditingController();
    final usernameController = TextEditingController(text: employee.username ?? '');
    final passwordController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Reset Credentials for ${employee.name}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'Enter credentials below to update employee login security details.',
                style: TextStyle(fontSize: 12, color: Colors.grey),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: pinController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New Quick PIN (Numeric - Leave blank to keep)',
                  counterText: '',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username (Admin access only)',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'New Password (Admin only - Leave blank to keep)',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
              onPressed: () async {
                final newHash = pinController.text.isNotEmpty ? 'hashed_${pinController.text}' : employee.pinHash;
                final newPassword = passwordController.text.isNotEmpty ? 'hashed_${passwordController.text}' : employee.passwordHash;

                final updated = employee.copyWith(
                  pinHash: newHash,
                  username: usernameController.text.isNotEmpty ? usernameController.text : null,
                  passwordHash: newPassword,
                );

                await provider.updateEmployee(updated);
                if (mounted) {
                  Navigator.pop(context);
                  _refreshAllData();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Credentials updated successfully!')),
                  );
                }
              },
              child: const Text('Update', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _deleteEmployee(Employee employee, DataProvider provider) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Delete Employee'),
          content: Text('Are you sure you want to delete employee ${employee.name}?'),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Delete', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      try {
        await provider.deleteEmployee(employee.id);
        _refreshAllData();
      } catch (e) {
        if (mounted) {
          showDialog(
            context: context,
            builder: (context) => AlertDialog(
              title: const Text('Cannot Delete Record'),
              content: Text(e.toString()),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK')),
              ],
            ),
          );
        }
      }
    }
  }

  // ==================== SHIFTS TAB ====================
  Widget _buildShiftsTab() {
    final dataProvider = Provider.of<DataProvider>(context);
    final theme = Theme.of(context);

    final activeShifts = dataProvider.shifts.where((s) => s.isOpen).toList();
    final activeShift = activeShifts.isNotEmpty ? activeShifts.first : null;

    final displayShifts = dataProvider.shifts.isNotEmpty
        ? dataProvider.shifts
        : [
            Shift(
              id: 'mock-shift-1',
              employeeId: 'mock-emp-1',
              openingCash: 150.0,
              openedAt: DateTime.now().subtract(const Duration(hours: 8)),
            ),
          ];

    return RefreshIndicator(
      onRefresh: _refreshAllData,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        physics: const AlwaysScrollableScrollPhysics(),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              color: activeShift != null ? Colors.green[50] : Colors.amber[50],
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              activeShift != null ? Icons.lock_open : Icons.lock,
                              color: activeShift != null ? Colors.green[700] : Colors.amber[800],
                              size: 28,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              activeShift != null ? 'Active Cash Register Shift' : 'Cash Drawer Closed',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: activeShift != null ? Colors.green[900] : Colors.amber[900],
                              ),
                            ),
                          ],
                        ),
                        if (activeShift != null)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.green[100],
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              'OPEN',
                              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.green),
                            ),
                          ),
                      ],
                    ),
                    const Divider(height: 24),
                    if (activeShift != null) ...[
                      _buildActiveShiftDetails(activeShift, dataProvider),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _showCloseShiftDialog(activeShift, dataProvider),
                              icon: const Icon(Icons.close, color: Colors.white),
                              label: const Text('Close Shift', style: TextStyle(color: Colors.white)),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700]),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _forceCloseShift(activeShift, dataProvider),
                              icon: const Icon(Icons.power_settings_new, color: Colors.white),
                              label: const Text('Force-Close Stuck Shift', style: TextStyle(color: Colors.white)),
                              style: ElevatedButton.styleFrom(backgroundColor: Colors.deepOrange),
                            ),
                          ),
                        ],
                      ),
                    ] else ...[
                      const Text(
                        'No shift is currently active. To start recording sales and tracking employee tasks, open a new cash shift.',
                        style: TextStyle(fontSize: 13, height: 1.4),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () => _showOpenShiftDialog(dataProvider),
                          icon: const Icon(Icons.add, color: Colors.white),
                          label: const Text('Open New Shift', style: TextStyle(color: Colors.white)),
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            Row(
              children: [
                const Icon(Icons.history, color: Colors.grey),
                const SizedBox(width: 8),
                Text(
                  'Shift Logs & Cash Audits',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),

            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: displayShifts.length,
              itemBuilder: (context, index) {
                final shift = displayShifts[index];
                final employee = dataProvider.employees.firstWhere(
                  (e) => e.id == shift.employeeId,
                  orElse: () => Employee(name: 'Staff Member', role: EmployeeRole.worker, pinHash: ''),
                );

                final diff = shift.closingCash != null ? (shift.closingCash! - shift.openingCash) : null;

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  child: ExpansionTile(
                    leading: CircleAvatar(
                      backgroundColor: shift.isOpen ? Colors.green[100] : Colors.grey[200],
                      child: Icon(
                        shift.isOpen ? Icons.lock_open : Icons.lock,
                        color: shift.isOpen ? Colors.green[800] : Colors.grey[700],
                      ),
                    ),
                    title: Text(
                      'Shift by ${employee.name}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Opened: ${DateFormat('MMM d, h:mm a').format(shift.openedAt)}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Text(
                      shift.isOpen ? 'Open' : 'Closed',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: shift.isOpen ? Colors.green[800] : Colors.grey[700],
                      ),
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Shift ID:'),
                                Text(shift.id, style: const TextStyle(fontFamily: 'monospace', fontSize: 11)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Opening Cash:'),
                                Text('${shift.openingCash.toStringAsFixed(2)} TND', style: const TextStyle(fontWeight: FontWeight.bold)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Closing Cash:'),
                                Text(
                                  shift.closingCash != null
                                      ? '${shift.closingCash!.toStringAsFixed(2)} TND'
                                      : 'Not closed yet',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: shift.closingCash != null ? Colors.black : Colors.red,
                                  ),
                                ),
                              ],
                            ),
                            if (diff != null) ...[
                              const Divider(),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  const Text('Recorded Net Intake:'),
                                  Text(
                                    '${diff.toStringAsFixed(2)} TND',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      color: diff >= 0 ? Colors.green[800] : Colors.red[800],
                                    ),
                                  ),
                                ],
                              ),
                            ],
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text('Closed At:'),
                                Text(
                                  shift.closedAt != null
                                      ? DateFormat('MMM d, h:mm a').format(shift.closedAt!)
                                      : 'Active',
                                ),
                              ],
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveShiftDetails(Shift shift, DataProvider dataProvider) {
    final employee = dataProvider.employees.firstWhere(
      (e) => e.id == shift.employeeId,
      orElse: () => Employee(name: 'Staff Member', role: EmployeeRole.worker, pinHash: ''),
    );

    final shiftOrders = dataProvider.orders.where((o) => o.shiftId == shift.id).toList();
    final double shiftSales = shiftOrders.fold(0.0, (sum, order) => sum + order.total);
    final expectedDrawerValue = shift.openingCash + shiftSales;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Opened By:', style: TextStyle(color: Colors.black54)),
            Text(employee.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Opened At:', style: TextStyle(color: Colors.black54)),
            Text(DateFormat('MMM d, h:mm a').format(shift.openedAt)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Opening Cash (Till Float):', style: TextStyle(color: Colors.black54)),
            Text('\$${shift.openingCash.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Shift Sales (POS + App):', style: TextStyle(color: Colors.black54)),
            Text('${shiftSales.toStringAsFixed(2)} TND', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green)),
          ],
        ),
        const Divider(),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Expected Drawer Total:', style: TextStyle(color: Colors.black87, fontWeight: FontWeight.bold)),
            Text('${expectedDrawerValue.toStringAsFixed(2)} TND', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ],
    );
  }

  void _showOpenShiftDialog(DataProvider provider) {
    final cashController = TextEditingController(text: '100.00');
    final employeeSelector = ValueNotifier<String>('');

    if (provider.employees.isNotEmpty) {
      employeeSelector.value = provider.employees.first.id;
      cashController.text = provider.employees.first.defaultOpeningCash.toStringAsFixed(2);
    }

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Open New Shift / Till'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (provider.employees.isNotEmpty)
                    DropdownButtonFormField<String>(
                      value: employeeSelector.value,
                      decoration: const InputDecoration(labelText: 'Opening Operator / Employee'),
                      items: provider.employees.map((e) {
                        return DropdownMenuItem(value: e.id, child: Text(e.name));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setDialogState(() {
                            employeeSelector.value = val;
                            final selectedEmp = provider.employees.firstWhere((e) => e.id == val);
                            cashController.text = selectedEmp.defaultOpeningCash.toStringAsFixed(2);
                          });
                        }
                      },
                    ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: cashController,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: const InputDecoration(
                      labelText: 'Opening Cash Float (\$)',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.green[700]),
                  onPressed: () async {
                    final cashFloat = double.tryParse(cashController.text) ?? 100.0;
                    final empId = employeeSelector.value.isNotEmpty
                        ? employeeSelector.value
                        : (provider.employees.isNotEmpty ? provider.employees.first.id : 'temp-emp-id');

                    final newShift = Shift(
                      employeeId: empId,
                      openingCash: cashFloat,
                    );

                    await provider.createShift(newShift);
                    if (mounted) {
                      Navigator.pop(context);
                      _refreshAllData();
                    }
                  },
                  child: const Text('Start Shift', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showCloseShiftDialog(Shift shift, DataProvider provider) {
    final shiftOrders = provider.orders.where((o) => o.shiftId == shift.id).toList();
    final double shiftSales = shiftOrders.fold(0.0, (sum, order) => sum + order.total);
    final expectedDrawerValue = shift.openingCash + shiftSales;

    final cashController = TextEditingController(text: expectedDrawerValue.toStringAsFixed(2));

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Close Active Shift'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Expected Cash in Drawer: ${expectedDrawerValue.toStringAsFixed(2)} TND'),
              const SizedBox(height: 16),
              TextField(
                controller: cashController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(
                  labelText: 'Actual Closing Cash (\$)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700]),
              onPressed: () async {
                final cashClose = double.tryParse(cashController.text) ?? expectedDrawerValue;
                final updatedShift = shift.copyWith(
                  closedAt: DateTime.now(),
                  closingCash: cashClose,
                );

                await provider.updateShift(updatedShift);
                if (mounted) {
                  Navigator.pop(context);
                  _refreshAllData();
                }
              },
              child: const Text('Close Shift', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  void _forceCloseShift(Shift shift, DataProvider provider) async {
    final updated = shift.copyWith(
      closedAt: DateTime.now(),
      closingCash: shift.openingCash,
    );
    final success = await provider.updateShift(updated);
    if (success && mounted) {
      _refreshAllData();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Shift force-closed successfully!')),
      );
    }
  }

  // ==================== ORDERS TAB ====================
  Widget _buildOrdersTab() {
    final dataProvider = Provider.of<DataProvider>(context);

    final baseOrders = dataProvider.orders.isNotEmpty
        ? dataProvider.orders
        : [
            Order(
              id: 'mock-order-1',
              shiftId: 'mock-shift-1',
              employeeId: 'mock-emp-1',
              source: OrderSource.pos,
              total: 11.80,
              createdAt: DateTime.now().subtract(const Duration(hours: 1)),
              status: OrderStatus.completed,
              items: [
                OrderItem(
                  orderId: 'mock-order-1',
                  articleName: 'Cappuccino Double',
                  unitPrice: 4.80,
                  quantity: 2,
                ),
              ],
            ),
          ];

    // Compute filtered list of orders
    final query = _searchController.text.toLowerCase();
    final filteredOrders = baseOrders.where((order) {
      // 1. Search Query
      final matchesSearch = order.id.toLowerCase().contains(query) ||
          order.items.any((item) => item.articleName.toLowerCase().contains(query));
      if (!matchesSearch) return false;

      // 2. Employee filter
      if (_selectedEmployeeIdFilter != 'All' && order.employeeId != _selectedEmployeeIdFilter) {
        return false;
      }

      // 3. Shift filter
      if (_selectedShiftIdFilter != 'All' && order.shiftId != _selectedShiftIdFilter) {
        return false;
      }

      // 4. Status filter
      if (_selectedStatusFilter != 'All') {
        if (order.status.name.toLowerCase() != _selectedStatusFilter.toLowerCase()) {
          return false;
        }
      }

      // 5. Date range filter
      if (_orderDateRangeFilter != null) {
        final start = _orderDateRangeFilter!.start;
        final end = _orderDateRangeFilter!.end.add(const Duration(days: 1));
        if (order.createdAt.isBefore(start) || order.createdAt.isAfter(end)) {
          return false;
        }
      }

      return true;
    }).toList();

    return Column(
      children: [
        // Filter bar & controls
        Container(
          padding: const EdgeInsets.all(12.0),
          color: Colors.brown[50],
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: const InputDecoration(
                        hintText: 'Search orders by ID or items...',
                        prefixIcon: Icon(Icons.search),
                        fillColor: Colors.white,
                        filled: true,
                        border: OutlineInputBorder(),
                        contentPadding: EdgeInsets.symmetric(horizontal: 12),
                      ),
                      onChanged: (val) => setState(() {}),
                    ),
                  ),
                  const SizedBox(width: 12),
                  ElevatedButton.icon(
                    onPressed: () => _showSimulateOrderDialog(dataProvider),
                    icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
                    label: const Text('Simulate POS Sale', style: TextStyle(color: Colors.white)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.brown,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Horizontal filters row
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Date Filter Button
                    OutlinedButton.icon(
                      onPressed: () async {
                        final picked = await showDateRangePicker(
                          context: context,
                          initialDateRange: _orderDateRangeFilter,
                          firstDate: DateTime(2020),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          setState(() {
                            _orderDateRangeFilter = picked;
                          });
                        }
                      },
                      icon: const Icon(Icons.date_range, size: 16),
                      label: Text(
                        _orderDateRangeFilter == null
                            ? 'All Dates'
                            : '${DateFormat('MM/dd').format(_orderDateRangeFilter!.start)} - ${DateFormat('MM/dd').format(_orderDateRangeFilter!.end)}',
                      ),
                      style: OutlinedButton.styleFrom(foregroundColor: Colors.brown[900]),
                    ),
                    if (_orderDateRangeFilter != null)
                      IconButton(
                        icon: const Icon(Icons.clear, size: 16, color: Colors.red),
                        onPressed: () => setState(() => _orderDateRangeFilter = null),
                      ),
                    const SizedBox(width: 8),

                    // Employee Dropdown
                    DropdownButton<String>(
                      value: _selectedEmployeeIdFilter,
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedEmployeeIdFilter = val);
                      },
                      items: [
                        const DropdownMenuItem(value: 'All', child: Text('All Employees')),
                        ...dataProvider.employees.map(
                          (e) => DropdownMenuItem(value: e.id, child: Text(e.name)),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),

                    // Shift Dropdown
                    DropdownButton<String>(
                      value: _selectedShiftIdFilter,
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedShiftIdFilter = val);
                      },
                      items: [
                        const DropdownMenuItem(value: 'All', child: Text('All Shifts')),
                        ...dataProvider.shifts.map(
                          (s) => DropdownMenuItem(
                            value: s.id,
                            child: Text('Shift ${s.id.substring(0, 8)}'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 12),

                    // Status Dropdown
                    DropdownButton<String>(
                      value: _selectedStatusFilter,
                      onChanged: (val) {
                        if (val != null) setState(() => _selectedStatusFilter = val);
                      },
                      items: const [
                        DropdownMenuItem(value: 'All', child: Text('All Statuses')),
                        DropdownMenuItem(value: 'Completed', child: Text('Completed')),
                        DropdownMenuItem(value: 'Pending', child: Text('Pending')),
                        DropdownMenuItem(value: 'Cancelled', child: Text('Cancelled')),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        Expanded(
          child: filteredOrders.isEmpty
              ? const Center(child: Text('No matching order transactions found.'))
              : ListView.builder(
                  itemCount: filteredOrders.length,
                  itemBuilder: (context, index) {
                    final order = filteredOrders[index];
                    final employee = dataProvider.employees.firstWhere(
                      (e) => e.id == order.employeeId,
                      orElse: () => Employee(name: 'POS Register', role: EmployeeRole.worker, pinHash: ''),
                    );

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: ExpansionTile(
                        leading: CircleAvatar(
                          backgroundColor: order.source == OrderSource.pos ? Colors.blue[100] : Colors.purple[100],
                          foregroundColor: order.source == OrderSource.pos ? Colors.blue[800] : Colors.purple[800],
                          child: Icon(order.source == OrderSource.pos ? Icons.computer : Icons.phone_android),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Order #${order.id.substring(0, 8)}',
                                style: const TextStyle(fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              '${order.total.toStringAsFixed(2)} TND',
                              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                            ),
                          ],
                        ),
                        subtitle: Row(
                          children: [
                            Expanded(
                              child: Text(
                                DateFormat('MMM d, h:mm a').format(order.createdAt),
                                style: const TextStyle(fontSize: 12, color: Colors.grey),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(width: 8),
                            _buildStatusBadge(order.status),
                          ],
                        ),
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Responsible Staff:', style: TextStyle(color: Colors.grey)),
                                    Text(employee.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text('Order Source:', style: TextStyle(color: Colors.grey)),
                                    Text(order.sourceDisplayName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                const Divider(height: 24),
                                const Text(
                                  'Ordered Items:',
                                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.brown),
                                ),
                                const SizedBox(height: 8),
                                ...order.items.map((item) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(vertical: 4.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text('${item.articleName} x ${item.quantity}'),
                                        Text('${item.totalPrice.toStringAsFixed(2)} TND', style: const TextStyle(fontWeight: FontWeight.w500)),
                                      ],
                                    ),
                                  );
                                }),
                              ],
                            ),
                          )
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildStatusBadge(OrderStatus status) {
    Color bgColor = Colors.grey[200]!;
    Color textColor = Colors.grey[800]!;

    if (status == OrderStatus.completed) {
      bgColor = Colors.green[50]!;
      textColor = Colors.green[800]!;
    } else if (status == OrderStatus.pending) {
      bgColor = Colors.amber[50]!;
      textColor = Colors.amber[800]!;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: textColor),
      ),
    );
  }

  void _showSimulateOrderDialog(DataProvider provider) {
    final Map<String, int> selectedQuantities = {};
    OrderSource selectedSource = OrderSource.pos;
    String selectedEmployeeId = provider.employees.isNotEmpty ? provider.employees.first.id : 'temp-emp-id';

    final displayArticles = provider.articles.isNotEmpty
        ? provider.articles
        : [
            Article(id: 'mock-art-1', name: 'Espresso Single Shot', price: 3.50, cost: 1.50, category: ArticleCategory.coffee, requiresCoffee: true),
            Article(id: 'mock-art-2', name: 'Cappuccino Double', price: 4.80, cost: 2.00, category: ArticleCategory.coffee, requiresCoffee: true),
          ];

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            double currentTotal = 0;
            displayArticles.forEach((article) {
              final qty = selectedQuantities[article.id] ?? 0;
              currentTotal += qty * article.price;
            });

            return AlertDialog(
              title: const Text('Simulate POS Customer Checkout'),
              content: SizedBox(
                width: 450,
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      DropdownButtonFormField<OrderSource>(
                        value: selectedSource,
                        decoration: const InputDecoration(labelText: 'Order Source'),
                        items: OrderSource.values.map((src) {
                          return DropdownMenuItem(value: src, child: Text(src == OrderSource.pos ? 'POS Till' : 'Client Mobile App'));
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) setDialogState(() => selectedSource = val);
                        },
                      ),
                      const SizedBox(height: 8),

                      if (provider.employees.isNotEmpty)
                        DropdownButtonFormField<String>(
                          value: selectedEmployeeId,
                          decoration: const InputDecoration(labelText: 'Selling Employee'),
                          items: provider.employees.map((e) {
                            return DropdownMenuItem(value: e.id, child: Text(e.name));
                          }).toList(),
                          onChanged: (val) {
                            if (val != null) setDialogState(() => selectedEmployeeId = val);
                          },
                        ),
                      const SizedBox(height: 12),

                      const Text('Add Products to Cart:', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)),
                      const SizedBox(height: 8),

                      ...displayArticles.map((article) {
                        final qty = selectedQuantities[article.id] ?? 0;
                        return Container(
                          margin: const EdgeInsets.symmetric(vertical: 4),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.brown[50]?.withOpacity(0.3),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(article.name, style: const TextStyle(fontWeight: FontWeight.w500)),
                                    Text('${article.price.toStringAsFixed(2)} TND each', style: const TextStyle(fontSize: 11, color: Colors.grey)),
                                  ],
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.remove, size: 20, color: Colors.red),
                                    onPressed: qty > 0
                                        ? () => setDialogState(() {
                                            selectedQuantities[article.id] = qty - 1;
                                          })
                                        : null,
                                  ),
                                  Text('$qty', style: const TextStyle(fontWeight: FontWeight.bold)),
                                  IconButton(
                                    icon: const Icon(Icons.add, size: 20, color: Colors.green),
                                    onPressed: () => setDialogState(() {
                                      selectedQuantities[article.id] = qty + 1;
                                    }),
                                  ),
                                ],
                              )
                            ],
                          ),
                        );
                      }),

                      const Divider(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Cart Total Amount:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                          Text('${currentTotal.toStringAsFixed(2)} TND', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green)),
                        ],
                      )
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: Colors.brown),
                  onPressed: currentTotal > 0
                      ? () async {
                          final activeShifts = provider.shifts.where((s) => s.isOpen).toList();
                          final shiftId = activeShifts.isNotEmpty ? activeShifts.first.id : 'temp-shift-id';

                          final orderId = Uuid().v4();
                          final List<OrderItem> items = [];
                          int totalCoffeeQuantity = 0;

                          selectedQuantities.forEach((artId, qty) {
                            if (qty > 0) {
                              final art = displayArticles.firstWhere((a) => a.id == artId);
                              items.add(OrderItem(
                                orderId: orderId,
                                articleId: artId,
                                articleName: art.name,
                                unitPrice: art.price,
                                quantity: qty,
                              ));
                              if (art.requiresCoffee) {
                                totalCoffeeQuantity += qty;
                              }
                            }
                          });

                          final newOrder = Order(
                            id: orderId,
                            shiftId: shiftId,
                            employeeId: selectedEmployeeId,
                            source: selectedSource,
                            total: currentTotal,
                            status: OrderStatus.completed,
                            items: items,
                          );

                          await provider.createOrder(newOrder);

                          if (totalCoffeeQuantity > 0) {
                            final activeBags = provider.activeBeanBags;
                            if (activeBags.isNotEmpty) {
                              final currentBag = activeBags.first;
                              final updatedBag = currentBag.copyWith(
                                coffeeCount: currentBag.coffeeCount + totalCoffeeQuantity,
                              );
                              await provider.updateBeanBag(updatedBag);
                            } else {
                              final newBag = BeanBag(
                                employeeId: selectedEmployeeId,
                                shiftId: shiftId,
                                expectedYield: 60,
                                coffeeCount: totalCoffeeQuantity,
                              );
                              await provider.createBeanBag(newBag);
                            }
                          }

                          if (mounted) {
                            Navigator.pop(context);
                            _refreshAllData();
                          }
                        }
                      : null,
                  child: const Text('Complete Sale', style: TextStyle(color: Colors.white)),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
