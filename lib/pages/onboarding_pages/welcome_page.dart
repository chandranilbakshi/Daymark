import 'dart:async';

import 'package:daymark/storage/local_session_storage.dart';
import 'package:flutter/physics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'account_setup_page.dart';
import '../../theme/app_colors.dart';

class WelcomePage extends StatefulWidget {
  const WelcomePage({super.key});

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
  State<WelcomePage> createState() => _WelcomePageState();
}

class _WelcomePageState extends State<WelcomePage>
    with TickerProviderStateMixin {
  late final PageController _pageController;
  late final AnimationController _progressController;
  late final AnimationController _revealController;
  late final AnimationController _emailController;
  final _emailTextController = TextEditingController();
  final _emailFocus = FocusNode();
  int _currentIndex = 0;
  int _slidePlayToken = 0;
  bool _emailOpen = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
    _progressController =
        AnimationController(
          vsync: this,
          duration: const Duration(seconds: 5),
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

    if (_currentIndex == WelcomePage._slides.length - 1) {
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
      _slidePlayToken++;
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

  Future<void> _submitEmail() async {
    final email = _emailTextController.text.trim();
    // TODO: call your send-magic-link API with [email].
    debugPrint('Send link to $email');
    await LocalSessionStorage.instance.markLoggedIn(email);
    if (!mounted) return;
    _emailFocus.unfocus();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(builder: (_) => const AccountSetupPage()),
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
          backgroundColor: AppColors.background,
          resizeToAvoidBottomInset: false,
          body: Stack(
            children: [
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
                          keyboard * 0.9,
                    ),
                    child: Column(
                      children: [
                        Expanded(
                          child: PageView.builder(
                            controller: _pageController,
                            itemCount: WelcomePage._slides.length,
                            onPageChanged: _handlePageChanged,
                            itemBuilder: (context, index) {
                              final slide = WelcomePage._slides[index];
                              final isActive = index == _currentIndex;
                              return AnimatedBuilder(
                                animation: _pageController,
                                child: OnboardingCard(
                                  key: ValueKey(
                                    'card_${index}_$_slidePlayToken',
                                  ),
                                  slideIndex: index,
                                  isActive: isActive,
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
                                    itemCount: WelcomePage._slides.length,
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
                                  backgroundColor:
                                      AppColors.whiteButtonBackground,
                                  foregroundColor:
                                      AppColors.whiteButtonForeground,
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
                                backgroundColor: AppColors.darkButtonBackground,
                                foregroundColor: AppColors.darkButtonForeground,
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
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(height: 20),
        const Text(
          'Enter your email address',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 36,
            height: 1.25,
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
            return AnimatedBuilder(
              animation: focusNode,
              builder: (context, _) => Container(
                height: 45,
                padding: const EdgeInsets.only(left: 15, right: 4),
                decoration: BoxDecoration(
                  color: AppColors.inputBackground,
                  borderRadius: BorderRadius.circular(26),
                  border: Border.all(
                    color: focusNode.hasFocus
                        ? AppColors.inputFocusedBorder
                        : AppColors.inputBorder,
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
                          color: AppColors.textPrimary,
                          fontFamily: 'Inter',
                          fontSize: 15,
                        ),
                        cursorColor: AppColors.textPrimary,
                        decoration: const InputDecoration(
                          hintText: 'Type your email',
                          hintStyle: TextStyle(color: AppColors.textHint),
                          border: InputBorder.none,
                          isCollapsed: true,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: valid ? onSubmit : null,
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.darkButtonForeground,
                        disabledForegroundColor:
                            AppColors.darkButtonDisabledForeground,
                        backgroundColor: valid
                            ? AppColors.darkButtonBackground
                            : AppColors.darkButtonDisabledBackground,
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
                  color: AppColors.textHint,
                  size: 32,
                ),
                const SizedBox(height: 10),
                const Text(
                  'Let’s get started',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: AppColors.textPrimary,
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
                    color: AppColors.textSecondary,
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
    required this.slideIndex,
    required this.isActive,
    required this.color,
    required this.heading,
  });

  final int slideIndex;
  final bool isActive;
  final Color color;
  final String heading;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 56, 20, 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(22),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 76, 20, 22),
          child: Column(
            children: [
              Text(
                heading,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Color(0xFFF7F6FA),
                  fontSize: 32,
                  fontFamily: 'Montaga',
                  fontWeight: FontWeight.w600,
                  height: 1.12,
                  letterSpacing: 0.2,
                ),
              ),
              const SizedBox(height: 24),
              Expanded(
                child: Center(
                  child: _CardPreviewAnimation(
                    slideIndex: slideIndex,
                    isActive: isActive,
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

class _CardPreviewAnimation extends StatefulWidget {
  const _CardPreviewAnimation({
    required this.slideIndex,
    required this.isActive,
  });

  final int slideIndex;
  final bool isActive;

  @override
  State<_CardPreviewAnimation> createState() => _CardPreviewAnimationState();
}

class _CardPreviewAnimationState extends State<_CardPreviewAnimation>
    with TickerProviderStateMixin {
  bool _stepOne = false;
  bool _stepTwo = false;
  bool _stepThree = false;
  bool _stepFour = false;
  int _typedChars = 0;
  bool _cursorVisible = true;
  Timer? _timer;
  Timer? _cursorTimer;
  Timer? _tiltTimer;
  late final AnimationController _tiltController;
  late final AnimationController _noteRotationController;
  late final AnimationController _templateController;
  int _typedTemplateChars = 0;
  bool _templateListComplete = false;
  final List<bool> _templateChecks = List<bool>.filled(6, false);

  static const _noteFullText =
      '• Explore the financial challenges and compare potential solutions\n'
      '• Next week Ade needs to present to the board to get buy-in\n'
      '• Confirm owners and deadlines for each action item\n\n'
      'Upcoming events\n'
      'Any changes to the items below need to be made before Friday.\n';
  static const _promptFullText =
      'Make an e-comm coffee subscription business plan';
  static const _templateTitle = 'Summit Roasters';
  static const _templateItems = <String>[
    'The basic roast',
    'Register business name',
    'Choose subscription tiers',
    'Confirm coffee suppliers',
    'Set shipping costs',
    'Prepare launch email',
  ];

  @override
  void initState() {
    super.initState();
    _tiltController = AnimationController.unbounded(
      vsync: this,
      value: 0,
    );
    _noteRotationController = AnimationController.unbounded(
      vsync: this,
      value: 0,
    );
    _templateController = AnimationController.unbounded(
      vsync: this,
      value: 0,
    );
    _cursorTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (mounted && widget.isActive) {
        setState(() => _cursorVisible = !_cursorVisible);
      }
    });
    if (widget.isActive) _startSequence();
  }

  @override
  void didUpdateWidget(covariant _CardPreviewAnimation oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isActive && !oldWidget.isActive) {
      _resetAndStart();
    } else if (!widget.isActive && oldWidget.isActive) {
      _timer?.cancel();
      _tiltTimer?.cancel();
      _tiltController.stop();
      _noteRotationController.stop();
      _templateController.stop();
    }
  }

  void _resetAndStart() {
    _timer?.cancel();
    _tiltTimer?.cancel();
    _tiltController.stop();
    _tiltController.value = 0;
    _noteRotationController.stop();
    _noteRotationController.value = 0;
    _templateController.stop();
    _templateController.value = 0;
    setState(() {
      _stepOne = false;
      _stepTwo = false;
      _stepThree = false;
      _stepFour = false;
      _typedChars = 0;
      _typedTemplateChars = 0;
      _templateListComplete = false;
      _templateChecks.fillRange(0, _templateChecks.length, false);
    });
    _startSequence();
  }

  void _startSequence() {
    if (widget.slideIndex == 0) {
      _timer = Timer(const Duration(milliseconds: 180), () {
        if (!mounted) return;
        setState(() => _stepOne = true);
        _tiltTimer = Timer(const Duration(milliseconds: 200), () {
          if (!mounted || !widget.isActive) return;
          _tiltController.animateWith(
            SpringSimulation(
              const SpringDescription(
                mass: 1,
                stiffness: 240,
                damping: 20,
              ),
              0,
              1,
              0,
            ),
          );
        });
        _timer = Timer(const Duration(milliseconds: 750), () {
          if (!mounted) return;
          setState(() => _stepTwo = true);
          _timer = Timer(const Duration(milliseconds: 750), () {
            if (!mounted) return;
            setState(() => _stepThree = true);
            _timer = Timer(const Duration(milliseconds: 750), () {
              if (mounted) setState(() => _stepFour = true);
            });
          });
        });
      });
    } else if (widget.slideIndex == 1) {
      _tiltTimer = Timer(const Duration(milliseconds: 200), () {
        if (!mounted || !widget.isActive) return;
        _tiltController.animateWith(
          SpringSimulation(
            const SpringDescription(
              mass: 1,
              stiffness: 260,
              damping: 18,
            ),
            0,
            0,
            -380,
          ),
        );
        _noteRotationController.animateWith(
          SpringSimulation(
            const SpringDescription(
              mass: 1,
              stiffness: 260,
              damping: 18,
            ),
            0,
            0.055,
            -1.8,
          ),
        );
      });
      _timer = Timer.periodic(const Duration(milliseconds: 16), (timer) {
        if (!mounted) return;
        if (_typedChars < _noteFullText.length) {
          setState(() => _typedChars++);
        } else {
          timer.cancel();
        }
      });
    } else {
      _tiltTimer = Timer(const Duration(milliseconds: 200), () {
        if (!mounted || !widget.isActive) return;
        _templateController.animateWith(
          SpringSimulation(
            const SpringDescription(
              mass: 1,
              stiffness: 240,
              damping: 18,
            ),
            0,
            1,
            0,
          ),
        );
      });
      _timer = Timer(const Duration(milliseconds: 350), () {
        if (!mounted) return;
        setState(() => _stepOne = true);
        _timer = Timer.periodic(const Duration(milliseconds: 28), (timer) {
          if (!mounted) return;
          if (_typedChars < _promptFullText.length) {
            setState(() => _typedChars++);
          } else {
            timer.cancel();
            _timer = Timer(const Duration(milliseconds: 250), () {
              if (!mounted) return;
              setState(() => _stepTwo = true);
              final templateTextLength =
                  _templateTitle.length +
                  _templateItems.fold<int>(
                    0,
                    (length, item) => length + item.length,
                  );
              _timer = Timer.periodic(
                const Duration(milliseconds: 14),
                (listTimer) {
                  if (!mounted) return;
                  if (_typedTemplateChars < templateTextLength) {
                    setState(() => _typedTemplateChars++);
                  } else {
                    listTimer.cancel();
                    setState(() => _templateListComplete = true);
                    _startTemplateStrikethroughs();
                  }
                },
              );
            });
          }
        });
      });
    }
  }

  void _startTemplateStrikethroughs() {
    const indicesToCheck = [1, 2, 4];

    void checkNext(int index) {
      if (index >= indicesToCheck.length) return;
      _timer = Timer(const Duration(milliseconds: 250), () {
        if (!mounted || !widget.isActive) return;
        setState(() => _templateChecks[indicesToCheck[index]] = true);
        checkNext(index + 1);
      });
    }

    checkNext(0);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cursorTimer?.cancel();
    _tiltTimer?.cancel();
    _tiltController.dispose();
    _noteRotationController.dispose();
    _templateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.slideIndex == 0) {
      return _buildTaskCard();
    }
    if (widget.slideIndex == 1) {
      return _buildNoteCard();
    }
    return _buildAiTemplateCard();
  }

  Widget _buildTaskCard() {
    // Back card tilts slightly to the right; front card tilts slightly to the left.
    const backTilt = 0.055;
    const frontTilt = -0.055;
    const pivotX = -0.09302325581395349;
    const backPivot = Alignment(pivotX, 0.15);
    const frontPivot = Alignment(pivotX, 0.140625);

    return AnimatedSlide(
      offset: _stepOne ? Offset.zero : const Offset(0, 0.08),
      duration: const Duration(milliseconds: 340),
      curve: Curves.easeOutCubic,
      child: AnimatedOpacity(
        opacity: _stepOne ? 1 : 0,
        duration: const Duration(milliseconds: 300),
        child: SizedBox(
          width: 215,
          height: 300,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              // Back card tilted to the right.
              AnimatedBuilder(
                animation: _tiltController,
                child: Container(
                  width: 215,
                  height: 300,
                  decoration: BoxDecoration(
                    color: const Color(0xFFECEAF6),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.14),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                ),
                builder: (context, child) {
                  final progress = _tiltController.value;
                  return Transform.rotate(
                    alignment: backPivot,
                    angle: backTilt * progress,
                    child: child,
                  );
                },
              ),
              // Front card tilted to the left.
              AnimatedBuilder(
                animation: _tiltController,
                child: SizedBox(
                  width: 215,
                  height: 320,
                  child: _PaperSheet(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Daily To-Do',
                          style: TextStyle(
                            color: Color(0xFF1A1924),
                            fontFamily: 'Inter',
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 12),
                        _CheckItem(
                          label: 'Daily design check-in',
                          checked: _stepTwo,
                        ),
                        const SizedBox(height: 8),
                        _CheckItem(
                          label: 'Revise user flow diagram',
                          checked: _stepThree,
                        ),
                        const SizedBox(height: 8),
                        _CheckItem(
                          label: 'Check accessibility contrast',
                          checked: _stepFour,
                          badge: 'Today',
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          'Also worth noting that we might need to do some exploratory work.',
                          style: TextStyle(
                            color: Color(0xFF5D5B6E),
                            fontFamily: 'Inter',
                            fontSize: 11,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'To-dos for everyone',
                          style: TextStyle(
                            color: Color(0xFF1A1924),
                            fontFamily: 'Inter',
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const _CheckItem(
                          label: 'Publish design system',
                          checked: false,
                        ),
                        const SizedBox(height: 6),
                        const _CheckItem(
                          label: 'Prepare brand assets',
                          checked: false,
                        ),
                      ],
                    ),
                  ),
                ),
                builder: (context, child) {
                  final progress = _tiltController.value;
                  return Transform.rotate(
                    alignment: frontPivot,
                    angle: frontTilt * progress,
                    child: child,
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNoteCard() {
    final visibleNote = _noteFullText.substring(0, _typedChars);
    return SizedBox(
      width: 225,
      height: 300,
      child: AnimatedBuilder(
        animation: Listenable.merge([
          _tiltController,
          _noteRotationController,
        ]),
        child: _PaperSheet(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Team Sync',
                style: TextStyle(
                  color: Color(0xFF1A1924),
                  fontFamily: 'Inter',
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: RichText(
                    text: TextSpan(
                      style: const TextStyle(
                        color: Color(0xFF1A1924),
                        fontFamily: 'Inter',
                        fontSize: 11,
                        height: 1.35,
                      ),
                      children: [
                        TextSpan(text: visibleNote),
                        TextSpan(
                          text: _cursorVisible ? '|' : ' ',
                          style: const TextStyle(
                            color: Color(0xFFC93438),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        builder: (context, child) {
          final horizontalOffset = _tiltController.value;
          return Transform.translate(
            offset: Offset(horizontalOffset, 0),
            child: Transform.rotate(
              angle: _noteRotationController.value,
              child: child,
            ),
          );
        },
      ),
    );
  }

  Widget _buildGeneratedTemplateList() {
    int visibleCount(String text, int start) {
      final count = _typedTemplateChars - start;
      if (count <= 0) return 0;
      return count >= text.length ? text.length : count;
    }

    final titleCount = visibleCount(_templateTitle, 0);
    var nextStart = _templateTitle.length;
    final itemCounts = <int>[];
    for (final item in _templateItems) {
      itemCounts.add(visibleCount(item, nextStart));
      nextStart += item.length;
    }
    final titleIsTyping = titleCount < _templateTitle.length;
    var activeItem = -1;
    if (!titleIsTyping) {
      for (var index = 0; index < _templateItems.length; index++) {
        if (itemCounts[index] < _templateItems[index].length) {
          activeItem = index;
          break;
        }
      }
    }

    return Column(
      key: const ValueKey('summit_roasters'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text.rich(
          TextSpan(
            children: [
              TextSpan(text: _templateTitle.substring(0, titleCount)),
              if (titleIsTyping)
                TextSpan(
                  text: _cursorVisible ? '|' : ' ',
                  style: const TextStyle(
                    color: Color(0xFFC93438),
                    fontWeight: FontWeight.w700,
                  ),
                ),
            ],
          ),
          style: const TextStyle(
            color: Color(0xFF1A1924),
            fontFamily: 'Inter',
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        for (var index = 0; index < _templateItems.length; index++)
          if (itemCounts[index] > 0 || activeItem == index) ...[
            SizedBox(height: index == 0 ? 12 : 5),
            _CheckItem(
              label: _templateItems[index].substring(0, itemCounts[index]),
              checked: _templateChecks[index],
              showCursor: activeItem == index,
              cursorVisible: _cursorVisible,
            ),
          ],
        const Spacer(),
        Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            padding: _templateListComplete
                ? const EdgeInsets.all(8)
                : const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF242230),
              borderRadius: BorderRadius.circular(999),
            ),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: _templateListComplete
                  ? const SizedBox(
                      key: ValueKey('generated_orb'),
                      width: 14,
                      height: 14,
                      child: _AiOrbIcon(size: 14),
                    )
                  : const Row(
                      key: ValueKey('making_label'),
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _AiOrbIcon(size: 14),
                        SizedBox(width: 7),
                        Text(
                          'Making...',
                          style: TextStyle(
                            color: Colors.white,
                            fontFamily: 'Inter',
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAiTemplateCard() {
    final promptShown = _promptFullText.substring(0, _typedChars);
    return SizedBox(
      width: 225,
      height: 295,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 260,
            child: AnimatedBuilder(
              animation: _templateController,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: _stepTwo
                        ? [const Color(0xFF8D6E63), const Color(0xFF4E342E)]
                        : [const Color(0xFF9FA8DA), const Color(0xFF5C6BC0)],
                  ),
                ),
              ),
              builder: (context, child) {
                final progress = _templateController.value;
                return Transform.rotate(
                  alignment: Alignment.bottomLeft,
                  angle: -0.06 * progress,
                  child: child,
                );
              },
            ),
          ),
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _templateController,
              child: _PaperSheet(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  child: !_stepTwo
                      ? Column(
                          key: const ValueKey('new_list'),
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              'New list',
                              style: TextStyle(
                                color: Color(0xFF1A1924),
                                fontFamily: 'Inter',
                                fontSize: 20,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        )
                      : _buildGeneratedTemplateList(),
                ),
              ),
              builder: (context, child) {
                final progress = _templateController.value;
                return Transform.rotate(
                  alignment: Alignment.bottomLeft,
                  angle: 0.055 * progress,
                  child: child,
                );
              },
            ),
          ),
          Positioned(
            left: -8,
            right: -8,
            bottom: 18,
            child: AnimatedSlide(
              offset: _stepOne && !_stepTwo
                  ? Offset.zero
                  : const Offset(0, 0.25),
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
              child: AnimatedOpacity(
                opacity: _stepOne && !_stepTwo ? 1 : 0,
                duration: const Duration(milliseconds: 220),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF252332),
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.28),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      const _AiOrbIcon(size: 16),
                      const SizedBox(width: 9),
                      Expanded(
                        child: RichText(
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          text: TextSpan(
                            style: const TextStyle(
                              color: Colors.white,
                              fontFamily: 'Inter',
                              fontSize: 12,
                              height: 1.3,
                            ),
                            children: [
                              TextSpan(text: promptShown),
                              TextSpan(
                                text: _cursorVisible ? '|' : ' ',
                                style: const TextStyle(
                                  color: Color(0xFFB39DDB),
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(
                        Icons.subdirectory_arrow_left_rounded,
                        color: Color(0xFF9E9CB0),
                        size: 16,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PaperSheet extends StatelessWidget {
  const _PaperSheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFFFF),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _AiOrbIcon extends StatelessWidget {
  const _AiOrbIcon({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [Color(0xFFEC4899), Color(0xFF8B5CF6), Color(0xFF38BDF8)],
        ),
      ),
    );
  }
}

class _CheckItem extends StatelessWidget {
  const _CheckItem({
    required this.label,
    required this.checked,
    this.badge,
    this.showCursor = false,
    this.cursorVisible = true,
  });

  final String label;
  final bool checked;
  final String? badge;
  final bool showCursor;
  final bool cursorVisible;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          width: 15,
          height: 15,
          decoration: BoxDecoration(
            color: checked ? const Color(0xFF5E50B7) : Colors.transparent,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: checked
                  ? const Color(0xFF5E50B7)
                  : const Color(0xFF9E9CB0),
              width: 1.4,
            ),
          ),
          child: checked
              ? const Icon(Icons.check, size: 11, color: Colors.white)
              : null,
        ),
        const SizedBox(width: 8),
        Flexible(
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: checked ? 1 : 0),
            duration: const Duration(milliseconds: 800),
            curve: Curves.easeOutCubic,
            child: RichText(
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              text: TextSpan(
                style: TextStyle(
                  color: checked
                      ? const Color(0xFF8E8C9E)
                      : const Color(0xFF232230),
                  fontFamily: 'Inter',
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
                children: [
                  TextSpan(text: label),
                  if (showCursor)
                    TextSpan(
                      text: cursorVisible ? '|' : ' ',
                      style: const TextStyle(
                        color: Color(0xFFC93438),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                ],
              ),
            ),
            builder: (context, progress, text) {
              return Stack(
                children: [
                  text!,
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                        painter: _CheckItemStrikePainter(
                          progress: progress,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        if (badge != null) ...[
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFFE8EEFF),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              badge!,
              style: const TextStyle(
                color: Color(0xFF2563EB),
                fontFamily: 'Inter',
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _CheckItemStrikePainter extends CustomPainter {
  const _CheckItemStrikePainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;
    final paint = Paint()
      ..color = const Color(0xFF8E8C9E)
      ..strokeWidth = 1.2
      ..strokeCap = StrokeCap.round;
    final y = size.height * 0.52;
    canvas.drawLine(
      Offset(0, y),
      Offset(size.width * progress, y),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _CheckItemStrikePainter oldDelegate) {
    return progress != oldDelegate.progress;
  }
}
