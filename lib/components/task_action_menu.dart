import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum TaskAction {
  select,
  editTaskTitle,
  editDueDate,
  removeDueDate,
  editPriority,
  removePriority,
  moveToList,
  delete,
}

class TaskActionMenu {
  const TaskActionMenu._();

  static Future<TaskAction?> show({
    required BuildContext context,
    required BuildContext anchorContext,
    required bool hasDueDate,
    required bool hasPriority,
  }) {
    final renderObject = anchorContext.findRenderObject();
    if (renderObject is! RenderBox || !renderObject.hasSize) {
      return Future.value();
    }
    final anchorOffset = renderObject.localToGlobal(Offset.zero);
    final anchorRect = anchorOffset & renderObject.size;

    return showGeneralDialog<TaskAction>(
      context: context,
      barrierDismissible: true,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      barrierColor: Colors.transparent,
      transitionDuration: Duration.zero,
      pageBuilder: (context, animation, secondaryAnimation) => _TaskActionMenu(
        anchorRect: anchorRect,
        hasDueDate: hasDueDate,
        hasPriority: hasPriority,
      ),
    );
  }
}

class _TaskActionMenu extends StatelessWidget {
  const _TaskActionMenu({
    required this.anchorRect,
    required this.hasDueDate,
    required this.hasPriority,
  });

  final Rect anchorRect;
  final bool hasDueDate;
  final bool hasPriority;

  static const _horizontalMargin = 16.0;

  @override
  Widget build(BuildContext context) {
    final safePadding = MediaQuery.paddingOf(context);

    return Material(
      color: Colors.transparent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final menuWidth = math
              .min(228.0, constraints.maxWidth - 32)
              .toDouble();
          final textWidth = menuWidth - 64;
          double itemHeight(String label) =>
              _measureItemHeight(context, label, textWidth);
          final labels = <String>[
            'Select',
            'Edit task title',
            if (hasDueDate) 'Edit due date',
            if (hasDueDate) 'Remove due date',
            if (!hasDueDate) 'Add due date',
            if (hasPriority) 'Edit priority',
            if (hasPriority) 'Remove priority',
            if (!hasPriority) 'Add priority',
            'Move to list',
            'Delete',
          ];
          final desiredHeight = labels.fold<double>(39, (height, label) {
            return height + itemHeight(label);
          });
          final spaceAbove = anchorRect.top - safePadding.top - 8;
          final spaceBelow =
              constraints.maxHeight -
              safePadding.bottom -
              anchorRect.bottom -
              8;
          final maxLeft = constraints.maxWidth - menuWidth - _horizontalMargin;
          final left = anchorRect.left
              .clamp(_horizontalMargin, maxLeft)
              .toDouble();
          final fitsBelow = desiredHeight <= spaceBelow;
          final fitsAbove = desiredHeight <= spaceAbove;
          final openBelow =
              fitsBelow || (!fitsAbove && spaceBelow >= spaceAbove);
          final preferredTop = openBelow
              ? anchorRect.bottom + 8
              : anchorRect.top - desiredHeight - 8;
          final minTop = safePadding.top + 8;
          final maxTop = math.max(
            minTop,
            constraints.maxHeight - safePadding.bottom - desiredHeight - 8,
          );
          final top = preferredTop.clamp(minTop, maxTop).toDouble();

          return Stack(
            children: [
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => Navigator.of(context).pop(),
                ),
              ),
              Positioned(
                left: left,
                top: top,
                width: menuWidth,
                child: Material(
                  elevation: 12,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                    side: const BorderSide(
                      color: AppColors.accentColor1,
                      width: 1.5,
                    ),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildItem(
                        context,
                        TaskAction.select,
                        Icons.check_circle_outline,
                        'Select',
                        itemHeight('Select'),
                      ),
                      _divider(),
                      _buildItem(
                        context,
                        TaskAction.editTaskTitle,
                        Icons.edit_outlined,
                        'Edit task title',
                        itemHeight('Edit task title'),
                      ),
                      if (hasDueDate) ...[
                        _buildItem(
                          context,
                          TaskAction.editDueDate,
                          Icons.calendar_month_outlined,
                          'Edit due date',
                          itemHeight('Edit due date'),
                        ),
                        _buildItem(
                          context,
                          TaskAction.removeDueDate,
                          Icons.remove,
                          'Remove due date',
                          itemHeight('Remove due date'),
                        ),
                      ] else
                        _buildItem(
                          context,
                          TaskAction.editDueDate,
                          Icons.calendar_month_outlined,
                          'Add due date',
                          itemHeight('Add due date'),
                        ),
                      if (hasPriority) ...[
                        _buildItem(
                          context,
                          TaskAction.editPriority,
                          Icons.bar_chart_rounded,
                          'Edit priority',
                          itemHeight('Edit priority'),
                        ),
                        _buildItem(
                          context,
                          TaskAction.removePriority,
                          Icons.remove,
                          'Remove priority',
                          itemHeight('Remove priority'),
                        ),
                      ] else
                        _buildItem(
                          context,
                          TaskAction.editPriority,
                          Icons.bar_chart_rounded,
                          'Add priority',
                          itemHeight('Add priority'),
                        ),
                      _divider(),
                      _buildItem(
                        context,
                        TaskAction.moveToList,
                        Icons.drive_file_move_outline,
                        'Move to list',
                        itemHeight('Move to list'),
                      ),
                      _divider(),
                      _buildItem(
                        context,
                        TaskAction.delete,
                        Icons.delete_outline,
                        'Delete',
                        itemHeight('Delete'),
                        isDestructive: true,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  double _measureItemHeight(
    BuildContext context,
    String label,
    double textWidth,
  ) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: const TextStyle(fontFamily: 'Inter', fontSize: 16),
      ),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout(maxWidth: textWidth);
    return math.max(38.0, math.max(painter.height, 22) + 16).toDouble();
  }

  Widget _divider() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 6, horizontal: 14),
    child: Divider(height: 1, thickness: 1, color: AppColors.accentColor1),
  );

  Widget _buildItem(
    BuildContext context,
    TaskAction action,
    IconData icon,
    String label,
    double itemHeight, {
    bool isDestructive = false,
  }) => InkWell(
    onTap: () => Navigator.of(context).pop(action),
    child: ConstrainedBox(
      constraints: BoxConstraints(minHeight: itemHeight),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            Icon(
              icon,
              size: 22,
              color: isDestructive
                  ? AppColors.accentColor2
                  : AppColors.textSecondary,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: isDestructive
                      ? AppColors.accentColor2
                      : AppColors.textPrimary,
                  fontSize: 16,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
