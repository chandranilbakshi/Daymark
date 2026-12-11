import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../components/due_date_picker_sheet.dart';
import '../../components/move_to_list_sheet.dart';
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
  final _taskTitleController = TextEditingController();
  final _taskTitleFocusNode = FocusNode();
  List<TaskSummary> _tasks = [];
  List<TaskList> _lists = [];
  final Set<int> _selectedTaskIds = {};
  bool _selectionMode = false;
  int? _activeMenuTaskId;
  int? _editingTaskId;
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

  @override
  void dispose() {
    _taskTitleController.dispose();
    _taskTitleFocusNode.dispose();
    super.dispose();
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
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(_title, style: _headingStyle),
          const SizedBox(width: 8),
          Text(_formattedDate, style: _dateStyle),
          const Spacer(),
          _DateButton(
            icon: Icons.arrow_back,
            onTap: () => _changeDate(-1),
            buttonHorizontalOffset: 8,
          ),
          IconButton(
            onPressed: _pickDate,
            icon: const Icon(Icons.calendar_month_outlined, size: 18),
            style: IconButton.styleFrom(
              foregroundColor: AppColors.textSecondary,
              padding: EdgeInsets.zero,
              shape: const CircleBorder(),
            ),
          ),
          _DateButton(
            icon: Icons.arrow_forward,
            onTap: () => _changeDate(1),
            buttonHorizontalOffset: -8,
          ),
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
        list: task.listTitle,
        priority: task.priority,
        dueDate: task.dueDate,
        completed: task.isCompleted,
        selectionMode: _selectionMode,
        selected: _selectedTaskIds.contains(task.id),
        menuOpen: _activeMenuTaskId == task.id,
        isEditing: _editingTaskId == task.id,
        editController: _taskTitleController,
        editFocusNode: _taskTitleFocusNode,
        onTitleSubmitted: (title) => _saveTaskTitle(task, title),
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

  void _startEditingTask(TaskSummary task) {
    setState(() {
      _editingTaskId = task.id;
      _taskTitleController.value = TextEditingValue(
        text: task.title,
        selection: TextSelection.collapsed(offset: task.title.length),
      );
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _editingTaskId == task.id) {
        _taskTitleFocusNode.requestFocus();
      }
    });
  }

  Future<void> _saveTaskTitle(TaskSummary task, String value) async {
    final title = value.trim();
    if (title.isNotEmpty && title != task.title) {
      try {
        await _repository.updateTaskTitle(task.id, title);
      } catch (_) {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not update the task title.')),
        );
        return;
      }
    }
    if (!mounted) return;
    setState(() => _editingTaskId = null);
    _taskTitleFocusNode.unfocus();
    await _reload();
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
      case TaskAction.editTaskTitle:
        _startEditingTask(task);
        break;
      case TaskAction.editDueDate:
        final selection = await DueDatePickerSheet.show(
          context,
          initialDateTime: task.dueDate,
        );
        if (selection != null) {
          await _repository.setTaskDueDate(
            task.id,
            selection.cleared ? null : selection.dateTime,
          );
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
        final target = await _chooseTaskList(task);
        if (target != null) {
          await _repository.moveTaskToList(task.id, target.listId);
          await _reload();
        }
        break;
      case TaskAction.delete:
        await _repository.deleteTask(task.id);
        if (!mounted) return;
        setState(() {
          _selectedTaskIds.remove(task.id);
          if (_selectedTaskIds.isEmpty) _selectionMode = false;
        });
        await _reload();
        break;
    }
  }

  Future<TaskPriority?> _choosePriority(TaskPriority? current) =>
      PriorityPickerSheet.show(context, initialPriority: current);

  Future<MoveToListSelection?> _chooseTaskList(TaskSummary task) async {
    final lists = await _repository.getLists();
    if (!mounted) return null;
    return MoveToListSheet.show(
      context,
      lists: lists,
      initialListId: task.listId,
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
          IconButton(
            onPressed: selectionMode
                ? onExitSelection
                : () => Navigator.pop(context),
            icon: Icon(
              selectionMode ? Icons.close : Icons.chevron_left,
              size: selectionMode ? 22 : 28,
            ),
            style: IconButton.styleFrom(
              backgroundColor: AppColors.accentColor1,
              foregroundColor: AppColors.textSecondary,
              padding: EdgeInsets.zero,
              minimumSize: const Size(40, 40),
              maximumSize: const Size(40, 40),
              shape: const CircleBorder(),
            ),
          ),
          if (selectionMode) ...[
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
  const _DateButton({
    required this.icon,
    required this.onTap,
    this.buttonHorizontalOffset = 0,
  });

  final IconData icon;
  final VoidCallback onTap;
  final double buttonHorizontalOffset;

  @override
  Widget build(BuildContext context) => Transform.translate(
    offset: Offset(buttonHorizontalOffset, 0),
    child: IconButton(
      onPressed: onTap,
      icon: Icon(icon, size: 22),
      style: IconButton.styleFrom(
        backgroundColor: AppColors.accentColor1,
        foregroundColor: AppColors.textSecondary,
        padding: EdgeInsets.zero,
        minimumSize: const Size(36, 36),
        maximumSize: const Size(36, 36),
        shape: const CircleBorder(),
      ),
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
    required this.list,
    required this.priority,
    required this.dueDate,
    required this.completed,
    required this.selectionMode,
    required this.selected,
    required this.menuOpen,
    required this.isEditing,
    required this.editController,
    required this.editFocusNode,
    required this.onToggle,
    required this.onLongPress,
    required this.onTitleSubmitted,
  });

  final String title;
  final String? list;
  final TaskPriority? priority;
  final DateTime? dueDate;
  final bool completed;
  final bool selectionMode;
  final bool selected;
  final bool menuOpen;
  final bool isEditing;
  final TextEditingController editController;
  final FocusNode editFocusNode;
  final VoidCallback onToggle;
  final ValueChanged<BuildContext> onLongPress;
  final ValueChanged<String> onTitleSubmitted;

  String _dueDateLabel(BuildContext context) {
    final date = dueDate!;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(date.year, date.month, date.day);
    final tomorrow = today.add(const Duration(days: 1));
    final localizations = MaterialLocalizations.of(context);

    final label = dueDay == today
        ? 'Today'
        : dueDay == tomorrow
        ? 'Tomorrow'
        : localizations.formatMediumDate(date);
    if (date.hour == 0 && date.minute == 0) return label;
    return '$label, ${localizations.formatTimeOfDay(TimeOfDay.fromDateTime(date))}';
  }

  @override
  Widget build(BuildContext context) => Material(
    color: (selectionMode && selected) || menuOpen
        ? const Color(0x55444358)
        : Colors.transparent,
    borderRadius: BorderRadius.circular(6),
    child: InkWell(
      onTap: isEditing ? null : onToggle,
      onLongPress: isEditing ? null : () => onLongPress(context),
      borderRadius: BorderRadius.circular(6),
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
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (priority != null) ...[
                    Icon(
                      _priorityIcon(priority!),
                      color: _priorityColor(priority!),
                      size: 22,
                    ),
                    const SizedBox(width: 4),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isEditing)
                          TextField(
                            controller: editController,
                            focusNode: editFocusNode,
                            autofocus: true,
                            maxLines: 1,
                            textInputAction: TextInputAction.done,
                            onSubmitted: onTitleSubmitted,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              height: 1.45,
                              decoration: completed
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                            cursorColor: AppColors.textPrimary,
                            decoration: const InputDecoration(
                              isDense: true,
                              contentPadding: EdgeInsets.zero,
                              border: InputBorder.none,
                            ),
                          )
                        else
                          Text(
                            title,
                            style: TextStyle(
                              fontFamily: 'Inter',
                              color: AppColors.textPrimary,
                              fontSize: 16,
                              height: 1.45,
                              decoration: completed
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        if (dueDate != null || (list?.isNotEmpty ?? false)) ...[
                          const SizedBox(height: 4),
                          Wrap(
                            spacing: 12,
                            runSpacing: 4,
                            children: [
                              if (dueDate != null)
                                _TaskMetadataItem(
                                  icon: Icons.calendar_month_outlined,
                                  label: _dueDateLabel(context),
                                ),
                              if (list?.isNotEmpty ?? false)
                                _TaskMetadataItem(
                                  icon: Icons.list_alt_outlined,
                                  label: list!,
                                ),
                            ],
                          ),
                        ],
                      ],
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

IconData _priorityIcon(TaskPriority priority) => switch (priority) {
  TaskPriority.high => Icons.signal_cellular_alt_rounded,
  TaskPriority.medium => Icons.signal_cellular_alt_2_bar_rounded,
  TaskPriority.low => Icons.signal_cellular_alt_1_bar_rounded,
};

Color _priorityColor(TaskPriority priority) => switch (priority) {
  TaskPriority.high => const Color(0xFFE74A54),
  TaskPriority.medium => const Color(0xFF8982E8),
  TaskPriority.low => const Color(0xFF3B9AE8),
};

class _TaskMetadataItem extends StatelessWidget {
  const _TaskMetadataItem({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Icon(icon, color: AppColors.textSecondary, size: 14),
      const SizedBox(width: 4),
      Flexible(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontFamily: 'Inter',
            color: AppColors.textSecondary,
            fontSize: 12,
          ),
        ),
      ),
    ],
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
