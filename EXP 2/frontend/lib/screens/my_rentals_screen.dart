import 'package:material_ui/material_ui.dart';
import '../models/booking_model.dart';
import '../services/booking_service.dart';
import '../services/notification_manager.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../utils/session_manager.dart';
import '../widgets/net_image.dart';
import '../widgets/status_badge.dart';
import 'tool_listing_screen.dart';

class MyRentalsScreen extends StatefulWidget {
  final bool embedded;

  const MyRentalsScreen({super.key, this.embedded = false});

  @override
  State<MyRentalsScreen> createState() => _MyRentalsScreenState();
}

class _MyRentalsScreenState extends State<MyRentalsScreen> {
  bool _loading = true;
  String? _error;
  List<BookingModel> _bookings = [];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  Future<void> _loadBookings() async {
    final userId = SessionManager.instance.currentUser?.id ?? 'guest_user';
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final list = await BookingService.fetchUserBookings(userId);
      if (!mounted) return;
      setState(() {
        _bookings = list;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _markReturned(BookingModel booking) async {
    try {
      final updated = await BookingService.updateBookingStatus(
        bookingId: booking.id,
        bookingStatus: 'Completed',
        returnStatus: 'Returned',
      );
      if (!mounted) return;
      setState(() {
        _bookings = _bookings
            .map((b) => b.id == booking.id ? updated : b)
            .toList();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${booking.toolName} marked as returned.'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  Future<void> _sendReminder(BookingModel booking) async {
    await NotificationManager.instance.scheduleReturnDateReminder(booking);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Return reminder triggered for ${booking.toolName} (${DateFormatter.formatDate(booking.returnDate)}).',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final body = SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : _error != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.cloud_off_rounded,
                                size: 48, color: AppTheme.textGrey),
                            const SizedBox(height: 10),
                            Text(
                              _error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(color: AppTheme.textGrey),
                            ),
                            const SizedBox(height: 14),
                            ElevatedButton(
                              onPressed: _loadBookings,
                              style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(160, 44)),
                              child: const Text('Retry'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : _bookings.isEmpty
                      ? Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(Icons.handyman_outlined,
                                    size: 56, color: AppTheme.primary),
                                const SizedBox(height: 12),
                                const Text(
                                  'No rentals yet',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Browse available tools and book your first rental.',
                                  style: TextStyle(color: AppTheme.textGrey),
                                ),
                                const SizedBox(height: 18),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) =>
                                            const ToolListingScreen(),
                                      ),
                                    ).then((_) => _loadBookings());
                                  },
                                  style: ElevatedButton.styleFrom(
                                      minimumSize: const Size(200, 46)),
                                  child: const Text('Browse Tools'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadBookings,
                          child: ListView.separated(
                            padding: const EdgeInsets.all(20),
                            itemCount: _bookings.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: 14),
                            itemBuilder: (_, index) {
                              final booking = _bookings[index];
                              final canReturn =
                                  booking.returnStatus != 'Returned' &&
                                      booking.bookingStatus != 'Cancelled';
                              return Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                      color: const Color(0xFFE5E7EB)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          child: SizedBox(
                                            width: 68,
                                            height: 68,
                                            child: NetImage(
                                              url: booking.toolImageUrl,
                                              fallbackIcon: Icons.build_rounded,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                booking.toolName,
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w700,
                                                  color: AppTheme.textDark,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${DateFormatter.formatDate(booking.rentalDate)} → ${DateFormatter.formatDate(booking.returnDate)} (${booking.totalDays}d)',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppTheme.textGrey,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                'Total: ₹${booking.totalPrice.toStringAsFixed(0)}',
                                                style: const TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w800,
                                                  color: AppTheme.primary,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        StatusBadge.bookingStatus(
                                            booking.bookingStatus),
                                        StatusBadge.returnStatus(
                                            booking.returnStatus),
                                      ],
                                    ),
                                    if (canReturn) ...[
                                      const SizedBox(height: 12),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: OutlinedButton.icon(
                                              onPressed: () =>
                                                  _sendReminder(booking),
                                              icon: const Icon(
                                                  Icons
                                                      .notifications_active_outlined,
                                                  size: 16),
                                              label: const Text('Remind Me'),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: ElevatedButton(
                                              onPressed: () =>
                                                  _markReturned(booking),
                                              style: ElevatedButton.styleFrom(
                                                  minimumSize:
                                                      const Size.fromHeight(
                                                          40)),
                                              child: const Text('Mark Returned'),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
        ),
      ),
    );

    if (widget.embedded) return body;

    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        title: const Text(
          'My Rentals & Bookings',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: _loadBookings,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: body,
    );
  }
}
