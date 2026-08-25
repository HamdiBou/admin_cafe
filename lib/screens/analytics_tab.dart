import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import '../providers/data_provider.dart';
import '../models/inventory.dart';
import '../models/article.dart';
import '../widgets/responsive_layout.dart';
import '../l10n/app_localizations.dart';

class AnalyticsTab extends StatefulWidget {
  const AnalyticsTab({super.key});

  @override
  State<AnalyticsTab> createState() => _AnalyticsTabState();
}

class _AnalyticsTabState extends State<AnalyticsTab> with SingleTickerProviderStateMixin {
  late TabController _subTabController;
  DateTimeRange _selectedDateRange = DateTimeRange(
    start: DateTime.now().subtract(const Duration(days: 7)),
    end: DateTime.now(),
  );
  String _presetRange = '';
  String _granularity = 'Day';
  bool _sortByQty = true;

  @override
  void initState() {
    super.initState();
    _subTabController = TabController(length: 3, vsync: this);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_presetRange.isEmpty) {
      _presetRange = AppLocalizations.of(context)!.thisWeek;
      _applyPreset(_presetRange);
    }
  }

  @override
  void dispose() {
    _subTabController.dispose();
    super.dispose();
  }

  void _applyPreset(String preset) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    setState(() {
      _presetRange = preset;
      if (preset == AppLocalizations.of(context)!.today) {
        _selectedDateRange = DateTimeRange(start: todayStart, end: now);
        _granularity = 'Day';
      } else if (preset == AppLocalizations.of(context)!.thisWeek) {
        final startOfWeek = todayStart.subtract(Duration(days: todayStart.weekday - 1));
        _selectedDateRange = DateTimeRange(start: startOfWeek, end: now);
        _granularity = 'Day';
      } else if (preset == AppLocalizations.of(context)!.thisMonth) {
        final startOfMonth = DateTime(now.year, now.month, 1);
        _selectedDateRange = DateTimeRange(start: startOfMonth, end: now);
        _granularity = 'Day';
      }
    });
  }

  Future<void> _selectCustomDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _selectedDateRange,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _selectedDateRange = picked;
        _presetRange = 'Custom';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isCompact = ResponsiveLayout.isCompact(context, breakpoint: 900);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          color: Colors.brown[50],
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TabBar(
                      controller: _subTabController,
                      isScrollable: true,
                      labelColor: Colors.brown[900],
                      indicatorColor: Colors.brown[900],
                      tabs: [
                        Tab(icon: Icon(Icons.attach_money), text: AppLocalizations.of(context)!.profitAndSales),
                        Tab(icon: Icon(Icons.inventory_2), text: AppLocalizations.of(context)!.stockMatrix),
                        Tab(icon: Icon(Icons.star), text: AppLocalizations.of(context)!.bestSellers),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...[
                      AppLocalizations.of(context)!.today,
                      AppLocalizations.of(context)!.thisWeek,
                      AppLocalizations.of(context)!.thisMonth
                    ].map((preset) {
                          final selected = _presetRange == preset;
                          return ChoiceChip(
                            label: Text(preset),
                            selected: selected,
                            selectedColor: Colors.brown[200],
                            onSelected: (_) => _applyPreset(preset),
                          );
                        }),
                        ChoiceChip(
                          label: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.calendar_today, size: 14),
                              const SizedBox(width: 4),
                              Text(
                                _presetRange == 'Custom'
                                    ? '${DateFormat('MM/dd').format(_selectedDateRange.start)} - ${DateFormat('MM/dd').format(_selectedDateRange.end)}'
                                    : 'Custom',
                              ),
                            ],
                          ),
                          selected: _presetRange == 'Custom',
                          selectedColor: Colors.brown[200],
                          onSelected: (_) => _selectCustomDateRange(),
                        ),
                      ],
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TabBar(
                      controller: _subTabController,
                      isScrollable: true,
                      labelColor: Colors.brown[900],
                      indicatorColor: Colors.brown[900],
                      tabs: [
                        Tab(icon: Icon(Icons.attach_money), text: AppLocalizations.of(context)!.profitAndSales),
                        Tab(icon: Icon(Icons.inventory_2), text: AppLocalizations.of(context)!.stockMatrix),
                        Tab(icon: Icon(Icons.star), text: AppLocalizations.of(context)!.bestSellers),
                      ],
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        ...[
                      AppLocalizations.of(context)!.today,
                      AppLocalizations.of(context)!.thisWeek,
                      AppLocalizations.of(context)!.thisMonth
                    ].map((preset) {
                          final isSelected = _presetRange == preset;
                          return Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 4.0),
                            child: ChoiceChip(
                              label: Text(preset),
                              selected: isSelected,
                              selectedColor: Colors.brown[200],
                              onSelected: (_) => _applyPreset(preset),
                            ),
                          );
                        }),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4.0),
                          child: ChoiceChip(
                            label: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.calendar_today, size: 14),
                                const SizedBox(width: 4),
                                Text(
                                  _presetRange == AppLocalizations.of(context)!.custom
                                      ? '${DateFormat('MM/dd').format(_selectedDateRange.start)} - ${DateFormat('MM/dd').format(_selectedDateRange.end)}'
                                      : AppLocalizations.of(context)!.custom,
                                ),
                              ],
                            ),
                            selected: _presetRange == 'Custom',
                            selectedColor: Colors.brown[200],
                            onSelected: (_) => _selectCustomDateRange(),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
        ),
        Expanded(
          child: TabBarView(
            controller: _subTabController,
            children: [
              _buildProfitDashboard(),
              _buildStockDashboard(),
              _buildBestSellersDashboard(),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildProfitDashboard() {
    final dataProvider = Provider.of<DataProvider>(context);
    final isCompact = ResponsiveLayout.isCompact(context, breakpoint: 700);

    final filteredOrders = dataProvider.orders.where((o) {
      return o.createdAt.isAfter(_selectedDateRange.start) &&
          o.createdAt.isBefore(_selectedDateRange.end.add(const Duration(days: 1)));
    }).toList();

    final double periodTotal = filteredOrders.fold(0.0, (sum, o) => sum + o.total);
final double periodCost = filteredOrders.fold(0.0, (sum, order) {
  double orderCost = 0.0;
  for (var item in order.items) {
    final article = dataProvider.articles.firstWhere(
      (a) => a.id == item.articleId,
      orElse: () => Article(
        name: item.articleName,
        price: 0,
        cost: 0,
        category: ArticleCategory.other,
      ),
    );
    orderCost += article.cost * item.quantity;
  }
  return sum + orderCost;
});
final double periodProfit = periodTotal - periodCost;

final duration = _selectedDateRange.end.difference(_selectedDateRange.start);
final prevStart = _selectedDateRange.start.subtract(duration);
final prevEnd = _selectedDateRange.start;
final prevOrders = dataProvider.orders.where((o) {
  return o.createdAt.isAfter(prevStart) && o.createdAt.isBefore(prevEnd);
}).toList();
final double prevTotal = prevOrders.fold(0.0, (sum, o) => sum + o.total);
final double prevCost = prevOrders.fold(0.0, (sum, order) {
  double orderCost = 0.0;
  for (var item in order.items) {
    final article = dataProvider.articles.firstWhere(
      (a) => a.id == item.articleId,
      orElse: () => Article(
        name: item.articleName,
        price: 0,
        cost: 0,
        category: ArticleCategory.other,
      ),
    );
    orderCost += article.cost * item.quantity;
  }
  return sum + orderCost;
});
final double prevProfit = prevTotal - prevCost;

    double percentageChange = 0.0;
    if (prevProfit != 0) {
      percentageChange = ((periodProfit - prevProfit) / prevProfit.abs()) * 100;
    }

    final Map<String, double> chartDataRevenue = {};
    final Map<String, double> chartDataCost = {};

    for (var o in filteredOrders) {
      final key = DateFormat('MM/dd').format(o.createdAt);
      chartDataRevenue[key] = (chartDataRevenue[key] ?? 0.0) + o.total;

      // Calculate cost for this order
      double orderCost = 0.0;
      for (var item in o.items) {
        final article = dataProvider.articles.firstWhere(
          (a) => a.id == item.articleId,
          orElse: () => Article(
            name: item.articleName,
            price: 0,
            cost: 0,
            category: ArticleCategory.other,
          ),
        );
        orderCost += article.cost * item.quantity;
      }
      chartDataCost[key] = (chartDataCost[key] ?? 0.0) + orderCost;
    }

    // Calculate profit per day for charting
    final Map<String, double> chartData = {};
    chartDataRevenue.forEach((key, revenue) {
      final cost = chartDataCost[key] ?? 0.0;
      chartData[key] = revenue - cost;
    });

    final sortedKeys = chartData.keys.toList()..sort();
    final List<FlSpot> spots = [];
    for (int i = 0; i < sortedKeys.length; i++) {
      spots.add(FlSpot(i.toDouble(), chartData[sortedKeys[i]]!));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: isCompact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'TOTAL PROFIT',
                          style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${periodProfit.toStringAsFixed(2)} TND',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            color: periodProfit >= 0 ? Colors.green : Colors.red,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Selected period: ${DateFormat('yMMMd').format(_selectedDateRange.start)} - ${DateFormat('yMMMd').format(_selectedDateRange.end)}',
                          style: const TextStyle(color: Colors.grey, fontSize: 11),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: percentageChange >= 0 ? Colors.green[50] : Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                percentageChange >= 0 ? Icons.trending_up : Icons.trending_down,
                                color: percentageChange >= 0 ? Colors.green : Colors.red,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${percentageChange >= 0 ? '+' : ''}${percentageChange.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: percentageChange >= 0 ? Colors.green[800] : Colors.red[800],
                                ),
                              ),
                              const Text(
                                'vs previous period',
                                style: TextStyle(fontSize: 9, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'TOTAL PROFIT',
                              style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              '${periodProfit.toStringAsFixed(2)} TND',
                              style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: periodProfit >= 0 ? Colors.green : Colors.red,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Selected period: ${DateFormat('yMMMd').format(_selectedDateRange.start)} - ${DateFormat('yMMMd').format(_selectedDateRange.end)}',
                              style: const TextStyle(color: Colors.grey, fontSize: 11),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: percentageChange >= 0 ? Colors.green[50] : Colors.red[50],
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Column(
                            children: [
                              Icon(
                                percentageChange >= 0 ? Icons.trending_up : Icons.trending_down,
                                color: percentageChange >= 0 ? Colors.green : Colors.red,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${percentageChange >= 0 ? '+' : ''}${percentageChange.toStringAsFixed(1)}%',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: percentageChange >= 0 ? Colors.green[800] : Colors.red[800],
                                ),
                              ),
                              const Text(
                                'vs previous period',
                                style: TextStyle(fontSize: 9, color: Colors.grey),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.green[50],
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.green[200]!),
            ),
            child: Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green[800]),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppLocalizations.of(context)!.profitTrackingEnabled,
                        style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF2E7D32), fontSize: 12),
                      ),
                      SizedBox(height: 2),
                      Text(
                        AppLocalizations.of(context)!.profitTrackingExplanation,
                        style: TextStyle(fontSize: 11, color: Color(0xFF33691E)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                AppLocalizations.of(context)!.revenueFlowOverTime,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              DropdownButton<String>(
                value: _granularity,
                onChanged: (val) {
                  if (val != null) setState(() => _granularity = val);
                },
                items: ['Day', 'Week', 'Month'].map((String val) {
                  return DropdownMenuItem(value: val, child: Text(val));
                }).toList(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (spots.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(48.0),
                child: Center(child: Text('No sales records to plot for this time range.')),
              ),
            )
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.only(right: 24.0, left: 12.0, top: 24.0, bottom: 12.0),
                child: SizedBox(
                  height: 300,
                  child: LineChart(
                    LineChartData(
                      gridData: const FlGridData(show: true, drawVerticalLine: false),
                      titlesData: FlTitlesData(
                        show: true,
                        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        bottomTitles: AxisTitles(
                          sideTitles: SideTitles(
                            showTitles: true,
                            getTitlesWidget: (value, meta) {
                              final idx = value.toInt();
                              if (idx >= 0 && idx < sortedKeys.length) {
                                return Padding(
                                  padding: const EdgeInsets.only(top: 8.0),
                                  child: Text(sortedKeys[idx], style: const TextStyle(fontSize: 9)),
                                );
                              }
                              return const SizedBox();
                            },
                          ),
                        ),
                      ),
                      borderData: FlBorderData(show: false),
                      lineBarsData: [
                        LineChartBarData(
                          spots: spots,
                          isCurved: true,
                          color: Colors.brown[700],
                          barWidth: 4,
                          isStrokeCapRound: true,
                          dotData: const FlDotData(show: true),
                          belowBarData: BarAreaData(
                            show: true,
                            color: Colors.brown[100]?.withOpacity(0.4),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildStockDashboard() {
    final dataProvider = Provider.of<DataProvider>(context);

    final list = dataProvider.inventory.isNotEmpty
        ? dataProvider.inventory
        : [
            InventoryItem(articleId: '1', quantity: 2.0, unit: 'kg', minThreshold: 10.0),
            InventoryItem(articleId: '2', quantity: 15.0, unit: 'cups', minThreshold: 50.0),
          ];

    final sortedInventory = List<InventoryItem>.from(list)
      ..sort((a, b) {
        if (a.isLowStock && !b.isLowStock) return -1;
        if (!a.isLowStock && b.isLowStock) return 1;
        return a.quantity.compareTo(b.quantity);
      });

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: sortedInventory.length,
      itemBuilder: (context, index) {
        final item = sortedInventory[index];
        final isLow = item.isLowStock;

        final linkedArticle = dataProvider.articles.firstWhere(
          (a) => a.id == item.articleId,
          orElse: () => Article(
            name: item.articleName ?? 'Unknown Article Product',
            price: 0,
            cost: 0,
            category: ArticleCategory.other,
          ),
        );

        return Card(
          margin: const EdgeInsets.symmetric(vertical: 6),
          color: isLow ? Colors.red[50] : Colors.green[50]?.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            side: BorderSide(color: isLow ? Colors.red[300]! : Colors.green[200]!, width: 1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                CircleAvatar(
                  backgroundColor: isLow ? Colors.red : Colors.green,
                  child: Icon(
                    isLow ? Icons.warning_amber_rounded : Icons.check,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        linkedArticle.name,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${AppLocalizations.of(context)!.minimumThresholdLimit} ${item.minThreshold} ${item.unit}',
                        style: TextStyle(fontSize: 11, color: Colors.grey[700]),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${item.quantity} ${item.unit}',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isLow ? Colors.red[800] : Colors.green[800],
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: isLow ? Colors.red[100] : Colors.green[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isLow ? AppLocalizations.of(context)!.refillRequired : AppLocalizations.of(context)!.healthy,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: isLow ? Colors.red[900] : Colors.green[900],
                        ),
                      ),
                    ),
                  ],
                )
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBestSellersDashboard() {
    final dataProvider = Provider.of<DataProvider>(context);
    final Map<String, _SellerItem> sellerAggregation = {};

    final rangeOrders = dataProvider.orders.where((o) {
      return o.createdAt.isAfter(_selectedDateRange.start) &&
          o.createdAt.isBefore(_selectedDateRange.end.add(const Duration(days: 1)));
    }).toList();

    for (var order in rangeOrders) {
      for (var item in order.items) {
        final key = item.articleId ?? item.articleName;
        if (!sellerAggregation.containsKey(key)) {
          sellerAggregation[key] = _SellerItem(
            name: item.articleName,
            quantity: 0,
            revenue: 0,
          );
        }
        final existing = sellerAggregation[key]!;
        sellerAggregation[key] = _SellerItem(
          name: item.articleName,
          quantity: existing.quantity + item.quantity,
          revenue: existing.revenue + item.totalPrice,
        );
      }
    }

    if (sellerAggregation.isEmpty) {
      sellerAggregation['1'] = _SellerItem(name: 'Cappuccino Double', quantity: 45, revenue: 216.0);
      sellerAggregation['2'] = _SellerItem(name: 'Espresso Single Shot', quantity: 32, revenue: 112.0);
    }

    final sortedItems = sellerAggregation.values.toList()
      ..sort((a, b) {
        if (_sortByQty) {
          return b.quantity.compareTo(a.quantity);
        } else {
          return b.revenue.compareTo(a.revenue);
        }
      });

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Top Performing Items Rank',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
              Row(
                children: [
                  const Text('Toggle metrics:', style: TextStyle(fontSize: 12, color: Colors.grey)),
                  const SizedBox(width: 8),
                  ChoiceChip(
                    label: Text(AppLocalizations.of(context)!.byQuantitySold),
                    selected: _sortByQty,
                    onSelected: (_) => setState(() => _sortByQty = true),
                  ),
                  const SizedBox(width: 6),
                  ChoiceChip(
                    label: Text(AppLocalizations.of(context)!.byRevenue),
                    selected: !_sortByQty,
                    onSelected: (_) => setState(() => _sortByQty = false),
                  ),
                ],
              )
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: ListView.builder(
              itemCount: sortedItems.length,
              itemBuilder: (context, index) {
                final item = sortedItems[index];
                final rank = index + 1;

                return Card(
                  margin: const EdgeInsets.symmetric(vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: rank == 1
                          ? Colors.amber[300]
                          : rank == 2
                              ? Colors.grey[300]
                              : rank == 3
                                  ? Colors.brown[200]
                                  : Colors.brown[50],
                      child: Text(
                        '#$rank',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black87),
                      ),
                    ),
                    title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Quantity sold: ${item.quantity} units'),
                    trailing: Text(
                      '${item.revenue.toStringAsFixed(2)} TND',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _SellerItem {
  final String name;
  final int quantity;
  final double revenue;

  _SellerItem({
    required this.name,
    required this.quantity,
    required this.revenue,
  });
}
