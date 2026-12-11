import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

class BottomPopup extends StatelessWidget {
  const BottomPopup({
    super.key,
    required this.title,
    required this.onAction,
    required this.child,
    this.actionLabel = 'Done',
    this.onClear,
    this.clearLabel = 'Clear',
  });

  final String title;
  final String actionLabel;
  final VoidCallback onAction;
  final Widget child;
  final VoidCallback? onClear;
  final String clearLabel;

  @override
  Widget build(BuildContext context) {
    return Material(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(24),
        side: const BorderSide(color: AppColors.accentColor1, width: 1.5),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 12),
          Container(
            width: 80,
            height: 4,
            decoration: BoxDecoration(
              color: AppColors.textSecondary.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.textSecondary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (onClear != null) ...[
                  OutlinedButton(
                    onPressed: onClear,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textSecondary,
                      side: const BorderSide(color: AppColors.accentColor1),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      minimumSize: const Size(0, 38),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(
                      clearLabel,
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        fontSize: 14,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
                TextButton(
                  onPressed: onAction,
                  style: TextButton.styleFrom(
                    backgroundColor: AppColors.accentColor1,
                    foregroundColor: AppColors.textSecondary,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    minimumSize: const Size(0, 38),
                    shape: const StadiumBorder(),
                  ),
                  child: Text(
                    actionLabel,
                    style: const TextStyle(fontFamily: 'Inter', fontSize: 14),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.accentColor1),
          child,
        ],
      ),
    );
  }
}
