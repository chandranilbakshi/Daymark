import 'package:material_ui/material_ui.dart';

import 'bottom_popup.dart';
import '../data/local/models.dart';
import '../theme/app_colors.dart';

class PriorityPickerSheet extends StatefulWidget {
  const PriorityPickerSheet({super.key, this.initialPriority});

  final TaskPriority? initialPriority;

  static Future<TaskPriority?> show(
    BuildContext context, {
    TaskPriority? initialPriority,
  }) {
    return showModalBottomSheet<TaskPriority>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black54,
      builder: (context) => Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          0,
          16,
          MediaQuery.viewPaddingOf(context).bottom + 12,
        ),
        child: PriorityPickerSheet(initialPriority: initialPriority),
      ),
    );
  }

  @override
  State<PriorityPickerSheet> createState() => _PriorityPickerSheetState();
}

class _PriorityPickerSheetState extends State<PriorityPickerSheet> {
  static const _options =
      <
        ({
          TaskPriority priority,
          String label,
          IconData icon,
          Color color,
          int shortcut,
        })
      >[
        (
          priority: TaskPriority.high,
          label: 'High',
          icon: Icons.signal_cellular_alt_rounded,
          color: Color(0xFFE74A54),
          shortcut: 1,
        ),
        (
          priority: TaskPriority.medium,
          label: 'Medium',
          icon: Icons.signal_cellular_alt_2_bar_rounded,
          color: Color(0xFF8982E8),
          shortcut: 2,
        ),
        (
          priority: TaskPriority.low,
          label: 'Low',
          icon: Icons.signal_cellular_alt_1_bar_rounded,
          color: Color(0xFF3B9AE8),
          shortcut: 3,
        ),
      ];

  late TaskPriority? _selectedPriority = widget.initialPriority;

  @override
  Widget build(BuildContext context) {
    return BottomPopup(
      title: 'Set priority',
      onAction: () => Navigator.of(context).pop(_selectedPriority),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final option in _options)
            _PriorityOptionRow(
              label: option.label,
              icon: option.icon,
              color: option.color,
              shortcut: option.shortcut,
              selected: option.priority == _selectedPriority,
              onTap: () => setState(() => _selectedPriority = option.priority),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}

class _PriorityOptionRow extends StatelessWidget {
  const _PriorityOptionRow({
    required this.label,
    required this.icon,
    required this.color,
    required this.shortcut,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final Color color;
  final int shortcut;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
    child: Material(
      color: selected ? AppColors.accentColor1 : Colors.transparent,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: SizedBox(
          height: 40,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.textPrimary,
                      fontSize: 16,
                    ),
                  ),
                ),
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.accentColor1,
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    '$shortcut',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.textSecondary,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
