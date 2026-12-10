import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

enum TaskAction {
  select,
  editDueDate,
  removeDueDate,
  editPriority,
  removePriority,
  moveToList,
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

  static const _itemHeight = 48.0;
  static const _horizontalMargin = 16.0;

  @override
  Widget build(BuildContext context) {
    final actionCount = _actionCount;
    final dividerCount = 2;
    final desiredHeight = actionCount * _itemHeight + dividerCount * 13;
    final safePadding = MediaQuery.paddingOf(context);

    return Material(
      color: Colors.transparent,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final spaceAbove = anchorRect.top - safePadding.top - 8;
          final spaceBelow =
              constraints.maxHeight -
              safePadding.bottom -
              anchorRect.bottom -
              8;
          final openBelow = spaceBelow >= spaceAbove;
          final availableHeight = math
              .max(spaceAbove, spaceBelow)
              .clamp(120.0, constraints.maxHeight - safePadding.vertical)
              .toDouble();
          final menuHeight = math
              .min(desiredHeight, availableHeight)
              .toDouble();
          final menuWidth = math
              .min(288.0, constraints.maxWidth - 32)
              .toDouble();
          final maxLeft = constraints.maxWidth - menuWidth - _horizontalMargin;
          final left = anchorRect.left
              .clamp(_horizontalMargin, maxLeft)
              .toDouble();
          final preferredTop = openBelow
              ? anchorRect.bottom + 8
              : anchorRect.top - menuHeight - 8;
          final top = preferredTop
              .clamp(
                safePadding.top + 8,
                constraints.maxHeight - safePadding.bottom - menuHeight - 8,
              )
              .toDouble();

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
                height: menuHeight,
                child: Material(
                  color: AppColors.background,
                  elevation: 12,
                  clipBehavior: Clip.antiAlias,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: AppColors.accentColor1),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildItem(
                          context,
                          TaskAction.select,
                          Icons.check_circle_outline,
                          'Select',
                        ),
                        _divider(),
                        if (hasDueDate) ...[
                          _buildItem(
                            context,
                            TaskAction.editDueDate,
                            Icons.calendar_month_outlined,
                            'Edit due date',
                          ),
                          _buildItem(
                            context,
                            TaskAction.removeDueDate,
                            Icons.remove,
                            'Remove due date',
                          ),
                        ] else
                          _buildItem(
                            context,
                            TaskAction.editDueDate,
                            Icons.calendar_month_outlined,
                            'Add due date',
                          ),
                        if (hasPriority) ...[
                          _buildItem(
                            context,
                            TaskAction.editPriority,
                            Icons.bar_chart_rounded,
                            'Edit priority',
                          ),
                          _buildItem(
                            context,
                            TaskAction.removePriority,
                            Icons.remove,
                            'Remove priority',
                          ),
                        ] else
                          _buildItem(
                            context,
                            TaskAction.editPriority,
                            Icons.bar_chart_rounded,
                            'Add priority',
                          ),
                        _divider(),
                        _buildItem(
                          context,
                          TaskAction.moveToList,
                          Icons.drive_file_move_outline,
                          'Move to list',
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  int get _actionCount => 4 + (hasDueDate ? 1 : 0) + (hasPriority ? 1 : 0);

  Widget _divider() => const Padding(
    padding: EdgeInsets.symmetric(vertical: 6, horizontal: 14),
    child: Divider(height: 1, thickness: 1, color: AppColors.accentColor1),
  );

  Widget _buildItem(
    BuildContext context,
    TaskAction action,
    IconData icon,
    String label,
  ) => InkWell(
    onTap: () => Navigator.of(context).pop(action),
    child: SizedBox(
      height: _itemHeight,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: [
            Icon(icon, size: 19, color: AppColors.textSecondary),
            const SizedBox(width: 14),
            Expanded(
              child: Text(
                label,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: AppColors.textPrimary,
                  fontSize: 15,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
