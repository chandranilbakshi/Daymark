import 'package:material_ui/material_ui.dart';

import '../../theme/app_colors.dart';

class SetupQuestionsContent extends StatefulWidget {
  const SetupQuestionsContent({
    super.key,
    required this.onComplete,
  });

  final VoidCallback onComplete;

  @override
  State<SetupQuestionsContent> createState() => _SetupQuestionsContentState();
}

class _SetupQuestionsContentState extends State<SetupQuestionsContent> {
  static const _steps =
      <
        ({
          String title,
          String description,
          List<String> options,
          int limit,
        })
      >[
        (
          title: 'Which areas of your life do you need help organizing?',
          description: "Pick as many as apply — we'll add a section with starter lists for each.",
          options: [
            'Work',
            'Personal life',
            'Home',
            'Family',
            'School',
            'Side projects',
          ],
          limit: 6,
        ),
        (
          title: 'Which of these sound like you?',
          description:
              "Pick up to 3 — we'll tailor your lists and tasks to match.",
          options: [
            'Parent',
            'Homeowner',
            'Manager',
            'Individual contributor',
            'Freelancer',
            'Business owner',
            'Creator',
            'Student',
            'Frequent traveler',
            'Planning a move',
            'Planning a big event',
          ],
          limit: 3,
        ),
        (
          title: 'What are you struggling with right now?',
          description:
              'Pick up to 2 — we’ll suggest tasks and reminders to help.',
          options: [
            'Remembering things',
            'Planning my day',
            'Managing projects',
            'Following routines',
            'Working with others',
            'Keeping work and life separate',
            'Too much stuff on your mind',
          ],
          limit: 2,
        ),
      ];

  final List<Set<String>> _answers = List.generate(3, (_) => <String>{});
  int _step = 0;

  void _toggleOption(String option) {
    final selected = _answers[_step];
    setState(() {
      if (selected.contains(option)) {
        selected.remove(option);
      } else if (selected.length < _steps[_step].limit) {
        selected.add(option);
      }
    });
  }

  void _advance() {
    if (_step < _steps.length - 1) {
      setState(() => _step++);
    } else {
      widget.onComplete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final step = _steps[_step];
    final selected = _answers[_step];
    final canAdvance = _step != 0 || selected.isNotEmpty;
    final buttonLabel = selected.isEmpty
        ? (_step == 0 ? 'Next' : 'Skip')
        : (_step == _steps.length - 1 ? 'Create my system' : 'Next');

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_step > 0) ...[
          SizedBox(
            height: 30,
            child: Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                padding: EdgeInsets.zero,
                alignment: Alignment.centerLeft,
                onPressed: () => setState(() => _step--),
                icon: const Icon(
                  Icons.chevron_left,
                  size: 28,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
        ],
        Text(
          'Step ${_step + 1} of 3',
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontFamily: 'Inter',
            fontSize: 15,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          step.title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textPrimary,
            fontFamily: 'Montaga',
            fontSize: 36,
            fontWeight: FontWeight.w700,
            height: 1.12,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          step.description,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppColors.textSecondary,
            fontFamily: 'Inter',
            fontSize: 14,
            height: 1.5,
          ),
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 6,
          runSpacing: 6,
          children: step.options.map((option) {
            final isSelected = selected.contains(option);
            return _SetupChoiceChip(
              label: option,
              selected: isSelected,
              onTap: () => _toggleOption(option),
            );
          }).toList(),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          height: 35,
          child: FilledButton(
            onPressed: canAdvance ? _advance : null,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.whiteButtonBackground,
              disabledBackgroundColor: AppColors.whiteButtonDisabledBackground,
              foregroundColor: AppColors.whiteButtonForeground,
              disabledForegroundColor: AppColors.whiteButtonDisabledForeground,
              shape: const StadiumBorder(),
              elevation: 0,
            ),
            child: Text(
              buttonLabel,
              style: const TextStyle(
                fontFamily: 'Inter',
                fontSize: 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SetupChoiceChip extends StatelessWidget {
  const _SetupChoiceChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF442934) : Colors.transparent,
          border: Border.all(
            color: selected ? const Color(0xFFe74a54) : Color(0xFF555368),
            width: 1.5,
          ),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? const Color(0xFFe74a54) : AppColors.textPrimary,
            fontFamily: 'Inter',
            fontSize: 16,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}
