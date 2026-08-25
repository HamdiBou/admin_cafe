import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/data_provider.dart';
import '../models/bean_bag.dart';
import '../models/employee.dart';
import '../widgets/responsive_layout.dart';

class BeanBagsTab extends StatefulWidget {
  const BeanBagsTab({super.key});

  @override
  State<BeanBagsTab> createState() => _BeanBagsTabState();
}

class _BeanBagsTabState extends State<BeanBagsTab> {
  bool _filterFlaggedOnly = false;

  void _unflagOrFlagBeanBag(BeanBag bag, bool flag) async {
    final provider = Provider.of<DataProvider>(context, listen: false);
    final updated = bag.copyWith(flagged: flag);
    final success = await provider.updateBeanBag(updated);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(flag ? 'Bean bag flagged manually.' : 'Bean bag unflagged.')),
      );
    }
  }

  void _forceEndBeanBag(BeanBag bag) async {
    final provider = Provider.of<DataProvider>(context, listen: false);
    final updated = bag.copyWith(endedAt: DateTime.now());
    final success = await provider.updateBeanBag(updated);
    if (success && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bean bag marked ended/closed.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dataProvider = Provider.of<DataProvider>(context);
    final isCompact = ResponsiveLayout.isCompact(context);

    final list = dataProvider.beanBags.where((bag) {
      return !_filterFlaggedOnly || bag.flagged;
    }).toList();

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12.0),
          color: Colors.brown[50],
          child: isCompact
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.circle, color: Colors.brown, size: 20),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Bean Bag running logs & Yield reports',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown, fontSize: 16),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    FilterChip(
                      label: const Text('Show Flagged Mismatches Only'),
                      selected: _filterFlaggedOnly,
                      onSelected: (val) {
                        setState(() {
                          _filterFlaggedOnly = val;
                        });
                      },
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.circle, color: Colors.brown, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Bean Bag running logs & Yield reports',
                              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.brown, fontSize: 16),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('Show Flagged Mismatches Only'),
                      selected: _filterFlaggedOnly,
                      onSelected: (val) {
                        setState(() {
                          _filterFlaggedOnly = val;
                        });
                      },
                    ),
                  ],
                ),
        ),
        Expanded(
          child: list.isEmpty
              ? const Center(child: Text('No bean bag logs match filters.'))
              : ListView.builder(
                  itemCount: list.length,
                  itemBuilder: (context, index) {
                    final bag = list[index];
                    final employee = dataProvider.employees.firstWhere(
                      (e) => e.id == bag.employeeId,
                      orElse: () => Employee(name: 'Operator', role: EmployeeRole.worker, pinHash: ''),
                    );

                    final isUnder = bag.coffeeCount < bag.expectedYield;
                    final deviation = (bag.coffeeCount - bag.expectedYield).abs();
                    final devPct = bag.expectedYield > 0 ? (deviation / bag.expectedYield) * 100 : 0.0;

                    return Card(
                      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Row(
                                    children: [
                                      Icon(
                                        bag.isActive ? Icons.play_arrow_rounded : Icons.stop_rounded,
                                        color: bag.isActive ? Colors.green : Colors.grey,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          'Responsible: ${employee.name}',
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: bag.flagged
                                        ? Colors.red[100]
                                        : bag.isActive
                                            ? Colors.green[100]
                                            : Colors.grey[200],
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Text(
                                    bag.flagged
                                        ? 'FLAGGED'
                                        : bag.isActive
                                            ? 'ACTIVE'
                                            : 'COMPLETED',
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                      color: bag.flagged
                                          ? Colors.red[900]
                                          : bag.isActive
                                              ? Colors.green[900]
                                              : Colors.grey[800],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 16),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              alignment: WrapAlignment.spaceBetween,
                              children: [
                                Text('Coffee count sold: ${bag.coffeeCount} cups'),
                                Text('Expected yield: ${bag.expectedYield} cups'),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Wrap(
                              spacing: 12,
                              runSpacing: 4,
                              alignment: WrapAlignment.spaceBetween,
                              children: [
                                Text(
                                  'Deviation mismatch: ${devPct.toStringAsFixed(1)}% (${isUnder ? 'Under-yield' : 'Over-yield'})',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: bag.flagged ? Colors.red : Colors.grey[700],
                                  ),
                                ),
                                Text(
                                  'Started: ${DateFormat('MM/dd h:mm a').format(bag.startedAt)}',
                                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                                ),
                              ],
                            ),
                            const Divider(height: 16),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.end,
                              children: [
                                if (bag.isActive)
                                  ElevatedButton.icon(
                                    onPressed: () => _forceEndBeanBag(bag),
                                    icon: const Icon(Icons.block, size: 14),
                                    label: const Text('Force End Running Period'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: Colors.brown[100],
                                      foregroundColor: Colors.brown[900],
                                    ),
                                  ),
                                ElevatedButton.icon(
                                  onPressed: () => _unflagOrFlagBeanBag(bag, !bag.flagged),
                                  icon: Icon(bag.flagged ? Icons.check : Icons.flag, size: 14),
                                  label: Text(bag.flagged ? 'Clear Flag' : 'Flag Manually'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: bag.flagged ? Colors.green : Colors.red,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            )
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
}
