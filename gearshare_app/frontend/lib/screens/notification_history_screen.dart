import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../data/sample_tools.dart';
import '../models/notification_model.dart';
import '../services/notification_manager.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../utils/session_manager.dart';
import 'my_rentals_screen.dart';
import 'tool_details_screen.dart';

/// Experiment 7: Notification History & Message Alert Center.
/// Displays alerts received via FCM, local notifications, and MongoDB backend.
/// Allows users to simulate GearShare alerts and tap any notification to open
/// the relevant booking, tool, or message detail dialog.
class NotificationHistoryScreen extends StatefulWidget {
  final bool embedded;

  const NotificationHistoryScreen({super.key, this.embedded = false});

  @override
  State<NotificationHistoryScreen> createState() =>
      _NotificationHistoryScreenState();
}

class _NotificationHistoryScreenState extends State<NotificationHistoryScreen> {
  bool _loading = true;
  String _selectedFilter = 'All';
  List<AppNotification> _notifications = [];
  StreamSubscription<AppNotification>? _alertSub;

  final List<String> _filters = const [
    'All',
    'Bookings',
    'Reminders',
    'Availability',
    'Messages',
  ];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
    _alertSub = NotificationManager.instance.alertStream.listen((alert) {
      if (!mounted) return;
      final alreadyExists = _notifications.any((n) => n.id == alert.id);
      if (!alreadyExists) {
        setState(() => _notifications.insert(0, alert));
      }
    });
  }

  @override
  void dispose() {
    _alertSub?.cancel();
    super.dispose();
  }

  Future<void> _loadNotifications() async {
    final userId = SessionManager.instance.currentUser?.id ?? 'guest_user';
    setState(() => _loading = true);
    try {
      final list = await NotificationService.fetchNotifications(userId);
      if (!mounted) return;
      setState(() {
        _notifications =
            list.isEmpty ? _defaultSeedNotifications(userId) : list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _notifications = _defaultSeedNotifications(userId);
        _loading = false;
      });
    }
  }

  List<AppNotification> _defaultSeedNotifications(String userId) {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'local_1',
        userId: userId,
        title: 'Booking Confirmation',
        message: 'Cordless Power Drill booking confirmed for 2 days.',
        type: 'booking_confirmation',
        source: 'local',
        createdAt: now.subtract(const Duration(minutes: 12)),
      ),
      AppNotification(
        id: 'local_2',
        userId: userId,
        title: 'Rental Reminder',
        message: 'Your scheduled rental pickup starts tomorrow at 9:00 AM.',
        type: 'rental_reminder',
        source: 'local',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'local_3',
        userId: userId,
        title: 'Return Date Reminder',
        message: 'Please return your rented tool by 6:00 PM on the due date.',
        type: 'return_reminder',
        source: 'local',
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      AppNotification(
        id: 'local_4',
        userId: userId,
        title: 'Tool Availability Alert',
        message: 'Lawn Mower is now available in Pollachi at ₹300/day.',
        type: 'tool_availability',
        relatedToolId: 'sample_3',
        source: 'fcm',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
  }

  List<AppNotification> get _filteredNotifications {
    if (_selectedFilter == 'All') return _notifications;
    return _notifications.where((n) {
      switch (_selectedFilter) {
        case 'Bookings':
          return n.type == 'booking_confirmation' ||
              n.type == 'booking_success';
        case 'Reminders':
          return n.type == 'rental_reminder' || n.type == 'return_reminder';
        case 'Availability':
          return n.type == 'tool_availability';
        case 'Messages':
          return n.type == 'message' || n.type == 'system';
        default:
          return true;
      }
    }).toList();
  }

  Future<void> _triggerQuickAlert({
    required String title,
    required String body,
    required String type,
    String relatedToolId = '',
  }) async {
    final created = await NotificationManager.instance.showMessageAlert(
      title: title,
      body: body,
      type: type,
      relatedToolId: relatedToolId,
      source: 'local',
    );
    if (!mounted) return;
    final alreadyExists = _notifications.any((n) => n.id == created.id);
    if (!alreadyExists) {
      setState(() => _notifications.insert(0, created));
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Alert displayed: $title'),
        backgroundColor: AppTheme.primaryDark,
      ),
    );
  }

  Future<void> _markAsRead(AppNotification item) async {
    if (item.isRead) return;
    setState(() {
      _notifications = _notifications
          .map((n) => n.id == item.id ? n.copyWith(isRead: true) : n)
          .toList();
    });
    if (!item.id.startsWith('local_')) {
      try {
        await NotificationService.markAsRead(item.id);
      } catch (_) {}
    }
  }

  Future<void> _markAllRead() async {
    final userId = SessionManager.instance.currentUser?.id ?? 'guest_user';
    setState(() {
      _notifications =
          _notifications.map((n) => n.copyWith(isRead: true)).toList();
    });
    try {
      await NotificationService.markAllAsRead(userId);
    } catch (_) {}
  }

  Future<void> _deleteItem(AppNotification item) async {
    setState(() {
      _notifications.removeWhere((n) => n.id == item.id);
    });
    if (!item.id.startsWith('local_')) {
      try {
        await NotificationService.deleteNotification(item.id);
      } catch (_) {}
    }
  }

  Future<void> _onNotificationTapped(AppNotification item) async {
    await _markAsRead(item);
    if (!mounted) return;

    if (item.type == 'booking_confirmation' ||
        item.type == 'booking_success' ||
        item.type == 'rental_reminder' ||
        item.type == 'return_reminder') {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const MyRentalsScreen()),
      );
      return;
    }

    if (item.type == 'tool_availability') {
      final matchedTool = sampleTools.firstWhere(
        (t) => t.id == item.relatedToolId,
        orElse: () => sampleTools.first,
      );
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ToolDetailsScreen(tool: matchedTool),
        ),
      );
      return;
    }

    // For general messages, display an alert detail dialog.
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          item.title,
          style: const TextStyle(fontWeight: FontWeight.w800),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(item.message),
            const SizedBox(height: 12),
            Text(
              'Source: ${item.source.toUpperCase()} • ${DateFormatter.timeAgo(item.createdAt)}',
              style: const TextStyle(fontSize: 12, color: AppTheme.textGrey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'booking_confirmation':
      case 'booking_success':
        return Icons.check_circle_outline_rounded;
      case 'rental_reminder':
        return Icons.alarm_rounded;
      case 'return_reminder':
        return Icons.event_repeat_rounded;
      case 'tool_availability':
        return Icons.handyman_outlined;
      case 'message':
        return Icons.mark_chat_unread_outlined;
      default:
        return Icons.notifications_none_rounded;
    }
  }

  Color _colorForType(String type) {
    switch (type) {
      case 'booking_confirmation':
      case 'booking_success':
        return const Color(0xFF2E7D32);
      case 'rental_reminder':
        return const Color(0xFF1565C0);
      case 'return_reminder':
        return const Color(0xFFEF6C00);
      case 'tool_availability':
        return const Color(0xFF00796B);
      case 'message':
        return const Color(0xFF6A1B9A);
      default:
        return AppTheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final items = _filteredNotifications;
    final unread = _notifications.where((n) => !n.isRead).length;
    final fcmReady = NotificationManager.instance.isFcmReady;

    final content = SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 780),
          child: Column(
            children: [
              _buildStatusAndSimulatorCard(unread, fcmReady),
              SizedBox(
                height: 44,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: _filters.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (_, i) {
                    final f = _filters[i];
                    final selected = _selectedFilter == f;
                    return ChoiceChip(
                      label: Text(f),
                      selected: selected,
                      selectedColor: AppTheme.primaryLight,
                      labelStyle: TextStyle(
                        color:
                            selected ? AppTheme.primaryDark : AppTheme.textDark,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                        fontSize: 13,
                      ),
                      onSelected: (_) => setState(() => _selectedFilter = f),
                    );
                  },
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : items.isEmpty
                        ? const Center(
                            child: Text(
                              'No notifications in this category yet.',
                              style: TextStyle(color: AppTheme.textGrey),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadNotifications,
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                              itemCount: items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, i) => _buildNotificationCard(items[i]),
                            ),
                          ),
              ),
            ],
          ),
        ),
      ),
    );

    if (widget.embedded) return content;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        title: const Text(
          'Notification History',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: const Text('Mark all read'),
          ),
        ],
      ),
      body: content,
    );
  }

  Widget _buildStatusAndSimulatorCard(int unread, bool fcmReady) {
    return Container(
      margin: const EdgeInsets.fromLTRB(20, 12, 20, 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                fcmReady
                    ? Icons.cloud_done_rounded
                    : Icons.notifications_active_rounded,
                color: AppTheme.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  fcmReady
                      ? 'FCM Push & Local Alerts Active • $unread unread'
                      : 'Local Alerts Active (Add google-services.json for FCM) • $unread unread',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.textDark,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Text(
            'Test GearShare Message Alerts:',
            style: TextStyle(fontSize: 11, color: AppTheme.textGrey),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _simButton(
                'Booking Alert',
                Icons.check_circle_outline,
                () => _triggerQuickAlert(
                  title: 'Booking Confirmed!',
                  body:
                      'Your booking for Cordless Power Drill is confirmed for tomorrow.',
                  type: 'booking_confirmation',
                ),
              ),
              _simButton(
                'Rental Reminder',
                Icons.alarm,
                () => _triggerQuickAlert(
                  title: 'Rental Reminder',
                  body: 'Pick up your rented tool at Pollachi Hub by 9:00 AM.',
                  type: 'rental_reminder',
                ),
              ),
              _simButton(
                'Return Reminder',
                Icons.event_repeat,
                () => _triggerQuickAlert(
                  title: 'Return Date Reminder',
                  body: 'Return Claw Hammer today before 6:00 PM to avoid fees.',
                  type: 'return_reminder',
                ),
              ),
              _simButton(
                'Availability',
                Icons.handyman_outlined,
                () => _triggerQuickAlert(
                  title: 'Tool Available Nearby!',
                  body: 'Lawn Mower is now available in Pollachi at ₹300/day.',
                  type: 'tool_availability',
                  relatedToolId: 'sample_3',
                ),
              ),
              _simButton(
                'New Message',
                Icons.message_outlined,
                () => _triggerQuickAlert(
                  title: 'Message from Karthik Rajan',
                  body: 'Hi! The drill battery is fully charged and ready for pickup.',
                  type: 'message',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _simButton(String label, IconData icon, VoidCallback onTap) {
    return OutlinedButton.icon(
      onPressed: onTap,
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.primaryDark,
        side: BorderSide(color: AppTheme.primary.withAlpha(80)),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        minimumSize: const Size(0, 34),
        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
      ),
      icon: Icon(icon, size: 15),
      label: Text(label),
    );
  }

  Widget _buildNotificationCard(AppNotification item) {
    final color = _colorForType(item.type);
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => _deleteItem(item),
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(
          color: Colors.red.shade400,
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.delete_outline, color: Colors.white),
      ),
      child: InkWell(
        onTap: () => _onNotificationTapped(item),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: item.isRead
                ? Colors.white
                : AppTheme.primaryLight.withAlpha(110),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: item.isRead
                  ? const Color(0xFFE5E7EB)
                  : AppTheme.primary.withAlpha(70),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 22,
                backgroundColor: color.withAlpha(30),
                child: Icon(_iconForType(item.type), color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            item.title,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: item.isRead
                                  ? FontWeight.w600
                                  : FontWeight.w800,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                        Text(
                          DateFormatter.timeAgo(item.createdAt),
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppTheme.textGrey,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.message,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppTheme.textGrey,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 7, vertical: 2),
                          decoration: BoxDecoration(
                            color: color.withAlpha(22),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            item.source.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'Tap to open',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
