import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class OnboardPage extends StatefulWidget {
  const OnboardPage({super.key});

  static const _slides = <({Color color, String heading})>[
    (
      color: Color(0xFF5E50B7),
      heading: 'Create tasks at the speed of thought',
    ),
    (
      color: Color(0xFFC93438),
      heading: 'Take notes and transform thoughts into actions',
    ),
    (
      color: Color(0xFF1d7dd3),
      heading: 'Start your next project in seconds using AI templates',
    ),
  ];

  @override
  State<OnboardPage> createState() => _OnboardPageState();
}

class _OnboardPageState extends State<OnboardPage>
    with SingleTickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _progressController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _progressController =
        AnimationController(
          vsync: this,
          duration: const Duration(seconds: 3),
        )..addStatusListener((status) {
          if (status == AnimationStatus.completed) {
            _advanceToNextCard();
          }
        });
    _progressController.forward();
  }

  void _advanceToNextCard() {
    if (!mounted || !_pageController.hasClients) return;

    final nextIndex = (_currentIndex + 1) % OnboardPage._slides.length;
    unawaited(
      _pageController.animateToPage(
        nextIndex,
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      ),
    );
  }

  void _handlePageChanged(int index) {
    setState(() {
      _currentIndex = index;
    });
    _progressController.forward(from: 0);
  }

  @override
  void dispose() {
    _progressController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF181824),
        body: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: OnboardPage._slides.length,
                onPageChanged: _handlePageChanged,
                itemBuilder: (context, index) {
                  final slide = OnboardPage._slides[index];
                  return AnimatedBuilder(
                    animation: _pageController,
                    child: OnboardingCard(
                      color: slide.color,
                      heading: slide.heading,
                    ),
                    builder: (context, child) {
                      final page = _pageController.hasClients
                          ? (_pageController.page ?? _currentIndex.toDouble())
                          : _currentIndex.toDouble();
                      final offset = (index - page).clamp(-1.0, 1.0);
                      final angle = offset * 5 * (3.141592653589793 / 180);
                      return Transform.translate(
                        offset: Offset(offset * 30, 0),
                        child: Transform.rotate(
                          angle: angle,
                          child: child,
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 25),
              child: AnimatedBuilder(
                animation: _progressController,
                builder: (context, child) {
                  return _OnboardProgressIndicator(
                    itemCount: OnboardPage._slides.length,
                    activeIndex: _currentIndex,
                    progress: _progressController.value,
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(bottom: 48),
              child: FractionallySizedBox(
                widthFactor: 0.65,
                child: FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF444358),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () {},
                  icon: const Icon(Icons.person_outline),
                  label: const Text('Sign Up / Sign In'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardProgressIndicator extends StatelessWidget {
  const _OnboardProgressIndicator({
    required this.itemCount,
    required this.activeIndex,
    required this.progress,
  });

  final int itemCount;
  final int activeIndex;
  final double progress;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(itemCount, (index) {
        final isActive = index == activeIndex;
        final fill = index < activeIndex
            ? 1.0
            : isActive
            ? progress
            : 0.0;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          width: isActive ? 52 : 22,
          height: 3,
          margin: const EdgeInsets.symmetric(horizontal: 2),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: Color(0xFF464653)),
                Align(
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: fill,
                    heightFactor: 1,
                    child: const SizedBox.expand(
                      child: ColoredBox(color: Color(0xFFF2F0F3)),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}

class OnboardingCard extends StatelessWidget {
  const OnboardingCard({
    super.key,
    required this.color,
    required this.heading,
  });

  final Color color;
  final String heading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 20),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 95, 20, 24),
          child: Align(
            alignment: Alignment.topCenter,
            child: Text(
              heading,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFFF2F0F3),
                fontSize: 30,
                fontFamily: 'Montaga',
                fontWeight: FontWeight.w600,
                height: 1.08,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
