import 'package:material_ui/material_ui.dart';
import '../models/user_role.dart';
import '../theme/app_theme.dart';
import '../widgets/app_header.dart';
import 'login_screen.dart';
import 'register_screen.dart';

/// Step before login/register: "Are you a Buyer or a Seller?"
class RoleSelectScreen extends StatelessWidget {
  final bool isRegister;
  const RoleSelectScreen({super.key, this.isRegister = false});

  void _open(BuildContext context, UserRole role) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => isRegister
            ? RegisterScreen(role: role)
            : LoginScreen(role: role),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Center(child: GearLogo(size: 52)),
                  const SizedBox(height: 30),
                  Text(isRegister ? 'Join GearShare' : 'Continue as',
                      style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 6),
                  const Text('Choose how you want to use GearShare.',
                      style: TextStyle(color: AppTheme.textGrey)),
                  const SizedBox(height: 26),
                  _card(context, UserRole.buyer, 'I want to rent tools',
                      'Search nearby tools and book them by the day.'),
                  const SizedBox(height: 16),
                  _card(context, UserRole.seller, 'I want to lend my tools',
                      'List your tools, set prices and earn every week.'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _card(
      BuildContext context, UserRole role, String title, String sub) {
    return InkWell(
      onTap: () => _open(context, role),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: role.color.withAlpha(90), width: 1.5),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withAlpha(14),
                blurRadius: 12,
                offset: const Offset(0, 4)),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: role.color.withAlpha(30),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(role.icon, color: role.color, size: 28),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(role.label,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: role.color)),
                  const SizedBox(height: 2),
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.textDark)),
                  const SizedBox(height: 4),
                  Text(sub,
                      style: const TextStyle(
                          fontSize: 12, color: AppTheme.textGrey)),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded, size: 16, color: role.color),
          ],
        ),
      ),
    );
  }
}
