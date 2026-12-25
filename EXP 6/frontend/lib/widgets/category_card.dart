import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import 'net_image.dart';

class CategoryCard extends StatelessWidget {
  final String name;
  final String imageUrl;
  final IconData icon;
  final VoidCallback? onTap;
  const CategoryCard({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        width: 78,
        child: Column(
          children: [
            Container(
              width: 68,
              height: 68,
              padding: const EdgeInsets.all(2.5),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: AppTheme.primary, width: 2),
              ),
              child: ClipOval(
                child: NetImage(url: imageUrl, fallbackIcon: icon),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textDark),
            ),
          ],
        ),
      ),
    );
  }
}
