import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'bottom_popup.dart';

class DueDateSelection {
  const DueDateSelection(this.dateTime) : cleared = false;

  const DueDateSelection.clear()
    : dateTime = null,
      cleared = true;

  final DateTime? dateTime;
  final bool cleared;
}

class DueDatePickerSheet extends StatefulWidget {
  const DueDatePickerSheet({super.key, this.initialDateTime});

  final DateTime? initialDateTime;

  static Future<DueDateSelection?> show(
    BuildContext context, {
    DateTime? initialDateTime,
  }) {
    return showModalBottomSheet<DueDateSelection>(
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
        child: DueDatePickerSheet(initialDateTime: initialDateTime),
      ),
    );
  }

  @override
  State<DueDatePickerSheet> createState() => _DueDatePickerSheetState();
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

enum _ReminderPreset {
  nineAmOnDueDate,
  noonOnDueDate,
  sixPmOnDueDate,
  oneDayBefore,
  oneWeekBefore,
  custom,
}

class _DueDatePickerSheetState extends State<DueDatePickerSheet> {
  late DateTime _selectedDateTime =
      widget.initialDateTime ?? _dateOnly(DateTime.now());
  late DateTime _visibleMonth = DateTime(
    _selectedDateTime.year,
    _selectedDateTime.month,
  );
  late bool _hasSelectedTime =
      _selectedDateTime.hour != 0 || _selectedDateTime.minute != 0;
  bool _reminderExpanded = false;
  _ReminderPreset _selectedReminder = _ReminderPreset.nineAmOnDueDate;

  @override
  Widget build(BuildContext context) {
    const popupHeaderHeight = 67.0;
    final bodyMaxHeight =
        (MediaQuery.sizeOf(context).height * 0.9 - popupHeaderHeight)
            .clamp(0.0, double.infinity)
            .toDouble();

    return BottomPopup(
      title: widget.initialDateTime == null ? 'Add a due date' : 'Edit due date',
      onAction: () => Navigator.of(
        context,
      ).pop(DueDateSelection(_selectedDateTime)),
      onClear: () => Navigator.of(context).pop(const DueDateSelection.clear()),
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: bodyMaxHeight),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_reminderExpanded) ...[
                _SelectedDateRow(
                  dateTime: _selectedDateTime,
                  onTap: () => setState(() => _reminderExpanded = false),
                ),
                _ReminderHeader(
                  expanded: true,
                  onTap: () => setState(() => _reminderExpanded = false),
                ),
                const Divider(height: 1, color: AppColors.accentColor1),
                for (final preset in _ReminderPreset.values)
                  _ReminderPresetRow(
                    preset: preset,
                    selected: preset == _selectedReminder,
                    onTap: () => setState(() => _selectedReminder = preset),
                  ),
              ] else ...[
                _DateShortcut(
                  title: 'Today',
                  icon: Icons.calendar_month_outlined,
                  selected: _isSameDate(_selectedDateTime, DateTime.now()),
                  onTap: () => _selectDate(DateTime.now()),
                ),
                _DateShortcut(
                  title: 'Tomorrow',
                  icon: Icons.calendar_month_outlined,
                  selected: _isSameDate(
                    _selectedDateTime,
                    DateTime.now().add(const Duration(days: 1)),
                  ),
                  onTap: () => _selectDate(
                    DateTime.now().add(const Duration(days: 1)),
                  ),
                ),
                _buildCalendar(context),
                _SheetSectionRow(
                  icon: Icons.access_time_rounded,
                  title: 'Time',
                  trailing: !_hasSelectedTime
                      ? null
                      : MaterialLocalizations.of(
                          context,
                        ).formatTimeOfDay(
                          TimeOfDay.fromDateTime(_selectedDateTime),
                        ),
                  onTap: _chooseTime,
                ),
                _ReminderHeader(
                  expanded: false,
                  onTap: () => setState(() => _reminderExpanded = true),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCalendar(BuildContext context) {
    final localizations = MaterialLocalizations.of(context);
    final firstDay = DateTime(_visibleMonth.year, _visibleMonth.month);
    final gridStart = firstDay.subtract(Duration(days: firstDay.weekday - 1));
    final days = List<DateTime>.generate(
      42,
      (index) => gridStart.add(Duration(days: index)),
    );

    return Container(
      decoration: const BoxDecoration(
        border: Border(
          top: BorderSide(color: AppColors.accentColor1),
          bottom: BorderSide(color: AppColors.accentColor1),
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    localizations.formatMonthYear(_visibleMonth),
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.textPrimary,
                      fontSize: 18,
                    ),
                  ),
                ),
                _MonthButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => _changeMonth(-1),
                ),
                const SizedBox(width: 8),
                _MonthButton(
                  icon: Icons.arrow_forward_rounded,
                  onTap: () => _changeMonth(1),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                for (final day in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                  Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: TextStyle(
                          fontFamily: 'Inter',
                          color: day == 'F'
                              ? AppColors.textPrimary
                              : AppColors.textSecondary,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            childAspectRatio: 1.15,
            children: [
              for (final date in days)
                _CalendarDay(
                  date: date,
                  inCurrentMonth: date.month == _visibleMonth.month,
                  selected: _isSameDate(date, _selectedDateTime),
                  onTap: () => _selectDate(date),
                ),
            ],
          ),
        ],
      ),
    );
  }

  bool _isSameDate(DateTime first, DateTime second) =>
      first.year == second.year &&
      first.month == second.month &&
      first.day == second.day;

  void _selectDate(DateTime date) {
    setState(() {
      _selectedDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        _selectedDateTime.hour,
        _selectedDateTime.minute,
      );
      _visibleMonth = DateTime(date.year, date.month);
    });
  }

  void _changeMonth(int amount) {
    setState(() {
      _visibleMonth = DateTime(
        _visibleMonth.year,
        _visibleMonth.month + amount,
      );
    });
  }

  Future<void> _chooseTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDateTime),
    );
    if (selected == null || !mounted) return;
    setState(() {
      _selectedDateTime = DateTime(
        _selectedDateTime.year,
        _selectedDateTime.month,
        _selectedDateTime.day,
        selected.hour,
        selected.minute,
      );
      _hasSelectedTime = true;
    });
  }
}

class _DateShortcut extends StatelessWidget {
  const _DateShortcut({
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
        height: 48,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected
                    ? AppColors.accentColor2
                    : AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Text(
                title,
                style: const TextStyle(
                  fontFamily: 'Inter',
                  color: AppColors.textPrimary,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class _SelectedDateRow extends StatelessWidget {
  const _SelectedDateRow({required this.dateTime, required this.onTap});

  final DateTime dateTime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _SheetSectionRow(
    icon: Icons.calendar_month_outlined,
    title: MaterialLocalizations.of(context).formatMediumDate(dateTime),
    onTap: onTap,
    accentIcon: true,
  );
}

class _SheetSectionRow extends StatelessWidget {
  const _SheetSectionRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.trailing,
    this.accentIcon = false,
  });

  final IconData icon;
  final String title;
  final String? trailing;
  final bool accentIcon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 68,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              Icon(
                icon,
                color: accentIcon
                    ? AppColors.accentColor2
                    : AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                ),
              ),
              if (trailing != null)
                Text(
                  trailing!,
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
    ),
  );
}

class _ReminderHeader extends StatelessWidget {
  const _ReminderHeader({required this.expanded, required this.onTap});

  final bool expanded;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Divider(height: 1, color: AppColors.accentColor1),
      Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 68,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    color: expanded
                        ? AppColors.accentColor2
                        : AppColors.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Remind me',
                    style: TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.textPrimary,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    expanded ? Icons.expand_less : Icons.expand_more,
                    color: AppColors.textSecondary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ],
  );
}

class _ReminderPresetRow extends StatelessWidget {
  const _ReminderPresetRow({
    required this.preset,
    required this.selected,
    required this.onTap,
  });

  final _ReminderPreset preset;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (title, subtitle) = switch (preset) {
      _ReminderPreset.nineAmOnDueDate => ('9 am', 'on due date'),
      _ReminderPreset.noonOnDueDate => ('12 pm', 'on due date'),
      _ReminderPreset.sixPmOnDueDate => ('6 pm', 'on due date'),
      _ReminderPreset.oneDayBefore => ('1 day before', '9 am'),
      _ReminderPreset.oneWeekBefore => ('1 week before', '9 am'),
      _ReminderPreset.custom => ('Remind me...', ''),
    };

    return Material(
      color: selected ? AppColors.accentColor1 : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: SizedBox(
          height: 46,
          child: Padding(
            padding: const EdgeInsets.only(left: 28, right: 20),
            child: Row(
              children: [
                SizedBox(
                  width: 26,
                  child: selected
                      ? const Icon(
                          Icons.circle,
                          color: AppColors.accentColor2,
                          size: 8,
                        )
                      : null,
                ),
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Inter',
                    color: AppColors.textPrimary,
                    fontSize: 16,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(width: 8),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.textSecondary,
                      fontSize: 16,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.date,
    required this.inCurrentMonth,
    required this.selected,
    required this.onTap,
  });

  final DateTime date;
  final bool inCurrentMonth;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Center(
    child: Material(
      color: selected ? AppColors.accentColor2 : Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Center(
            child: Text(
              '${date.day}',
              style: TextStyle(
                fontFamily: 'Inter',
                color: selected
                    ? AppColors.background
                    : inCurrentMonth
                    ? AppColors.textPrimary
                    : AppColors.textSecondary,
                fontSize: 14,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _MonthButton extends StatelessWidget {
  const _MonthButton({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.accentColor1,
    shape: const CircleBorder(),
    child: InkWell(
      onTap: onTap,
      customBorder: const CircleBorder(),
      child: SizedBox(
        width: 44,
        height: 44,
        child: Icon(icon, color: AppColors.textSecondary, size: 22),
      ),
    ),
  );
}
