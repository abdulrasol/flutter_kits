import 'package:material_ui/material_ui.dart';

/// A rounded, tappable pill field showing a label above a value with a
/// trailing icon — used for date/time pickers and other tap-to-edit fields.
class InputClickableField extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final String? placeholder;
  final double? iconSize;
  final double height;

  const InputClickableField({
    super.key,
    required this.title,
    required this.value,
    required this.icon,
    required this.onTap,
    this.placeholder,
    this.iconSize,
    this.height = 46,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isEmpty = value.isEmpty;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        // A floor, not a fixed height — the title+value Text pair below
        // auto-scales with the app's font-size setting (see
        // core/settings/app_settings_provider.dart), and a tight height
        // clipped/overflowed that text once it needed more room than the
        // default scale ever did.
        constraints: BoxConstraints(minHeight: height),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(height / 2),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (title.isNotEmpty)
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: cs.onSurfaceVariant.withValues(alpha: 0.8),
                        fontSize: 12,
                      ),
                    ),
                  Text(
                    isEmpty ? (placeholder ?? title) : value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: isEmpty
                          ? cs.onSurfaceVariant.withValues(alpha: 0.5)
                          : cs.onSurface,
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              icon,
              color: cs.onSurfaceVariant.withValues(alpha: 0.5),
              size: iconSize,
            ),
          ],
        ),
      ),
    );
  }
}
