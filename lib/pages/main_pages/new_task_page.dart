import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../data/local/task_repository.dart';
import '../../theme/app_colors.dart';

class NewTaskPage extends StatefulWidget {
  const NewTaskPage({super.key, this.listId});

  final int? listId;

  static Route<void> route({int? listId}) {
    return PageRouteBuilder<void>(
      pageBuilder: (context, animation, secondaryAnimation) =>
          NewTaskPage(listId: listId),
      transitionDuration: const Duration(milliseconds: 360),
      reverseTransitionDuration: const Duration(milliseconds: 300),
      transitionsBuilder: (context, animation, secondaryAnimation, child) {
        final slideAnimation = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
          reverseCurve: Curves.easeInCubic,
        );
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 1),
            end: Offset.zero,
          ).animate(slideAnimation),
          child: child,
        );
      },
    );
  }

  @override
  State<NewTaskPage> createState() => _NewTaskPageState();
}

class _NewTaskPageState extends State<NewTaskPage> {
  final _titleController = TextEditingController();
  final _repository = TaskRepository();
  String _selectedType = 'Task';

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  Future<void> _create() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Enter a task title first.')),
      );
      return;
    }

    if (_selectedType != 'Task') {
      _close();
      return;
    }

    try {
      await _repository.createTask(title: title, listId: widget.listId);
      if (mounted) _close();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not create the task.')),
      );
    }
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
              Expanded(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 26),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: IconButton(
                            tooltip: 'Close',
                            onPressed: _close,
                            icon: const Icon(Icons.close, size: 22),
                            style: IconButton.styleFrom(
                              foregroundColor: AppColors.textSecondary,
                              padding: EdgeInsets.zero,
                              minimumSize: const Size(38, 38),
                              maximumSize: const Size(38, 38),
                              side: const BorderSide(
                                color: AppColors.inputBorder,
                                width: 1.5,
                              ),
                              shape: const CircleBorder(),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        _NewTaskCard(controller: _titleController),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(26, 8, 26, 18),
                child: _CreationActions(
                  selectedType: _selectedType,
                  onTypeSelected: (type) =>
                      setState(() => _selectedType = type),
                  onCreate: _create,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NewTaskCard extends StatelessWidget {
  const _NewTaskCard({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    const metadataItems = <({IconData icon, String label})>[
      (icon: Icons.list_alt_outlined, label: 'List'),
      (icon: Icons.calendar_month_outlined, label: 'Due date'),
      (icon: Icons.flag_outlined, label: 'Priority'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: TextField(
              controller: controller,
              autofocus: false,
              style: const TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w600,
              ),
              cursorColor: AppColors.textPrimary,
              decoration: const InputDecoration(
                hintText: 'New task',
                hintStyle: TextStyle(
                  fontFamily: 'Inter',
                  color: AppColors.textHint,
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                ),
                isDense: true,
                contentPadding: EdgeInsets.zero,
                border: InputBorder.none,
              ),
            ),
          ),
          const Divider(height: 1, thickness: 1, color: AppColors.inputBorder),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              children: metadataItems
                  .map(
                    (item) => _MetadataChip(
                      icon: item.icon,
                      label: item.label,
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}

class _MetadataChip extends StatelessWidget {
  const _MetadataChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      foregroundPainter: _DashedPillPainter(),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: AppColors.textSecondary, size: 18),
            const SizedBox(width: 8),
            Text(
              label,
              style: const TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashedPillPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final borderPath = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Offset.zero & size,
          Radius.circular(size.height / 2),
        ),
      );
    final paint = Paint()
      ..color = AppColors.darkButtonBackground
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;

    for (final metric in borderPath.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final dashEnd = (distance + 5).clamp(0.0, metric.length).toDouble();
        canvas.drawPath(metric.extractPath(distance, dashEnd), paint);
        distance += 8;
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CreationActions extends StatelessWidget {
  const _CreationActions({
    required this.selectedType,
    required this.onTypeSelected,
    required this.onCreate,
  });

  final String selectedType;
  final ValueChanged<String> onTypeSelected;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _TypeChip(
              label: 'Task',
              icon: Icons.check_circle_outline,
              selected: selectedType == 'Task',
              onTap: () => onTypeSelected('Task'),
            ),
            const SizedBox(width: 8),
            _TypeChip(
              label: 'List',
              icon: Icons.list_alt_outlined,
              selected: selectedType == 'List',
              onTap: () => onTypeSelected('List'),
            ),
            const SizedBox(width: 8),
            _TypeChip(
              label: 'Talk',
              icon: Icons.graphic_eq,
              selected: selectedType == 'Talk',
              onTap: () => onTypeSelected('Talk'),
            ),
          ],
        ),
        Row(
          children: [
            _TypeChip(
              label: 'New meeting note',
              icon: Icons.mic_none,
              selected: selectedType == 'New meeting note',
              onTap: () => onTypeSelected('New meeting note'),
            ),
            const Spacer(),
            SizedBox(
              width: 54,
              height: 54,
              child: IconButton.filled(
                tooltip: 'Create',
                onPressed: onCreate,
                icon: const Icon(Icons.check, size: 26),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.accentColor2,
                  foregroundColor: AppColors.textPrimary,
                  shape: const CircleBorder(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TypeChip extends StatelessWidget {
  const _TypeChip({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(28),
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        child: Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 13),
          decoration: BoxDecoration(
            color: selected
                ? AppColors.darkButtonBackground
                : Colors.transparent,
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
              color: selected
                  ? AppColors.darkButtonBackground
                  : AppColors.inputBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: selected
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                size: 19,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontFamily: 'Inter',
                  color: selected
                      ? AppColors.textPrimary
                      : AppColors.textSecondary,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
