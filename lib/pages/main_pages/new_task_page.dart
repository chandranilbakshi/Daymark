import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../../data/local/task_repository.dart';
import '../../theme/app_colors.dart';

class NewTaskPage extends StatefulWidget {
  const NewTaskPage({super.key, this.listId, this.folderId});

  final int? listId;
  final int? folderId;

  static Route<void> route({int? listId, int? folderId}) {
    return PageRouteBuilder<void>(
      pageBuilder: (context, animation, secondaryAnimation) =>
          NewTaskPage(listId: listId, folderId: folderId),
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
  void initState() {
    super.initState();
    _titleController.addListener(_onTitleChanged);
  }

  void _onTitleChanged() => setState(() {});

  @override
  void dispose() {
    _titleController
      ..removeListener(_onTitleChanged)
      ..dispose();
    super.dispose();
  }

  void _close() => Navigator.of(context).pop();

  Future<void> _create() async {
    final title = _titleController.text.trim();
    if (title.isEmpty) return;

    if (_selectedType != 'Task' && _selectedType != 'List') {
      _close();
      return;
    }

    try {
      if (_selectedType == 'Task') {
        await _repository.createTask(title: title, listId: widget.listId);
      } else {
        await _repository.createList(title: title, folderId: widget.folderId);
      }
      if (mounted) _close();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not create this item.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        body: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 60,
              child: IgnorePointer(
                child: AnimatedOpacity(
                  opacity: keyboardOpen ? 1 : 0,
                  duration: const Duration(milliseconds: 300),
                  curve: Curves.easeOut,
                  child: const _KeyboardGlow(),
                ),
              ),
            ),
            SafeArea(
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
                            _NewTaskCard(
                              controller: _titleController,
                              isList: _selectedType == 'List',
                            ),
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
                      canCreate: _titleController.text.trim().isNotEmpty,
                      onCreate: _create,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeyboardGlow extends StatelessWidget {
  const _KeyboardGlow();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.expand(
      child: CustomPaint(painter: _KeyboardGlowPainter()),
    );
  }
}

class _KeyboardGlowPainter extends CustomPainter {
  const _KeyboardGlowPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final color = AppColors.accentColor2;

    canvas.saveLayer(rect, Paint());

    // 1) The tube light: vertical falloff, strongest at the bottom edge.
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            color.withValues(alpha: 0.75),
            color.withValues(alpha: 0.25),
            color.withValues(alpha: 0.0),
          ],
          stops: const [0.0, 0.45, 1.0],
        ).createShader(rect),
    );

    // 2) Horizontal intensity: rises non-uniformly to a peak at 70% of the
    //    width, then falls off non-uniformly to the right edge.
    canvas.drawRect(
      rect,
      Paint()
        ..blendMode = BlendMode.dstIn
        ..shader = LinearGradient(
          colors: [
            Colors.white.withValues(alpha: 0.20),
            Colors.white.withValues(alpha: 0.35),
            Colors.white.withValues(alpha: 1.0),
            Colors.white.withValues(alpha: 0.75),
            Colors.white.withValues(alpha: 0.45),
            Colors.white.withValues(alpha: 0.12),
          ],
          stops: const [0.0, 0.35, 0.6, 0.7, 0.88, 1.0],
        ).createShader(rect),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _NewTaskCard extends StatelessWidget {
  const _NewTaskCard({required this.controller, required this.isList});

  final TextEditingController controller;
  final bool isList;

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
        boxShadow: const [
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
            child: TextField(
              controller: controller,
              autofocus: true,
              style: const TextStyle(
                fontFamily: 'Inter',
                color: AppColors.textPrimary,
                fontSize: 26,
                fontWeight: FontWeight.w600,
              ),
              cursorColor: AppColors.textPrimary,
              decoration: InputDecoration(
                hintText: isList ? 'New list' : 'New task',
                hintStyle: const TextStyle(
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
          if (!isList) ...[
            const Divider(
              height: 1,
              thickness: 1,
              color: AppColors.inputBorder,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 18,
              ),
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
    required this.canCreate,
    required this.onCreate,
  });

  final String selectedType;
  final ValueChanged<String> onTypeSelected;
  final bool canCreate;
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
            Container(
              width: 54,
              height: 54,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x55000000),
                    blurRadius: 14,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: IconButton.filled(
                tooltip: 'Create',
                onPressed: canCreate ? onCreate : null,
                icon: const Icon(Icons.check, size: 26),
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.accentColor2,
                  disabledBackgroundColor: Color(0xFF6b2f31),
                  foregroundColor: AppColors.textPrimary,
                  disabledForegroundColor:
                      AppColors.darkButtonDisabledForeground,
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
