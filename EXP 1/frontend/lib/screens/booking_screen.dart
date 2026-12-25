import 'package:material_ui/material_ui.dart';
import '../models/tool_model.dart';
import '../models/user_model.dart';
import '../services/booking_service.dart';
import '../services/notification_manager.dart';
import '../theme/app_theme.dart';
import '../utils/date_formatter.dart';
import '../utils/session_manager.dart';
import '../widgets/net_image.dart';
import 'booking_confirmation_screen.dart';

class BookingScreen extends StatefulWidget {
  final ToolModel tool;

  const BookingScreen({super.key, required this.tool});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _notesCtrl = TextEditingController();

  late DateTime _rentalDate;
  late DateTime _returnDate;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _rentalDate = DateTime(now.year, now.month, now.day);
    _returnDate = _rentalDate.add(const Duration(days: 1));
  }

  @override
  void dispose() {
    _notesCtrl.dispose();
    super.dispose();
  }

  int get _totalDays =>
      DateFormatter.calculateRentalDays(_rentalDate, _returnDate);

  double get _totalPrice => _totalDays * widget.tool.pricePerDay;

  Future<void> _pickRentalDate() async {
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _rentalDate,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: today.add(const Duration(days: 180)),
    );
    if (picked != null) {
      setState(() {
        _rentalDate = picked;
        if (_returnDate.isBefore(_rentalDate)) {
          _returnDate = _rentalDate.add(const Duration(days: 1));
        }
      });
    }
  }

  Future<void> _pickReturnDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _returnDate.isBefore(_rentalDate) ? _rentalDate : _returnDate,
      firstDate: _rentalDate,
      lastDate: _rentalDate.add(const Duration(days: 180)),
    );
    if (picked != null) {
      setState(() => _returnDate = picked);
    }
  }

  Future<void> _confirmBooking() async {
    if (!_formKey.currentState!.validate()) return;

    if (_returnDate.isBefore(_rentalDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Return date cannot be before rental date.'),
        ),
      );
      return;
    }

    final user = SessionManager.instance.currentUser ??
        const UserModel(
          id: 'guest_user',
          name: 'GearShare User',
          email: 'user@gearshare.app',
          phone: '9876543210',
        );

    setState(() => _submitting = true);
    try {
      final booking = await BookingService.createBooking(
        user: user,
        tool: widget.tool,
        rentalDate: _rentalDate,
        returnDate: _returnDate,
        notes: _notesCtrl.text,
      );

      // Experiment 4: Trigger Flutter Local Notifications.
      await NotificationManager.instance.showBookingConfirmation(booking);
      await NotificationManager.instance
          .showSuccessfulBookingNotification(booking);
      await NotificationManager.instance.scheduleRentalReminder(booking);
      await NotificationManager.instance.scheduleReturnDateReminder(booking);

      if (!mounted) return;
      await Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BookingConfirmationScreen(booking: booking),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tool = widget.tool;
    return Scaffold(
      backgroundColor: const Color(0xFFF7F9F7),
      appBar: AppBar(
        title: const Text(
          'Book Tool',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 640),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(14),
                            child: SizedBox(
                              width: 78,
                              height: 78,
                              child: NetImage(
                                  url: tool.imageUrl, fallbackIcon: tool.icon),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  tool.name,
                                  style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w700,
                                    color: AppTheme.textDark,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '${tool.location} • ${tool.category}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textGrey,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  '₹${tool.pricePerDay.toStringAsFixed(0)} / day',
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppTheme.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 22),
                    const Text(
                      'Select Rental Dates',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _DateSelectorCard(
                            label: 'Rental Date',
                            value: DateFormatter.formatDate(_rentalDate),
                            icon: Icons.calendar_today_outlined,
                            onTap: _pickRentalDate,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _DateSelectorCard(
                            label: 'Return Date',
                            value: DateFormatter.formatDate(_returnDate),
                            icon: Icons.event_repeat_outlined,
                            onTap: _pickReturnDate,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _notesCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Pickup / Usage Notes (optional)',
                        hintText: 'Any preferred pickup time or instructions...',
                        alignLabelWithHint: true,
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE5E7EB)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Price Calculation',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.textDark,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _priceRow(
                            'Daily Rate',
                            '₹${tool.pricePerDay.toStringAsFixed(0)}',
                          ),
                          const SizedBox(height: 8),
                          _priceRow(
                            'Rental Duration',
                            '$_totalDays day${_totalDays > 1 ? 's' : ''}',
                          ),
                          const Divider(height: 24),
                          _priceRow(
                            'Total Rental Price',
                            '₹${_totalPrice.toStringAsFixed(0)}',
                            isTotal: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _submitting ? null : _confirmBooking,
                      child: _submitting
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2.5, color: Colors.white),
                            )
                          : Text(
                              'Confirm Booking · ₹${_totalPrice.toStringAsFixed(0)}',
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _priceRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.w700 : FontWeight.w500,
            color: isTotal ? AppTheme.textDark : AppTheme.textGrey,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 20 : 14,
            fontWeight: isTotal ? FontWeight.w800 : FontWeight.w600,
            color: isTotal ? AppTheme.primary : AppTheme.textDark,
          ),
        ),
      ],
    );
  }
}

class _DateSelectorCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;

  const _DateSelectorCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFE5E7EB)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 16, color: AppTheme.primary),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppTheme.textGrey,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppTheme.textDark,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
