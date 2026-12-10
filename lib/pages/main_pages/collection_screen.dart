import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../components/priority_picker_sheet.dart';
import '../../components/task_action_menu.dart';
import '../../data/local/models.dart';
import '../../data/local/task_repository.dart';
import 'new_task_page.dart';
import '../../theme/app_colors.dart';

enum CollectionView { today, tasks, lists }

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({
    super.key,
    required this.view,
    this.folderId,
    this.folderTitle,
    this.listId,
    this.listTitle,
  });

  final CollectionView view;
  final int? folderId;
  final String? folderTitle;
  final int? listId;
  final String? listTitle;

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  final _repository = TaskRepository();
  List<TaskSummary> _tasks = [];
  List<TaskList> _lists = [];
  final Set<int> _selectedTaskIds = {};
  bool _selectionMode = false;
  int? _activeMenuTaskId;
  bool _loading = true;
  static const _filterOptions = {
    CollectionView.today: ['Open', 'Completed'],
    CollectionView.tasks: ['All', 'Open', 'Upcoming', 'Done'],
  };

  late DateTime _selectedDate = DateTime.now();
  String _selectedFilter = '';

  @override
  void initState() {
    super.initState();
    _selectedFilter = _filterOptions[widget.view]?.first ?? '';
    _reload();
  }

  Future<void> _reload() async {
    if (mounted && !_loading) setState(() => _loading = true);

    if (widget.view == CollectionView.lists) {
      final lists = await _repository.getLists(folderId: widget.folderId);
      if (!mounted) return;
      setState(() {
        _lists = lists;
        _tasks = [];
        _loading = false;
      });
      return;
    }

    final filter = switch (_selectedFilter) {
      'Open' => TaskFilter.open,
      'Completed' || 'Done' => TaskFilter.completed,
      'Upcoming' => TaskFilter.upcoming,
      _ => TaskFilter.all,
    };
    final tasks = await _repository.getTaskSummaries(
      filter: filter,
      listId: widget.listId,
      dueOn: widget.view == CollectionView.today ? _selectedDate : null,
    );
    if (!mounted) return;
    setState(() {
      _tasks = tasks;
      _loading = false;
    });
  }

  String get _title => switch (widget.view) {
    CollectionView.today => 'Today',
    CollectionView.tasks => widget.listTitle ?? 'Tasks',
    CollectionView.lists => widget.folderTitle ?? 'Lists',
  };

  String get _formattedDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${_selectedDate.day} ${months[_selectedDate.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _CollectionTopBar(
                onSort: _showSortOptions,
                selectionMode: _selectionMode,
                selectedCount: _selectedTaskIds.length,
                onExitSelection: _exitSelectionMode,
              ),
              SizedBox(
                height: 12,
              ),
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 26),
                  itemCount: _scrollItemCount,
                  itemBuilder: _buildScrollItem,
                ),
              ),
              _CollectionBottomBar(
                view: widget.view,
                onNewTask: _createTask,
                onTalk: () => debugPrint('Talk'),
                onNewList: _createList,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeading() {
    if (widget.view == CollectionView.today) {
      return Row(
        children: [
          Text(_title, style: _headingStyle),
          const SizedBox(width: 12),
          Text(_formattedDate, style: _dateStyle),
          const Spacer(),
          _DateButton(icon: Icons.arrow_back, onTap: () => _changeDate(-1)),
          const SizedBox(width: 8),
          _DateButton(icon: Icons.calendar_month_outlined, onTap: _pickDate),
          const SizedBox(width: 8),
          _DateButton(icon: Icons.arrow_forward, onTap: () => _changeDate(1)),
        ],
      );
    }

    return Align(
      alignment: Alignment.centerLeft,
      child: Text(_title, style: _headingStyle),
    );
  }

  Widget _buildCategoryChips() {
    final options = _filterOptions[widget.view];
    if (options == null) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 12),
      child: SizedBox(
        height: 34,
        child: ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: options.length,
          separatorBuilder: (context, index) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final label = options[index];
            final selected = label == _selectedFilter;
            return _CategoryChip(
              label: label,
              selected: selected,
              onTap: () {
                setState(() {
                  _selectedFilter = label;
                  _selectionMode = false;
                  _selectedTaskIds.clear();
                });
                _reload();
              },
            );
          },
        ),
      ),
    );
  }

  int get _scrollItemCount {
    final contentCount = switch (widget.view) {
      CollectionView.today ||
      CollectionView.tasks => _loading || _tasks.isEmpty ? 3 : _tasks.length,
      CollectionView.lists => _loading || _lists.isEmpty ? 3 : _lists.length,
    };
    return 1 + 1 + contentCount;
  }

  Widget _buildScrollItem(BuildContext context, int itemIndex) {
    if (itemIndex == 0) return _buildHeading();

    var contentIndex = itemIndex - 1;
    if (contentIndex == 0) return _buildCategoryChips();
    contentIndex--;

    switch (widget.view) {
      case CollectionView.today:
        if (_loading || _tasks.isEmpty) {
          return _SkeletonRow(variant: contentIndex, isPulsing: _loading);
        }
        return _buildTaskRow(_tasks[contentIndex]);
      case CollectionView.tasks:
        if (_loading || _tasks.isEmpty) {
          return _SkeletonRow(variant: contentIndex, isPulsing: _loading);
        }
        return _buildTaskRow(_tasks[contentIndex]);
      case CollectionView.lists:
        if (_loading || _lists.isEmpty) {
          return _SkeletonRow(variant: contentIndex, isPulsing: _loading);
        }
        final list = _lists[contentIndex];
        return _ListRow(
          icon: '📋',
          title: list.title,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (context) => CollectionScreen(
                view: CollectionView.tasks,
                listId: list.id,
                listTitle: list.title,
              ),
            ),
          ),
        );
    }
  }

  Widget _buildTaskRow(TaskSummary task) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: _TaskRow(
        title: task.title,
        category: task.listTitle ?? 'No list',
        completed: task.isCompleted,
        selectionMode: _selectionMode,
        selected: _selectedTaskIds.contains(task.id),
        menuOpen: _activeMenuTaskId == task.id,
        onToggle: () async {
          if (_selectionMode) {
            setState(() {
              if (!_selectedTaskIds.add(task.id)) {
                _selectedTaskIds.remove(task.id);
              }
            });
          } else {
            await _repository.setTaskCompleted(task.id, !task.isCompleted);
            await _reload();
          }
        },
        onLongPress: (anchorContext) =>
            _showTaskActionMenu(task, anchorContext),
      ),
    );
  }

  void _exitSelectionMode() {
    setState(() {
      _selectionMode = false;
      _selectedTaskIds.clear();
    });
  }

  Future<void> _showTaskActionMenu(
    TaskSummary task,
    BuildContext anchorContext,
  ) async {
    setState(() => _activeMenuTaskId = task.id);
    final action = await TaskActionMenu.show(
      context: context,
      anchorContext: anchorContext,
      hasDueDate: task.dueDate != null,
      hasPriority: task.priority != null,
    );
    if (!mounted) return;
    setState(() => _activeMenuTaskId = null);
    if (action == null) return;

    switch (action) {
      case TaskAction.select:
        setState(() {
          _selectionMode = true;
          _selectedTaskIds.add(task.id);
        });
        break;
      case TaskAction.editDueDate:
        final dueDate = await showDatePicker(
          context: context,
          initialDate: task.dueDate ?? DateTime.now(),
          firstDate: DateTime(2000),
          lastDate: DateTime(2100),
        );
        if (dueDate != null) {
          await _repository.setTaskDueDate(task.id, dueDate);
          await _reload();
        }
        break;
      case TaskAction.removeDueDate:
        await _repository.setTaskDueDate(task.id, null);
        await _reload();
        break;
      case TaskAction.editPriority:
        final priority = await _choosePriority(task.priority);
        if (priority != null) {
          await _repository.setTaskPriority(task.id, priority);
          await _reload();
        }
        break;
      case TaskAction.removePriority:
        await _repository.setTaskPriority(task.id, null);
        await _reload();
        break;
      case TaskAction.moveToList:
        final target = await _chooseTaskList();
        if (target != null) {
          await _repository.moveTaskToList(task.id, target.id);
          await _reload();
        }
        break;
    }
  }

  Future<TaskPriority?> _choosePriority(TaskPriority? current) =>
      PriorityPickerSheet.show(context, initialPriority: current);

  Future<_TaskListTarget?> _chooseTaskList() async {
    final lists = await _repository.getLists();
    if (!mounted) return null;
    if (lists.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Create a list before moving this task.')),
      );
      return null;
    }
    return showDialog<_TaskListTarget>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Move to list'),
        children: [
          SimpleDialogOption(
            onPressed: () => Navigator.pop(
              dialogContext,
              const _TaskListTarget(null),
            ),
            child: const Text('No list'),
          ),
          for (final list in lists)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(
                dialogContext,
                _TaskListTarget(list.id),
              ),
              child: Text(list.title),
            ),
        ],
      ),
    );
  }

  Future<void> _createTask() async {
    await Navigator.of(context).push(
      NewTaskPage.route(listId: widget.listId, folderId: widget.folderId),
    );
    await _reload();
  }

  Future<void> _createList() async {
    final titleController = TextEditingController();
    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('New list'),
        content: TextField(
          controller: titleController,
          autofocus: true,
          decoration: const InputDecoration(labelText: 'List name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Create'),
          ),
        ],
      ),
    );
    if (shouldSave == true && titleController.text.trim().isNotEmpty) {
      await _repository.createList(
        title: titleController.text,
        folderId: widget.folderId,
      );
      await _reload();
    }
    titleController.dispose();
  }

  void _changeDate(int days) {
    setState(() => _selectedDate = _selectedDate.add(Duration(days: days)));
    _reload();
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      builder: (context, child) => Theme(
        data: Theme.of(context).copyWith(
          colorScheme: const ColorScheme.dark(
            primary: AppColors.darkButtonBackground,
            onPrimary: AppColors.textPrimary,
            surface: AppColors.accentColor1,
            onSurface: AppColors.textPrimary,
          ),
        ),
        child: child!,
      ),
    );
    if (selected != null && mounted) {
      setState(() => _selectedDate = selected);
      _reload();
    }
  }

  void _showSortOptions() => debugPrint('Sort options for $_title');
}

class _TaskListTarget {
  const _TaskListTarget(this.id);

  final int? id;
}

const _headingStyle = TextStyle(
  fontFamily: 'Montaga',
  color: AppColors.textPrimary,
  fontSize: 40,
  fontWeight: FontWeight.w600,
  height: 1.1,
);

const _dateStyle = TextStyle(
  fontFamily: 'Inter',
  color: AppColors.textSecondary,
  fontSize: 18,
  fontWeight: FontWeight.w600,
);

class _CollectionTopBar extends StatelessWidget {
  const _CollectionTopBar({
    required this.onSort,
    required this.selectionMode,
    required this.selectedCount,
    required this.onExitSelection,
  });

  final VoidCallback onSort;
  final bool selectionMode;
  final int selectedCount;
  final VoidCallback onExitSelection;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          if (selectionMode) ...[
            IconButton(
              onPressed: onExitSelection,
              icon: const Icon(Icons.close, size: 22),
              style: IconButton.styleFrom(
                foregroundColor: AppColors.textSecondary,
                padding: EdgeInsets.zero,
                minimumSize: const Size(40, 40),
                maximumSize: const Size(40, 40),
                side: const BorderSide(
                  color: AppColors.inputBorder,
                  width: 1.5,
                ),
                shape: const CircleBorder(),
              ),
            ),
            const SizedBox(width: 12),
            Text(
              '$selectedCount selected',
              style: const TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ] else ...[
            _DateButton(
              icon: Icons.chevron_left,
              onTap: () => Navigator.pop(context),
            ),
            const Spacer(),
            IconButton(
              onPressed: onSort,
              icon: const Icon(Icons.filter_list_rounded, size: 24),
              style: IconButton.styleFrom(
                backgroundColor: AppColors.accentColor1,
                foregroundColor: AppColors.textSecondary,
                padding: EdgeInsets.zero,
                minimumSize: const Size(40, 40),
                maximumSize: const Size(40, 40),
                shape: const CircleBorder(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _DateButton extends StatelessWidget {
  const _DateButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => IconButton(
    onPressed: onTap,
    icon: Icon(icon, size: 28),
    style: IconButton.styleFrom(
      backgroundColor: AppColors.accentColor1,
      foregroundColor: AppColors.textSecondary,
      padding: EdgeInsets.zero,
      minimumSize: const Size(40, 40),
      maximumSize: const Size(40, 40),
      shape: const CircleBorder(),
    ),
  );
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: selected ? AppColors.darkButtonBackground : AppColors.accentColor1,
    shape: StadiumBorder(
      side: BorderSide(
        color: selected
            ? AppColors.darkButtonBackground
            : AppColors.inputBorder,
        width: 1.5,
      ),
    ),
    child: InkWell(
      onTap: onTap,
      customBorder: const StadiumBorder(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 15),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontFamily: 'Inter',
              color: selected ? AppColors.textPrimary : AppColors.textSecondary,
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    ),
  );
}

class _SkeletonRow extends StatefulWidget {
  const _SkeletonRow({required this.variant, required this.isPulsing});

  final int variant;
  final bool isPulsing;

  @override
  State<_SkeletonRow> createState() => _SkeletonRowState();
}

class _SkeletonRowState extends State<_SkeletonRow>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  late final Animation<double> _opacity = Tween<double>(
    begin: 0.3,
    end: 0.8,
  ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));

  @override
  void initState() {
    super.initState();
    if (widget.isPulsing) _controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(covariant _SkeletonRow oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isPulsing && !oldWidget.isPulsing) {
      _controller.repeat(reverse: true);
    } else if (!widget.isPulsing && oldWidget.isPulsing) {
      _controller.stop();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _opacity,
    builder: (context, child) => Opacity(
      opacity: widget.isPulsing ? _opacity.value : 0.5,
      child: child,
    ),
    child: SizedBox(
      height: 48,
      child: Row(
        children: [
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              border: Border.all(color: const Color(0x35A09FB1), width: 3),
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: CustomPaint(painter: _SkeletonLinePainter(widget.variant)),
          ),
        ],
      ),
    ),
  );
}

class _SkeletonLinePainter extends CustomPainter {
  const _SkeletonLinePainter(this.variant);

  final int variant;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x309C9BAB)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final scaleX = size.width * 0.72 / 210;
    const scaleY = 0.8;
    canvas.save();
    canvas.translate(0, (size.height - 40 * scaleY) / 2);
    canvas.scale(scaleX, scaleY);
    final path = Path();
    if (variant == 0) {
      path
        ..moveTo(2, 24)
        ..quadraticBezierTo(18, 5, 34, 18)
        ..quadraticBezierTo(42, 24, 50, 15)
        ..lineTo(40, 33)
        ..quadraticBezierTo(63, 19, 84, 19)
        ..lineTo(200, 9);
    } else if (variant == 1) {
      path
        ..moveTo(2, 23)
        ..quadraticBezierTo(18, 4, 34, 19)
        ..lineTo(12, 34)
        ..quadraticBezierTo(40, 19, 54, 12)
        ..quadraticBezierTo(69, 4, 83, 17)
        ..quadraticBezierTo(102, 32, 128, 27)
        ..quadraticBezierTo(152, 21, 200, 24);
    } else {
      path
        ..moveTo(2, 22)
        ..quadraticBezierTo(20, 6, 35, 18)
        ..lineTo(16, 34)
        ..quadraticBezierTo(45, 19, 58, 14)
        ..quadraticBezierTo(71, 8, 84, 19)
        ..lineTo(200, 17);
    }
    canvas.drawPath(path, paint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _SkeletonLinePainter oldDelegate) =>
      oldDelegate.variant != variant;
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.title,
    required this.category,
    required this.completed,
    required this.selectionMode,
    required this.selected,
    required this.menuOpen,
    required this.onToggle,
    required this.onLongPress,
  });

  final String title;
  final String category;
  final bool completed;
  final bool selectionMode;
  final bool selected;
  final bool menuOpen;
  final VoidCallback onToggle;
  final ValueChanged<BuildContext> onLongPress;

  @override
  Widget build(BuildContext context) => Material(
    color: (selectionMode && selected) || menuOpen
        ? const Color(0x55444358)
        : Colors.transparent,
    borderRadius: BorderRadius.circular(12),
    child: InkWell(
      onTap: onToggle,
      onLongPress: () => onLongPress(context),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 2),
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: (selectionMode ? selected : completed)
                    ? AppColors.darkButtonBackground
                    : null,
                border: Border.all(color: AppColors.inputBorder, width: 1.6),
                shape: selectionMode ? BoxShape.circle : BoxShape.rectangle,
                borderRadius: selectionMode ? null : BorderRadius.circular(8),
              ),
              child: (selectionMode ? selected : completed)
                  ? const Icon(
                      Icons.check,
                      size: 16,
                      color: AppColors.textPrimary,
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.textPrimary,
                      fontSize: 18,
                      height: 1.45,
                      decoration: completed ? TextDecoration.lineThrough : null,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    category,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _ListRow extends StatelessWidget {
  const _ListRow({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  final String icon;
  final String title;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: SizedBox(
      height: 58,
      child: Row(
        children: [
          Text(icon, style: const TextStyle(fontSize: 20)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textPrimary,
                fontSize: 18,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _CollectionBottomBar extends StatelessWidget {
  const _CollectionBottomBar({
    required this.view,
    required this.onNewTask,
    required this.onTalk,
    required this.onNewList,
  });

  final CollectionView view;
  final VoidCallback onNewTask;
  final VoidCallback onTalk;
  final VoidCallback onNewList;

  @override
  Widget build(BuildContext context) {
    final isLists = view == CollectionView.lists;
    final showTalk = view == CollectionView.today;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.accentColor1, width: 1),
        ),
      ),
      child: Row(
        children: [
          _BottomAction(
            icon: isLists ? Icons.playlist_add : Icons.add,
            label: isLists ? 'List' : 'New task',
            onTap: isLists ? onNewList : onNewTask,
            prominent: true,
          ),
          if (showTalk) ...[
            const SizedBox(width: 10),
            _BottomAction(
              icon: Icons.graphic_eq,
              label: 'Talk',
              onTap: onTalk,
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomAction extends StatelessWidget {
  const _BottomAction({
    required this.icon,
    required this.label,
    required this.onTap,
    this.prominent = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool prominent;

  @override
  Widget build(BuildContext context) => Material(
    color: prominent ? AppColors.darkButtonBackground : AppColors.accentColor1,
    borderRadius: BorderRadius.circular(28),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(28),
      child: SizedBox(
        height: 40,
        child: Padding(
          padding: const EdgeInsets.only(left: 12, right: 16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: prominent
                    ? AppColors.darkButtonForeground
                    : AppColors.textSecondary,
                size: 23,
              ),
              const SizedBox(width: 4),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: prominent
                      ? AppColors.darkButtonForeground
                      : AppColors.textSecondary,
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
