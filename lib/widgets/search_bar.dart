import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class GearSearchBar extends StatelessWidget {
  final ValueChanged<String>? onSubmitted;
  const GearSearchBar({super.key, this.onSubmitted});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            onSubmitted: onSubmitted,
            decoration: const InputDecoration(
              hintText: 'Search tools near you...',
              prefixIcon: Icon(Icons.search_rounded, color: AppTheme.primary),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Container(
          width: 54,
          height: 54,
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(Icons.tune_rounded, color: Colors.white),
        ),
      ],
    );
  }
}
