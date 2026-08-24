import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/notifications_provider.dart';
import '../widgets/responsive_layout.dart';

class NotificationsEndDrawer extends StatelessWidget {
  const NotificationsEndDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final notifProvider = Provider.of<NotificationsProvider>(context);
    final theme = Theme.of(context);
    final isCompact = ResponsiveLayout.isCompact(context, breakpoint: 420);

    return Drawer(
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16.0),
              color: Colors.brown[800],
              child: isCompact
                  ? Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.notifications_active, color: Colors.white),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Notifications Feed',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (notifProvider.unreadCount > 0) ...[
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${notifProvider.unreadCount} New',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ],
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            const Icon(Icons.notifications_active, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              'Notifications Feed',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        if (notifProvider.unreadCount > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              '${notifProvider.unreadCount} New',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 8.0),
              child: Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  TextButton.icon(
                    onPressed: notifProvider.notifications.isEmpty
                        ? null
                        : () => notifProvider.markAllAsRead(),
                    icon: const Icon(Icons.done_all, size: 16),
                    label: const Text('Mark all read', style: TextStyle(fontSize: 12)),
                    style: TextButton.styleFrom(foregroundColor: Colors.brown),
                  ),
                  TextButton.icon(
                    onPressed: notifProvider.notifications.isEmpty
                        ? null
                        : () => notifProvider.clearAll(),
                    icon: const Icon(Icons.delete_sweep, size: 16),
                    label: const Text('Clear all', style: TextStyle(fontSize: 12)),
                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: notifProvider.notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.notifications_none, size: 48, color: Colors.grey[400]),
                          const SizedBox(height: 8),
                          Text(
                            'No notifications yet',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Realtime alerts will appear here.',
                            style: TextStyle(color: Colors.grey, fontSize: 12),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    )
                  : ListView.separated(
                      itemCount: notifProvider.notifications.length,
                      separatorBuilder: (context, index) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final notif = notifProvider.notifications[index];
                        return Container(
                          color: notif.isRead ? null : Colors.brown[50]?.withOpacity(0.3),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: _getNotifColor(notif.title).withOpacity(0.1),
                              child: Text(
                                _getNotifEmoji(notif.title),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ),
                            title: Text(
                              notif.title,
                              style: TextStyle(
                                fontWeight: notif.isRead ? FontWeight.normal : FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const SizedBox(height: 4),
                                Text(
                                  notif.message,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: notif.isRead ? Colors.grey[700] : Colors.black87,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  DateFormat('jm').format(notif.timestamp),
                                  style: TextStyle(fontSize: 10, color: Colors.grey[500]),
                                ),
                              ],
                            ),
                            onTap: () {
                              notif.isRead = true;
                              notifProvider.notifyListeners();
                            },
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getNotifColor(String title) {
    if (title.contains('Low') || title.contains('Flagged')) {
      return Colors.red;
    }
    if (title.contains('Closed')) {
      return Colors.orange;
    }
    return Colors.green;
  }

  String _getNotifEmoji(String title) {
    if (title.contains('Opened')) return '🔓';
    if (title.contains('Closed')) return '🔒';
    if (title.contains('Started')) return '☕';
    if (title.contains('Flagged')) return '⚠️';
    if (title.contains('Low')) return '🚨';
    return '🔔';
  }
}
