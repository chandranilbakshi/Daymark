import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../data/local/models.dart';
import '../theme/app_colors.dart';
import 'bottom_popup.dart';

class MoveToListSelection {
  const MoveToListSelection(this.listId);

  final int? listId;
}

class MoveToListSheet extends StatefulWidget {
  const MoveToListSheet({
    super.key,
    required this.lists,
    this.initialListId,
  });

  final List<TaskList> lists;
  final int? initialListId;

  static Future<MoveToListSelection?> show(
    BuildContext context, {
    required List<TaskList> lists,
    int? initialListId,
  }) {
    return showModalBottomSheet<MoveToListSelection>(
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
        child: MoveToListSheet(
          lists: lists,
          initialListId: initialListId,
        ),
      ),
    );
  }

  @override
  State<MoveToListSheet> createState() => _MoveToListSheetState();
}

class _MoveToListSheetState extends State<MoveToListSheet> {
  late int? _selectedListId = widget.initialListId;

  @override
  Widget build(BuildContext context) {
    final rowCount = widget.lists.length + 1;
    final maxPopupHeight = MediaQuery.sizeOf(context).height * 0.8;
    const popupChromeHeight = 83.0;
    final shouldScroll = rowCount * 40.0 + popupChromeHeight >= maxPopupHeight;
    final listViewportHeight = math.max(
      0.0,
      maxPopupHeight - popupChromeHeight,
    ).toDouble();

    Widget buildRow(int index) {
      if (index == 0) {
        return _ListChoiceRow(
          title: 'No list',
          icon: Icons.remove_circle_outline,
          selected: _selectedListId == null,
          onTap: () => setState(() => _selectedListId = null),
        );
      }
      final list = widget.lists[index - 1];
      return _ListChoiceRow(
        title: list.title,
        icon: Icons.list_alt_outlined,
        selected: _selectedListId == list.id,
        onTap: () => setState(() => _selectedListId = list.id),
      );
    }

    final child = Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: shouldScroll
          ? SizedBox(
              height: listViewportHeight,
              child: ListView.builder(
                itemCount: rowCount,
                itemBuilder: (context, index) => buildRow(index),
              ),
            )
          : Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var index = 0; index < rowCount; index++) buildRow(index),
              ],
            ),
    );

    final popup = BottomPopup(
      title: 'Move to list',
      onAction: () => Navigator.of(context).pop(
        MoveToListSelection(_selectedListId),
      ),
      child: child,
    );
    return shouldScroll
        ? SizedBox(height: maxPopupHeight, child: popup)
        : popup;
  }
}

class _ListChoiceRow extends StatelessWidget {
  const _ListChoiceRow({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.accentColor1 : Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 40,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Icon(icon, color: AppColors.textSecondary, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                ),
              ),
              if (selected)
                const Icon(
                  Icons.check,
                  color: AppColors.textPrimary,
                  size: 18,
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
