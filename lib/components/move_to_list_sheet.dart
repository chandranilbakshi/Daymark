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
  final _searchController = TextEditingController();
  late int? _selectedListId = widget.initialListId;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final query = _searchController.text.trim().toLowerCase();
    final filteredLists = widget.lists
        .where((list) => list.title.toLowerCase().contains(query))
        .toList();
    final rowCount = filteredLists.length + 1;
    final listHeight = math.min(320.0, rowCount * 50.0);

    return BottomPopup(
      title: 'Move to list',
      onAction: () => Navigator.of(context).pop(
        MoveToListSelection(_selectedListId),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            child: Row(
              children: [
                const Icon(
                  Icons.search,
                  color: AppColors.textSecondary,
                  size: 20,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.textPrimary,
                      fontSize: 16,
                    ),
                    decoration: const InputDecoration(
                      hintText: 'Search...',
                      hintStyle: TextStyle(color: AppColors.textSecondary),
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                      border: InputBorder.none,
                    ),
                  ),
                ),
                if (_searchController.text.isNotEmpty)
                  IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close, size: 18),
                    color: AppColors.textSecondary,
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.accentColor1),
          SizedBox(
            height: listHeight,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(vertical: 6),
              itemCount: rowCount,
              separatorBuilder: (context, index) => const SizedBox(height: 2),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return _ListChoiceRow(
                    title: 'No list',
                    icon: Icons.remove_circle_outline,
                    selected: _selectedListId == null,
                    onTap: () => setState(() => _selectedListId = null),
                  );
                }
                final list = filteredLists[index - 1];
                return _ListChoiceRow(
                  title: list.title,
                  icon: Icons.list_alt_outlined,
                  selected: _selectedListId == list.id,
                  onTap: () => setState(() => _selectedListId = list.id),
                );
              },
            ),
          ),
        ],
      ),
    );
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
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 10),
    child: Material(
      color: selected ? AppColors.accentColor1 : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 46,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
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
    ),
  );
}
