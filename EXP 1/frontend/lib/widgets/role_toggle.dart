import 'package:material_ui/material_ui.dart';
import '../models/user_role.dart';

/// Two-tab switch: Buyer | Seller.
class RoleToggle extends StatelessWidget {
  final UserRole role;
  final ValueChanged<UserRole> onChanged;
  const RoleToggle({super.key, required this.role, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F5F1),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: UserRole.values.map((r) {
          final selected = r == role;
          return Expanded(
            child: GestureDetector(
              onTap: () => onChanged(r),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  color: selected ? r.color : Colors.transparent,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(r.icon,
                        size: 18,
                        color: selected ? Colors.white : Colors.black54),
                    const SizedBox(width: 6),
                    Text(
                      r.label,
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: selected ? Colors.white : Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
