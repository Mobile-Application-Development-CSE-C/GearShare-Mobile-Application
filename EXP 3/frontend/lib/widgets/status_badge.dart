import 'package:material_ui/material_ui.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    this.icon,
  });

  factory StatusBadge.availability(bool isAvailable) {
    return StatusBadge(
      label: isAvailable ? 'Available' : 'Rented',
      color: isAvailable ? const Color(0xFF2E7D32) : const Color(0xFFC62828),
      icon: isAvailable ? Icons.check_circle_outline : Icons.schedule,
    );
  }

  factory StatusBadge.bookingStatus(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed':
      case 'active':
        return StatusBadge(label: status, color: const Color(0xFF2E7D32));
      case 'completed':
        return StatusBadge(label: status, color: const Color(0xFF1565C0));
      case 'cancelled':
        return StatusBadge(label: status, color: const Color(0xFFC62828));
      default:
        return StatusBadge(label: status, color: const Color(0xFF6B7280));
    }
  }

  factory StatusBadge.returnStatus(String status) {
    switch (status.toLowerCase()) {
      case 'returned':
        return StatusBadge(label: status, color: const Color(0xFF1565C0));
      case 'due today':
        return StatusBadge(label: status, color: const Color(0xFFEF6C00));
      default:
        return StatusBadge(label: status, color: const Color(0xFF6A1B9A));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withAlpha(28),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withAlpha(80)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
