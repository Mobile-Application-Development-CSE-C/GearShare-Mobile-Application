import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Logo mark + app name. Reused on landing, login and register screens.
class GearLogo extends StatelessWidget {
  final double size;
  const GearLogo({super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(size / 3),
          ),
          child: Icon(Icons.build, color: Colors.white, size: size * 0.55),
        ),
        const SizedBox(width: 10),
        Text(
          'GearShare',
          style: TextStyle(
            fontSize: size * 0.55,
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryDark,
          ),
        ),
      ],
    );
  }
}

class AppHeader extends StatelessWidget {
  final VoidCallback onLoginTap;
  const AppHeader({super.key, required this.onLoginTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const GearLogo(),
          TextButton(
            onPressed: onLoginTap,
            child: const Text('Login',
                style: TextStyle(
                    color: AppTheme.primary, fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
