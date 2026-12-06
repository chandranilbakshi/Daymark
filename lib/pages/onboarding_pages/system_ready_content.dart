import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class SystemReadyContent extends StatelessWidget {
  const SystemReadyContent({
    super.key,
    required this.onBack,
    required this.onDone,
  });

  final VoidCallback onBack;
  final VoidCallback onDone;

  static const _personalLists = <_PreviewListData>[
    _PreviewListData(
      icon: '📦',
      title: 'Moving Plan',
      tasks: [
        _PreviewTask('Research moving companies and get quotes'),
        _PreviewTask('Start decluttering room by room'),
        _PreviewTask('Update address with important services'),
        _PreviewTask('Set up utilities at new place'),
      ],
    ),
    _PreviewListData(
      icon: '🎉',
      title: 'Event Planning',
      tasks: [
        _PreviewTask('Set the date and book the venue'),
        _PreviewTask('Draft the guest list'),
        _PreviewTask('Research vendors and get quotes'),
      ],
    ),
    _PreviewListData(
      icon: '🎯',
      title: 'Get Organized',
      tasks: [
        _PreviewTask(
          "Capture anything on your mind so you don't lose it",
          cadence: 'Every weekday',
        ),
        _PreviewTask('Set reminders for your important dates'),
        _PreviewTask(
          'Review project progress and blockers',
          cadence: 'Every Monday',
        ),
        _PreviewTask('Break your current project into next steps'),
      ],
    ),
  ];

  static const _workLists = <_PreviewListData>[
    _PreviewListData(
      icon: '💼',
      title: 'Work Priorities',
      tasks: [
        _PreviewTask(
          'Review priorities for this week',
          cadence: 'Every Monday',
        ),
        _PreviewTask(
          'Clear out inbox and flag urgent items',
          cadence: 'Every weekday',
        ),
        _PreviewTask('Block time for deep work'),
      ],
    ),
    _PreviewListData(
      icon: '🤝',
      title: 'Clients',
      tasks: [
        _PreviewTask(
          'Follow up on outstanding invoices',
          cadence: 'First of every month',
        ),
        _PreviewTask(
          'Review active project timelines',
          cadence: 'Every Monday',
        ),
        _PreviewTask(
          'Reach out to one potential new client',
          cadence: 'Every week',
        ),
      ],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final contentHeight = MediaQuery.sizeOf(context).height * 0.8;

    return SizedBox(
      height: contentHeight,
      child: Column(
        children: [
          SizedBox(
            height: 28,
            child: Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: onBack,
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
                icon: const Icon(
                  Icons.chevron_left,
                  size: 28,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Your Daymark is ready',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontFamily: 'Montaga',
              fontSize: 36,
              fontWeight: FontWeight.w700,
              height: 1.12,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            "We'll organize your lists into sections in your sidebar.",
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontFamily: 'Inter',
              fontSize: 15,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 18),
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _PreviewSection(
                    title: 'Personal',
                    isDefault: true,
                    lists: _personalLists,
                  ),
                  const SizedBox(height: 14),
                  _PreviewSection(title: 'Work', lists: _workLists),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 35,
            child: FilledButton(
              onPressed: onDone,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.whiteButtonBackground,
                foregroundColor: AppColors.whiteButtonForeground,
                shape: const StadiumBorder(),
                elevation: 0,
              ),
              child: const Text(
                'Looks good',
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'You can rename sections and invite friends, family, or coworkers to any list later.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontFamily: 'Inter',
              fontSize: 13,
              fontWeight: FontWeight.w500,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _PreviewSection extends StatelessWidget {
  const _PreviewSection({
    required this.title,
    required this.lists,
    this.isDefault = false,
  });

  final String title;
  final List<_PreviewListData> lists;
  final bool isDefault;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 7),
          child: Row(
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontFamily: 'Inter',
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              if (isDefault) ...[
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF353446),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Text(
                    'Default',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontFamily: 'Inter',
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        for (var index = 0; index < lists.length; index++) ...[
          if (index > 0) const SizedBox(height: 8),
          _PreviewListCard(data: lists[index]),
        ],
      ],
    );
  }
}

class _PreviewListData {
  const _PreviewListData({
    required this.icon,
    required this.title,
    required this.tasks,
  });

  final String icon;
  final String title;
  final List<_PreviewTask> tasks;
}

class _PreviewTask {
  const _PreviewTask(this.title, {this.cadence});

  final String title;
  final String? cadence;
}

class _PreviewListCard extends StatelessWidget {
  const _PreviewListCard({required this.data});

  final _PreviewListData data;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 8, 9, 7),
      decoration: BoxDecoration(
        color: const Color(0x18292839),
        border: Border.all(color: const Color(0xFF4A4960), width: 1.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(data.icon, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  data.title,
                  style: const TextStyle(
                    color: Color(0xFFF0EFF4),
                    fontFamily: 'Inter',
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const Icon(Icons.close, color: Color(0xFF8E8C9E), size: 16),
            ],
          ),
          const SizedBox(height: 5),
          for (var index = 0; index < data.tasks.length; index++) ...[
            if (index > 0) const SizedBox(height: 4),
            _PreviewTaskRow(task: data.tasks[index]),
          ],
        ],
      ),
    );
  }
}

class _PreviewTaskRow extends StatelessWidget {
  const _PreviewTaskRow({required this.task});

  final _PreviewTask task;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 16,
          height: 16,
          margin: const EdgeInsets.only(top: 2),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFF666478), width: 1.2),
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                task.title,
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontFamily: 'Inter',
                  fontSize: 13,
                  height: 1.3,
                ),
              ),
              if (task.cadence != null)
                Text(
                  task.cadence!,
                  style: const TextStyle(
                    color: Color(0xFF858395),
                    fontFamily: 'Inter',
                    fontSize: 11,
                    height: 1.2,
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
