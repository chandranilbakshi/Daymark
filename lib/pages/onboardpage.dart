import 'dart:async';

import 'package:first_app/pages/name_page.dart';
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
    with TickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _progressController;
  late final AnimationController _revealController;
  late final AnimationController _emailController;
  final _emailTextController = TextEditingController();
  final _emailFocus = FocusNode();
  int _currentIndex = 0;
  bool _emailOpen = false;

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
    _revealController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..addListener(() => setState(() {}));
    _emailController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 320),
    )..addListener(() => setState(() {}));
    _progressController.forward();
  }

  void _advanceToNextCard() {
    if (!mounted || !_pageController.hasClients) return;

    if (_currentIndex == OnboardPage._slides.length - 1) {
      _progressController.stop();
      _revealController.animateTo(
        1,
        duration: const Duration(milliseconds: 360),
        curve: Curves.easeInOutCubic,
      );
      return;
    }

    final nextIndex = _currentIndex + 1;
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

  void _openEmail() {
    setState(() => _emailOpen = true);
    _progressController.stop();
    _emailController.forward();
    _emailFocus.requestFocus();
  }

  void _closeEmail() {
    setState(() => _emailOpen = false);
    _emailFocus.unfocus();
    _emailController.reverse();
  }

  void _submitEmail() {
    final email = _emailTextController.text.trim();
    // TODO: call your send-magic-link API with [email].
    debugPrint('Send link to $email');
    _emailFocus.unfocus();
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NamePage()),
    );
  }

  @override
  void dispose() {
    _progressController.dispose();
    _revealController.dispose();
    _emailController.dispose();
    _emailTextController.dispose();
    _emailFocus.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    final email = _emailController.value;
    final isRevealed = _revealController.value >= 0.5;

    return PopScope(
      canPop: !_emailOpen,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _closeEmail();
      },
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(
          statusBarIconBrightness: Brightness.light,
          statusBarBrightness: Brightness.dark,
        ),
        child: Scaffold(
          backgroundColor: const Color(0xFF181824),
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
              // Sign-in text panel (fades out when email mode opens).
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: email > 0.01,
                  child: Opacity(
                    opacity: 1 - email,
                    child: _SignInPanel(
                      revealProgress: _revealController.value,
                    ),
                  ),
                ),
              ),
              // Cards + progress indicator.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: screenHeight * 0.90,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onVerticalDragStart: (_) {
                    if (_emailOpen) return;
                    _revealController.stop();
                  },
                  onVerticalDragUpdate: (details) {
                    if (_emailOpen) return;
                    _revealController.value =
                        (_revealController.value -
                                details.delta.dy / (screenHeight * 0.22) * 0.55)
                            .clamp(0.0, 1.0);
                  },
                  onVerticalDragEnd: (details) {
                    if (_emailOpen) return;
                    final velocity = details.velocity.pixelsPerSecond.dy;
                    final shouldOpen =
                        velocity < -300 ||
                        (velocity <= 300 && _revealController.value >= 0.5);
                    _revealController.animateTo(
                      shouldOpen ? 1 : 0,
                      duration: const Duration(milliseconds: 360),
                      curve: Curves.easeInOutCubic,
                    );
                  },
                  child: Transform.translate(
                    offset: Offset(
                      0,
                      -screenHeight * 0.22 * _revealController.value -
                          keyboard * 0.85,
                    ),
                    child: Column(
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
                                      ? (_pageController.page ??
                                            _currentIndex.toDouble())
                                      : _currentIndex.toDouble();
                                  final offset = (index - page).clamp(
                                    -1.0,
                                    1.0,
                                  );
                                  final angle =
                                      offset * 5 * (3.141592653589793 / 180);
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
                          padding: const EdgeInsets.only(bottom: 28),
                          child: Opacity(
                            opacity: (1 - _revealController.value).clamp(
                              0.0,
                              1.0,
                            ),
                            child: AnimatedBuilder(
                              animation: _progressController,
                              builder: (context, child) =>
                                  _OnboardProgressIndicator(
                                    itemCount: OnboardPage._slides.length,
                                    activeIndex: _currentIndex,
                                    progress: _progressController.value,
                                  ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              // Top gradient.
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: 80,
                child: IgnorePointer(
                  child: Opacity(
                    opacity: _revealController.value,
                    child: const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x88181824),
                            Color(0x00181824),
                          ],
                          stops: [0, 1],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              // Sign-in buttons (fade out when email mode opens).
              Positioned(
                left: 28,
                right: 28,
                bottom: 32,
                child: IgnorePointer(
                  ignoring: email > 0.01,
                  child: Opacity(
                    opacity: 1 - email,
                    child: SafeArea(
                      top: false,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedOpacity(
                            opacity: ((_revealController.value - 0.05) / 0.5)
                                .clamp(0.0, 1.0),
                            duration: const Duration(milliseconds: 80),
                            child: FractionallySizedBox(
                              widthFactor: 0.75,
                              child: FilledButton.icon(
                                onPressed: () {},
                                icon: Image.asset(
                                  'assets/icons/google.png',
                                  width: 18,
                                  height: 18,
                                ),
                                label: const Text(
                                  'Continue with Google',
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                  ),
                                ),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFFF7F6FA),
                                  foregroundColor: const Color(0xFF242332),
                                ),
                              ),
                            ),
                          ),
                          FractionallySizedBox(
                            widthFactor: 0.75,
                            child: FilledButton(
                              onPressed: () => isRevealed
                                  ? _openEmail()
                                  : _revealController.animateTo(
                                      1,
                                      duration: const Duration(
                                        milliseconds: 360,
                                      ),
                                      curve: Curves.easeInOutCubic,
                                    ),
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF444358),
                                foregroundColor: Colors.white,
                              ),
                              child: ClipRect(
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 260),
                                  switchInCurve: Curves.easeInOutCubic,
                                  switchOutCurve: Curves.easeInOutCubic,
                                  transitionBuilder: (child, animation) {
                                    final isEmailLabel =
                                        (child.key as ValueKey<bool>).value;
                                    final slide = isEmailLabel
                                        ? Tween<Offset>(
                                            begin: const Offset(0, 1),
                                            end: Offset.zero,
                                          )
                                        : Tween<Offset>(
                                            begin: const Offset(0, -1),
                                            end: Offset.zero,
                                          );
                                    return SlideTransition(
                                      position: animation.drive(slide),
                                      child: child,
                                    );
                                  },
                                  child: Row(
                                    key: ValueKey(isRevealed),
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        isRevealed
                                            ? Icons.mail_outline
                                            : Icons.person_outline,
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        isRevealed
                                            ? 'Continue with email'
                                            : 'Sign Up / Sign In',
                                        style: const TextStyle(
                                          fontFamily: 'Inter',
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              // Email panel (fades in, rides above the keyboard).
              Positioned(
                left: 28,
                right: 28,
                bottom: (keyboard > safeBottom ? keyboard : safeBottom) + 32,
                child: IgnorePointer(
                  ignoring: email < 0.99,
                  child: Opacity(
                    opacity: email,
                    child: Transform.translate(
                      offset: Offset(0, 24 * (1 - email)),
                      child: _EmailPanel(
                        controller: _emailTextController,
                        focusNode: _emailFocus,
                        onClose: _closeEmail,
                        onSubmit: _submitEmail,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmailPanel extends StatelessWidget {
  const _EmailPanel({
    required this.controller,
    required this.focusNode,
    required this.onClose,
    required this.onSubmit,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onClose;
  final VoidCallback onSubmit;

  static final _emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        GestureDetector(
          onTap: onClose,
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFF3A394C)),
            ),
            child: const Icon(
              Icons.close,
              size: 20,
              color: Color(0xFF9998AA),
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Enter your\nemail address',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Color(0xFFF7F6FA),
            fontSize: 36,
            height: 1.05,
            fontFamily: 'Montaga',
            fontWeight: FontWeight.w700,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 32),
        ValueListenableBuilder<TextEditingValue>(
          valueListenable: controller,
          builder: (context, value, _) {
            final valid = _emailRegex.hasMatch(value.text.trim());
            return Container(
              height: 45,
              padding: const EdgeInsets.only(left: 15, right: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF242332),
                borderRadius: BorderRadius.circular(26),
                border: Border.all(
                  color: const Color(0xFF4A4960),
                  width: 1.5,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: controller,
                      focusNode: focusNode,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.done,
                      autofillHints: const [AutofillHints.email],
                      onSubmitted: (_) {
                        if (valid) onSubmit();
                      },
                      style: const TextStyle(
                        color: Color(0xFFF7F6FA),
                        fontFamily: 'Inter',
                        fontSize: 15,
                      ),
                      cursorColor: const Color(0xFFF7F6FA),
                      decoration: const InputDecoration(
                        hintText: 'Type your email',
                        hintStyle: TextStyle(color: Color(0xFF858598)),
                        border: InputBorder.none,
                        isCollapsed: true,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: valid ? onSubmit : null,
                    style: TextButton.styleFrom(
                      foregroundColor: const Color(0xFFF7F6FA),
                      disabledForegroundColor: const Color(0xFF5A596C),
                      backgroundColor: valid
                          ? const Color(0xFF444358)
                          : const Color(0xFF2F2E3F),
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 15),
                      minimumSize: const Size(0, 35),
                    ),
                    child: const Text(
                      'Send link',
                      style: TextStyle(fontFamily: 'Inter'),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _SignInPanel extends StatelessWidget {
  const _SignInPanel({required this.revealProgress});

  final double revealProgress;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomCenter,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(40, 0, 40, 160),
          child: AnimatedOpacity(
            opacity: ((revealProgress - 0.15) / 0.5).clamp(0.0, 1.0),
            duration: const Duration(milliseconds: 80),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.keyboard_arrow_down,
                  color: Color(0xFF858598),
                  size: 32,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Let’s get started',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFFF7F6FA),
                    fontSize: 36,
                    fontFamily: 'Montaga',
                    fontWeight: FontWeight.w700,
                    letterSpacing: -1,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Sign in to get things done - your tasks, notes, and meetings all in one place.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF9998AA),
                    fontFamily: 'Inter',
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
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
      padding: const EdgeInsets.fromLTRB(20, 60, 20, 15),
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
