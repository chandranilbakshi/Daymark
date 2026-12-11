import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';
import 'bottom_popup.dart';

class DueDateSelection {
  const DueDateSelection(this.dateTime) : cleared = false;

  const DueDateSelection.clear() : dateTime = null, cleared = true;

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
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          ),
          child: DueDatePickerSheet(initialDateTime: initialDateTime),
        ),
      ),
    );
  }

  @override
  State<DueDatePickerSheet> createState() => _DueDatePickerSheetState();
}

DateTime _dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

bool _isSameDate(DateTime first, DateTime second) =>
    first.year == second.year &&
    first.month == second.month &&
    first.day == second.day;

enum _ReminderPreset {
  nineAmOnDueDate,
  noonOnDueDate,
  sixPmOnDueDate,
  oneDayBefore,
  oneWeekBefore,
  custom,
}

class _DueDatePickerSheetState extends State<DueDatePickerSheet> {
  static const _monthPageOrigin = 10000;
  static const _weekRows = 6;
  static const _daysPerWeek = 7;

  static const _cellAspectRatio = 1.15;
  static const _pageAspectRatio = _daysPerWeek * _cellAspectRatio / _weekRows;

  late final ValueNotifier<DateTime?> _selectedDate = ValueNotifier(
    widget.initialDateTime == null ? null : _dateOnly(widget.initialDateTime!),
  );
  late final DateTime _calendarStartMonth = _dateOnly(
    widget.initialDateTime ?? DateTime.now(),
  );
  late final ValueNotifier<DateTime> _visibleMonth = ValueNotifier(
    _calendarStartMonth,
  );
  late final PageController _monthPageController = PageController(
    initialPage: _monthPageOrigin,
  );
  late TimeOfDay? _selectedTime =
      widget.initialDateTime == null ||
          (widget.initialDateTime!.hour == 0 &&
              widget.initialDateTime!.minute == 0)
      ? null
      : TimeOfDay.fromDateTime(widget.initialDateTime!);
  bool _reminderExpanded = false;
  _ReminderPreset? _selectedReminder;

  DateTime? get _selectedDateTime {
    final date = _selectedDate.value;
    if (date == null) return null;
    return DateTime(
      date.year,
      date.month,
      date.day,
      _selectedTime?.hour ?? 0,
      _selectedTime?.minute ?? 0,
    );
  }

  String? get _reminderLabel => switch (_selectedReminder) {
    null => null,
    _ReminderPreset.nineAmOnDueDate => '9 am on due date',
    _ReminderPreset.noonOnDueDate => '12 pm on due date',
    _ReminderPreset.sixPmOnDueDate => '6 pm on due date',
    _ReminderPreset.oneDayBefore => '1 day before 9 am',
    _ReminderPreset.oneWeekBefore => '1 week before 9 am',
    _ReminderPreset.custom => 'Remind me...',
  };

  @override
  void dispose() {
    _monthPageController.dispose();
    _selectedDate.dispose();
    _visibleMonth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BottomPopup(
      title: widget.initialDateTime == null
          ? 'Add a due date'
          : 'Edit due date',
      onAction: () => Navigator.of(
        context,
      ).pop(DueDateSelection(_selectedDateTime)),
      onClear: () => Navigator.of(context).pop(const DueDateSelection.clear()),
      child: Flexible(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_reminderExpanded) ...[
                ValueListenableBuilder<DateTime?>(
                  valueListenable: _selectedDate,
                  builder: (context, date, _) => _SelectedDateRow(
                    dateTime: date,
                    onTap: () => setState(() => _reminderExpanded = false),
                  ),
                ),
                _ReminderHeader(
                  expanded: true,
                  onTap: () => setState(() => _reminderExpanded = false),
                  selectedLabel: _reminderLabel,
                  onClear: _selectedReminder == null
                      ? null
                      : () => setState(() => _selectedReminder = null),
                ),
                const Divider(height: 1, color: AppColors.accentColor1),
                for (final preset in _ReminderPreset.values)
                  _ReminderPresetRow(
                    preset: preset,
                    selected: preset == _selectedReminder,
                    onTap: () => setState(() => _selectedReminder = preset),
                  ),
              ] else ...[
                ValueListenableBuilder<DateTime?>(
                  valueListenable: _selectedDate,
                  builder: (context, date, _) {
                    final now = DateTime.now();
                    final tomorrow = now.add(const Duration(days: 1));
                    return Column(
                      children: [
                        _DateShortcut(
                          title: 'Today',
                          icon: Icons.calendar_month_outlined,
                          selected: date != null && _isSameDate(date, now),
                          onTap: () => _selectDate(now),
                        ),
                        _DateShortcut(
                          title: 'Tomorrow',
                          icon: Icons.calendar_month_outlined,
                          selected: date != null && _isSameDate(date, tomorrow),
                          onTap: () => _selectDate(tomorrow),
                        ),
                      ],
                    );
                  },
                ),
                _buildCalendar(context),
                _SheetSectionRow(
                  icon: Icons.access_time_rounded,
                  title: _selectedTime == null
                      ? 'Time'
                      : MaterialLocalizations.of(
                          context,
                        ).formatTimeOfDay(_selectedTime!),
                  onTap: _chooseTime,
                  accentIcon: _selectedTime != null,
                  onClear: _selectedTime == null
                      ? null
                      : () => setState(() => _selectedTime = null),
                ),
                _ReminderHeader(
                  expanded: false,
                  onTap: () => setState(() => _reminderExpanded = true),
                  selectedLabel: _reminderLabel,
                  onClear: _selectedReminder == null
                      ? null
                      : () => setState(() => _selectedReminder = null),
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
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: ValueListenableBuilder<DateTime>(
                    valueListenable: _visibleMonth,
                    builder: (context, month, _) => Text(
                      localizations.formatMonthYear(month),
                      style: const TextStyle(
                        fontFamily: 'Inter',
                        color: AppColors.textPrimary,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                _MonthButton(
                  icon: Icons.arrow_back_rounded,
                  onTap: () => _changeMonth(-1),
                ),
                const SizedBox(width: 16),
                _MonthButton(
                  icon: Icons.arrow_forward_rounded,
                  onTap: () => _changeMonth(1),
                ),
              ],
            ),
          ),
          Container(
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.accentColor1),
              ),
            ),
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
          AspectRatio(
            aspectRatio: _pageAspectRatio,
            child: PageView.builder(
              controller: _monthPageController,
              onPageChanged: _onMonthPageChanged,
              itemBuilder: (context, index) =>
                  ValueListenableBuilder<DateTime?>(
                    valueListenable: _selectedDate,
                    builder: (context, selected, _) =>
                        _buildMonthGrid(_monthForPage(index), selected),
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthGrid(DateTime month, DateTime? selectedDate) {
    final firstDay = DateTime(month.year, month.month);
    final gridStart = firstDay.subtract(Duration(days: firstDay.weekday - 1));

    return Column(
      children: [
        for (var week = 0; week < _weekRows; week++)
          Expanded(
            child: Row(
              children: [
                for (var day = 0; day < _daysPerWeek; day++)
                  Expanded(
                    child: _buildDayCell(
                      gridStart.add(Duration(days: week * _daysPerWeek + day)),
                      month,
                      selectedDate,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildDayCell(DateTime date, DateTime month, DateTime? selectedDate) {
    return _CalendarDay(
      date: date,
      inCurrentMonth: date.month == month.month,
      selected: selectedDate != null && _isSameDate(date, selectedDate),
      onTap: () => _selectDate(date),
    );
  }

  DateTime _monthForPage(int page) {
    final monthOffset = page - _monthPageOrigin;
    return DateTime(
      _calendarStartMonth.year,
      _calendarStartMonth.month + monthOffset,
    );
  }

  int _pageForMonth(DateTime month) =>
      _monthPageOrigin +
      (month.year - _calendarStartMonth.year) * 12 +
      month.month -
      _calendarStartMonth.month;

  void _onMonthPageChanged(int page) {
    final month = _monthForPage(page);
    final current = _visibleMonth.value;
    if (month.year == current.year && month.month == current.month) return;
    _visibleMonth.value = month;
  }

  void _selectDate(DateTime date) {
    final month = DateTime(date.year, date.month);
    _selectedDate.value = _dateOnly(date);
    if (_monthPageController.hasClients) {
      final page = _pageForMonth(month);
      if ((_monthPageController.page ?? _monthPageOrigin).round() != page) {
        _monthPageController.animateToPage(
          page,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeInOut,
        );
      }
    } else {
      _visibleMonth.value = month;
    }
  }

  void _changeMonth(int amount) {
    final currentPage = _monthPageController.hasClients
        ? (_monthPageController.page ?? _monthPageOrigin).round()
        : _pageForMonth(_visibleMonth.value);
    final targetPage = currentPage + amount;
    if (_monthPageController.hasClients) {
      _monthPageController.animateToPage(
        targetPage,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeInOut,
      );
    } else {
      _visibleMonth.value = _monthForPage(targetPage);
    }
  }

  Future<void> _chooseTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _selectedTime ?? TimeOfDay.now(),
    );
    if (selected == null || !mounted) return;
    setState(() => _selectedTime = selected);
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
        height: 40,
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
              const SizedBox(width: 8),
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

  final DateTime? dateTime;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => _SheetSectionRow(
    icon: Icons.calendar_month_outlined,
    title: dateTime == null
        ? 'No due date'
        : MaterialLocalizations.of(context).formatMediumDate(dateTime!),
    onTap: onTap,
    accentIcon: dateTime != null,
  );
}

class _SheetSectionRow extends StatelessWidget {
  const _SheetSectionRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.accentIcon = false,
    this.onClear,
  });

  final IconData icon;
  final String title;
  final bool accentIcon;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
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
                color: accentIcon
                    ? AppColors.accentColor2
                    : AppColors.textSecondary,
                size: 20,
              ),
              const SizedBox(width: 8),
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
              if (onClear != null)
                IconButton(
                  onPressed: onClear,
                  tooltip: 'Clear $title',
                  visualDensity: VisualDensity.compact,
                  constraints: const BoxConstraints.tightFor(
                    width: 20,
                    height: 20,
                  ),
                  padding: EdgeInsets.zero,
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                    size: 22,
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
  const _ReminderHeader({
    required this.expanded,
    required this.onTap,
    this.selectedLabel,
    this.onClear,
  });

  final bool expanded;
  final VoidCallback onTap;
  final String? selectedLabel;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const Divider(height: 1, color: AppColors.accentColor1),
      Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: SizedBox(
            height: 48,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(
                    Icons.notifications_none_rounded,
                    color: expanded || selectedLabel != null
                        ? AppColors.accentColor2
                        : AppColors.textSecondary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    selectedLabel ?? 'Remind me',
                    style: const TextStyle(
                      fontFamily: 'Inter',
                      color: AppColors.textPrimary,
                      fontSize: 16,
                    ),
                  ),
                  const Spacer(),
                  if (onClear != null)
                    IconButton(
                      onPressed: onClear,
                      tooltip: 'Clear reminder',
                      visualDensity: VisualDensity.compact,
                      constraints: const BoxConstraints.tightFor(
                        width: 20,
                        height: 20,
                      ),
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.close_rounded,
                        color: AppColors.textSecondary,
                        size: 22,
                      ),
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
          height: 40,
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
  Widget build(BuildContext context) => ColoredBox(
    color: date.weekday >= DateTime.saturday
        ? AppColors.accentColor1
        : Colors.transparent,
    child: Center(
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
        width: 38,
        height: 38,
        child: Icon(icon, color: AppColors.textSecondary, size: 20),
      ),
    ),
  );
}
