import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../theme/app_colors.dart';

enum CollectionView { inbox, today, tasks, lists }

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({required this.view});

  final CollectionView view;

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  static const _taskTitles = [
    'Try Talk: add tasks via voice',
    'Create your first list in the homescreen',
    'Tap and hold this task, then drag',
    'Swipe left on this task to add subtasks & more',
    'Add due dates by typing phrases like "Tomorrow" or "Monday at 10am"',
    'Tap anywhere and just start typing',
    'Tap the checkbox to complete this task',
  ];

  static const _taskCategory = '👋 Getting Started';
  static const _filterOptions = {
    CollectionView.today: ['Open', 'Completed'],
    CollectionView.tasks: ['Tasks for me', 'Others', 'Upcoming'],
    CollectionView.lists: ['All', 'Shared', 'Private'],
  };

  late DateTime _selectedDate = DateTime.now();
  String _selectedFilter = '';
  final Set<int> _completedTasks = {};
  bool _meetingFavorite = false;
  bool _gettingStartedFavorite = true;

  @override
  void initState() {
    super.initState();
    _selectedFilter = _filterOptions[widget.view]?.first ?? '';
  }

  String get _title => switch (widget.view) {
    CollectionView.inbox => 'Inbox',
    CollectionView.today => 'Today',
    CollectionView.tasks => 'Tasks',
    CollectionView.lists => 'Lists',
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
              _CollectionTopBar(onSort: _showSortOptions),
              _buildHeading(),
              if (widget.view != CollectionView.inbox) _buildCategoryChips(),
              Expanded(child: _buildContent()),
              _CollectionBottomBar(
                view: widget.view,
                onNewTask: () => debugPrint('Create new task'),
                onTalk: () => debugPrint('Talk'),
                onNewList: () => debugPrint('Create new list'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeading() {
    if (widget.view == CollectionView.today) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(22, 18, 18, 10),
        child: Row(
          children: [
            Text(_title, style: _headingStyle),
            const SizedBox(width: 12),
            Text(_formattedDate, style: _dateStyle),
            const Spacer(),
            _DateButton(
              icon: Icons.arrow_back,
              onTap: () => _changeDate(-1),
            ),
            const SizedBox(width: 8),
            _DateButton(icon: Icons.calendar_month_outlined, onTap: _pickDate),
            const SizedBox(width: 8),
            _DateButton(
              icon: Icons.arrow_forward,
              onTap: () => _changeDate(1),
            ),
          ],
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 18, 18, 22),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(_title, style: _headingStyle),
      ),
    );
  }

  Widget _buildCategoryChips() {
    final options = _filterOptions[widget.view];
    if (options == null) return const SizedBox.shrink();

    return SizedBox(
      height: 50,
      child: ListView.separated(
        padding: const EdgeInsets.fromLTRB(22, 0, 18, 8),
        scrollDirection: Axis.horizontal,
        itemCount: options.length,
        separatorBuilder: (context, index) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final label = options[index];
          final selected = label == _selectedFilter;
          return _CategoryChip(
            label: label,
            selected: selected,
            onTap: () => setState(() => _selectedFilter = label),
          );
        },
      ),
    );
  }

  Widget _buildContent() => switch (widget.view) {
    CollectionView.inbox || CollectionView.today => const _SkeletonRows(),
    CollectionView.tasks => _buildTasks(),
    CollectionView.lists => _buildLists(),
  };

  Widget _buildTasks() {
    final isCompletedTab = _selectedFilter == 'Completed';
    final indices = List.generate(_taskTitles.length, (index) => index)
        .where((index) => _completedTasks.contains(index) == isCompletedTab)
        .toList();

    if (indices.isEmpty) {
      return Center(
        child: Text(
          isCompletedTab ? 'No completed tasks' : 'No tasks',
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 15),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.only(top: 4, bottom: 12),
      itemCount: indices.length,
      itemBuilder: (context, row) {
        final index = indices[row];
        return _TaskRow(
          title: _taskTitles[index],
          category: _taskCategory,
          completed: _completedTasks.contains(index),
          onToggle: () => setState(() {
            if (!_completedTasks.add(index)) _completedTasks.remove(index);
          }),
        );
      },
    );
  }

  Widget _buildLists() {
    return ListView(
      padding: const EdgeInsets.only(top: 8),
      children: [
        _ListRow(
          icon: '📅',
          title: 'Meeting: $_formattedDate',
          favorite: _meetingFavorite,
          onFavorite: () =>
              setState(() => _meetingFavorite = !_meetingFavorite),
        ),
        _ListRow(
          icon: '👋',
          title: 'Getting Started',
          favorite: _gettingStartedFavorite,
          onFavorite: () => setState(
            () => _gettingStartedFavorite = !_gettingStartedFavorite,
          ),
        ),
      ],
    );
  }

  void _changeDate(int days) {
    setState(() => _selectedDate = _selectedDate.add(Duration(days: days)));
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
    if (selected != null && mounted) setState(() => _selectedDate = selected);
  }

  void _showSortOptions() => debugPrint('Sort options for $_title');
}

const _headingStyle = TextStyle(
  fontFamily: 'Inter',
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
  const _CollectionTopBar({required this.onSort});

  final VoidCallback onSort;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 0),
      child: Row(
        children: [
          _DateButton(
            icon: Icons.arrow_back,
            onTap: () => Navigator.pop(context),
          ),
          const Spacer(),
          InkWell(
            onTap: onSort,
            borderRadius: BorderRadius.circular(24),
            child: Container(
              height: 44,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: const BoxDecoration(
                color: AppColors.accentColor1,
                borderRadius: BorderRadius.all(Radius.circular(24)),
              ),
              child: const Row(
                children: [
                  Icon(Icons.filter_list, color: Color(0xFF2FA8F7), size: 20),
                  SizedBox(width: 8),
                  Text(
                    'Sort',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.textSecondary,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          ),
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
    icon: Icon(icon, size: 20),
    style: IconButton.styleFrom(
      backgroundColor: AppColors.accentColor1,
      foregroundColor: AppColors.textSecondary,
      padding: EdgeInsets.zero,
      minimumSize: const Size(44, 44),
      maximumSize: const Size(44, 44),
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
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(24),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
      decoration: BoxDecoration(
        color: selected ? AppColors.accentColor1 : Colors.transparent,
        border: Border.all(
          color: selected ? AppColors.accentColor1 : AppColors.inputBorder,
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontFamily: 'Inter',
          color: selected ? AppColors.textPrimary : AppColors.textSecondary,
          fontSize: 15,
        ),
      ),
    ),
  );
}

class _SkeletonRows extends StatelessWidget {
  const _SkeletonRows();

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(28, 14, 24, 0),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: const [
        _SkeletonRow(variant: 0),
        _SkeletonRow(variant: 1),
        _SkeletonRow(variant: 2),
      ],
    ),
  );
}

class _SkeletonRow extends StatelessWidget {
  const _SkeletonRow({required this.variant});

  final int variant;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: Row(
      children: [
        Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0x35A09FB1), width: 3),
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(child: CustomPaint(painter: _SkeletonLinePainter(variant))),
      ],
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
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final scale = size.width / 210;
    canvas.save();
    canvas.scale(scale, 1);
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
    required this.onToggle,
  });

  final String title;
  final String category;
  final bool completed;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(28, 8, 20, 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        GestureDetector(
          onTap: onToggle,
          child: Container(
            margin: const EdgeInsets.only(top: 2),
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              color: completed ? AppColors.darkButtonBackground : null,
              border: Border.all(color: AppColors.inputBorder, width: 1.6),
              borderRadius: BorderRadius.circular(8),
            ),
            child: completed
                ? const Icon(
                    Icons.check,
                    size: 16,
                    color: AppColors.textPrimary,
                  )
                : null,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: GestureDetector(
            onTap: onToggle,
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
        ),
      ],
    ),
  );
}

class _ListRow extends StatelessWidget {
  const _ListRow({
    required this.icon,
    required this.title,
    required this.favorite,
    required this.onFavorite,
  });

  final String icon;
  final String title;
  final bool favorite;
  final VoidCallback onFavorite;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 58,
    child: Padding(
      padding: const EdgeInsets.only(left: 28, right: 22),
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
          IconButton(
            onPressed: onFavorite,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(minWidth: 28, minHeight: 36),
            icon: Icon(
              favorite ? Icons.star : Icons.star_border,
              color: AppColors.textSecondary,
              size: 20,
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
    final showTalk =
        view == CollectionView.inbox || view == CollectionView.today;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(28, 16, 20, 24),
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
        height: 46,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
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
              const SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: prominent
                      ? AppColors.darkButtonForeground
                      : AppColors.textSecondary,
                  fontSize: 15,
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
