import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

/// Real network photo with a loading spinner and an icon fallback.
class NetImage extends StatelessWidget {
  final String url;
  final IconData fallbackIcon;
  final BoxFit fit;

  const NetImage({
    super.key,
    required this.url,
    this.fallbackIcon = Icons.handyman_outlined,
    this.fit = BoxFit.cover,
  });

  @override
  Widget build(BuildContext context) {
    return Image.network(
      url,
      fit: fit,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return Container(
          color: AppTheme.primaryLight,
          alignment: Alignment.center,
          child: const SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
                strokeWidth: 2.5, color: AppTheme.primary),
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) => Container(
        color: AppTheme.primaryLight,
        alignment: Alignment.center,
        child: Icon(fallbackIcon, size: 38, color: AppTheme.primary),
      ),
    );
  }
}
