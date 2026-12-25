import 'package:material_ui/material_ui.dart';
import '../data/sample_tools.dart';
import '../models/notification_model.dart';
import '../services/notification_manager.dart';
import '../services/notification_service.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../utils/session_manager.dart';

class NotificationScreen extends StatefulWidget {
  final bool embedded;

  const NotificationScreen({super.key, this.embedded = false});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> {
  bool _loading = true;
  List<AppNotification> _notifications = [];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    final userId = SessionManager.instance.currentUser?.id ?? 'guest_user';
    setState(() => _loading = true);
    try {
      final list = await NotificationService.fetchNotifications(userId);
      if (!mounted) return;
      setState(() {
        _notifications = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _notifications = _defaultPreviewNotifications(userId);
        _loading = false;
      });
    }
  }

  List<AppNotification> _defaultPreviewNotifications(String userId) {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'local_1',
        userId: userId,
        title: 'Booking Confirmation',
        message: 'Cordless Power Drill booking confirmed for 2 days.',
        type: 'booking_confirmation',
        createdAt: now.subtract(const Duration(minutes: 15)),
      ),
      AppNotification(
        id: 'local_2',
        userId: userId,
        title: 'Rental Reminder',
        message: 'Your scheduled rental pickup starts tomorrow at 9:00 AM.',
        type: 'rental_reminder',
        createdAt: now.subtract(const Duration(hours: 2)),
      ),
      AppNotification(
        id: 'local_3',
        userId: userId,
        title: 'Return Date Reminder',
        message: 'Please return your rented tool by 6:00 PM on the due date.',
        type: 'return_reminder',
        createdAt: now.subtract(const Duration(hours: 5)),
      ),
      AppNotification(
        id: 'local_4',
        userId: userId,
        title: 'Tool Availability Notification',
        message: 'Lawn Mower is now available in Pollachi at ₹300/day.',
        type: 'tool_availability',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
    ];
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

  Future<void> _triggerAvailabilityAlert() async {
    final tool = sampleTools.first;
    await NotificationManager.instance.showToolAvailabilityNotification(tool);
    final userId = SessionManager.instance.currentUser?.id ?? 'guest_user';
    try {
      final created = await NotificationService.createNotification(
        userId: userId,
        title: 'Tool Available: ${tool.name}',
        message:
            '${tool.name} is available for rent at ₹${tool.pricePerDay.toStringAsFixed(0)}/day in ${tool.location}.',
        type: 'tool_availability',
        relatedToolId: tool.id,
      );
      if (mounted) {
        setState(() => _notifications.insert(0, created));
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _notifications.insert(
            0,
            AppNotification(
              id: 'local_${DateTime.now().millisecondsSinceEpoch}',
              userId: userId,
              title: 'Tool Available: ${tool.name}',
              message:
                  '${tool.name} is available for rent at ₹${tool.pricePerDay.toStringAsFixed(0)}/day.',
              type: 'tool_availability',
              createdAt: DateTime.now(),
            ),
          );
        });
      }
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Local availability notification triggered!'),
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
      default:
        return AppTheme.primary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final content = SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton.icon(
                      onPressed: _triggerAvailabilityAlert,
                      icon: const Icon(Icons.notifications_active_outlined,
                          size: 18),
                      label: const Text('Test Local Alert'),
                    ),
                    TextButton(
                      onPressed: _markAllRead,
                      child: const Text('Mark all read'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: _loading
                    ? const Center(child: CircularProgressIndicator())
                    : _notifications.isEmpty
                        ? const Center(
                            child: Text(
                              'No notifications yet.',
                              style: TextStyle(color: AppTheme.textGrey),
                            ),
                          )
                        : RefreshIndicator(
                            onRefresh: _loadNotifications,
                            child: ListView.separated(
                              padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
                              itemCount: _notifications.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (_, index) {
                                final item = _notifications[index];
                                final color = _colorForType(item.type);
                                return InkWell(
                                  onTap: () => _markAsRead(item),
                                  borderRadius: BorderRadius.circular(16),
                                  child: Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: item.isRead
                                          ? Colors.white
                                          : AppTheme.primaryLight
                                              .withAlpha(110),
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: item.isRead
                                            ? const Color(0xFFE5E7EB)
                                            : AppTheme.primary.withAlpha(70),
                                      ),
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        CircleAvatar(
                                          radius: 22,
                                          backgroundColor: color.withAlpha(30),
                                          child: Icon(
                                            _iconForType(item.type),
                                            color: color,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                children: [
                                                  Expanded(
                                                    child: Text(
                                                      item.title,
                                                      style: TextStyle(
                                                        fontSize: 15,
                                                        fontWeight: item.isRead
                                                            ? FontWeight.w600
                                                            : FontWeight.w800,
                                                        color:
                                                            AppTheme.textDark,
                                                      ),
                                                    ),
                                                  ),
                                                  Text(
                                                    DateFormatter.timeAgo(
                                                        item.createdAt),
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
          'Notifications',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: content,
    );
  }
}
