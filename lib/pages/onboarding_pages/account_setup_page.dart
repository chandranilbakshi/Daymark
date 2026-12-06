import 'dart:async';

import 'package:daymark/storage/local_session_storage.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../main_pages/home.dart';
import '../../theme/app_colors.dart';
import 'setup_questions_content.dart';
import 'system_ready_content.dart';

class AccountSetupPage extends StatefulWidget {
  const AccountSetupPage({super.key});

  @override
  State<AccountSetupPage> createState() => _AccountSetupPageState();
}

class _AccountSetupPageState extends State<AccountSetupPage> {
  final _nameController = TextEditingController();
  bool _hasName = false;
  bool _showLegal = false;
  bool _showSetup = false;
  bool _showQuestions = false;
  bool _showCreatingSystem = false;
  bool _showSystemReady = false;
  bool _acceptedTerms = false;
  bool _receiveUpdates = false;
  Timer? _creationTimer;

  void _continue() {
    final name = _nameController.text.trim();
    if (!_showLegal) {
      if (name.isEmpty) return;
      FocusScope.of(context).unfocus();
      if (!mounted) return;
      setState(() => _showLegal = true);
      return;
    }
    if (!_showSetup) {
      if (!_acceptedTerms) return;
      setState(() => _showSetup = true);
      return;
    }
    setState(() => _showQuestions = true);
  }

  void _createSystem() {
    _creationTimer?.cancel();
    setState(() => _showCreatingSystem = true);
    _creationTimer = Timer(const Duration(seconds: 2), () {
      if (mounted) setState(() => _showSystemReady = true);
    });
  }

  void _backToQuestions() {
    _creationTimer?.cancel();
    setState(() {
      _showCreatingSystem = false;
      _showSystemReady = false;
    });
  }

  Future<void> _completeSetup() async {
    await LocalSessionStorage.instance.completeSetup(
      _nameController.text.trim(),
    );
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const HomeScreen()),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _creationTimer?.cancel();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.background,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Stack(
          fit: StackFit.expand,
          children: [
            const CustomPaint(painter: _NameBackgroundPainter()),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(38, 30, 38, 30),
                    decoration: BoxDecoration(
                      color: AppColors.accentColor1,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x660A0A12),
                          blurRadius: 26,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: _showQuestions
                        ? SizedBox(
                            width: double.infinity,
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                Offstage(
                                  offstage:
                                      _showCreatingSystem || _showSystemReady,
                                  child: SetupQuestionsContent(
                                    onComplete: _createSystem,
                                  ),
                                ),
                                if (_showSystemReady)
                                  SystemReadyContent(
                                    onBack: _backToQuestions,
                                    onDone: _completeSetup,
                                  )
                                else if (_showCreatingSystem)
                                  const _SystemCreatingContent(),
                              ],
                            ),
                          )
                        : Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _showSetup
                                    ? "Let's set up your Daymark"
                                    : _showLegal
                                    ? 'First, the legal bit'
                                    : 'What should we call you?',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: AppColors.textPrimary,
                                  fontFamily: 'Montaga',
                                  fontSize: 36,
                                  fontWeight: FontWeight.w700,
                                  height: 1.15,
                                  letterSpacing: -1,
                                ),
                              ),
                              SizedBox(height: _showSetup ? 12 : 26),
                              SizedBox(
                                child: _showSetup
                                    ? const Text(
                                        "Answer a few questions and we'll set Daymark up for you. You can change anything later.",
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          color: AppColors.textSecondary,
                                          fontFamily: 'Inter',
                                          fontSize: 15,
                                          height: 1.6,
                                        ),
                                      )
                                    : _showLegal
                                    ? Column(
                                        children: [
                                          _LegalOption(
                                            value: _acceptedTerms,
                                            onChanged: (value) => setState(
                                              () => _acceptedTerms = value,
                                            ),
                                            label: RichText(
                                              text: const TextSpan(
                                                style: TextStyle(
                                                  color: AppColors.textPrimary,
                                                  fontFamily: 'Inter',
                                                  fontSize: 14,
                                                  height: 1.5,
                                                ),
                                                children: [
                                                  TextSpan(
                                                    text: 'I agree to the ',
                                                  ),
                                                  TextSpan(
                                                    text: 'Terms of Service',
                                                    style: TextStyle(
                                                      decoration: TextDecoration
                                                          .underline,
                                                    ),
                                                  ),
                                                  TextSpan(text: ' and '),
                                                  TextSpan(
                                                    text: 'Privacy Policy',
                                                    style: TextStyle(
                                                      decoration: TextDecoration
                                                          .underline,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 8),
                                          _LegalOption(
                                            value: _receiveUpdates,
                                            onChanged: (value) => setState(
                                              () => _receiveUpdates = value,
                                            ),
                                            label: const Text(
                                              "I'd like to receive emails about Daymark updates",
                                              style: TextStyle(
                                                color: AppColors.textPrimary,
                                                fontFamily: 'Inter',
                                                fontSize: 14,
                                                height: 1.5,
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    : TextField(
                                        controller: _nameController,
                                        textAlignVertical:
                                            TextAlignVertical.center,
                                        textCapitalization:
                                            TextCapitalization.words,
                                        textInputAction: TextInputAction.done,
                                        onChanged: (v) {
                                          setState(
                                            () =>
                                                _hasName = v.trim().isNotEmpty,
                                          );
                                        },
                                        onSubmitted: (_) => _continue(),
                                        style: const TextStyle(
                                          color: AppColors.textPrimary,
                                          fontFamily: 'Inter',
                                          fontSize: 15,
                                        ),
                                        cursorColor: AppColors.textPrimary,
                                        decoration: InputDecoration(
                                          hintText: 'Your name',
                                          hintStyle: const TextStyle(
                                            color: AppColors.textHint,
                                            fontFamily: 'Inter',
                                            fontSize: 15,
                                          ),
                                          filled: true,
                                          fillColor: AppColors.inputBackground,
                                          contentPadding:
                                              const EdgeInsets.symmetric(
                                                horizontal: 20,
                                              ),
                                          enabledBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                            borderSide: const BorderSide(
                                              color: AppColors.inputBorder,
                                              width: 1.5,
                                            ),
                                          ),
                                          focusedBorder: OutlineInputBorder(
                                            borderRadius: BorderRadius.circular(
                                              30,
                                            ),
                                            borderSide: const BorderSide(
                                              color:
                                                  AppColors.inputFocusedBorder,
                                              width: 1.5,
                                            ),
                                          ),
                                        ),
                                      ),
                              ),
                              SizedBox(height: _showSetup ? 35 : 20),
                              SizedBox(
                                width: double.infinity,
                                height: 35,
                                child: FilledButton(
                                  onPressed:
                                      (_showSetup ||
                                          (_showLegal
                                              ? _acceptedTerms
                                              : _hasName))
                                      ? _continue
                                      : null,
                                  style: FilledButton.styleFrom(
                                    backgroundColor:
                                        AppColors.whiteButtonBackground,
                                    disabledBackgroundColor:
                                        AppColors.whiteButtonDisabledBackground,
                                    foregroundColor:
                                        AppColors.whiteButtonForeground,
                                    disabledForegroundColor:
                                        AppColors.whiteButtonDisabledForeground,
                                    shape: const StadiumBorder(),
                                    elevation: 0,
                                  ),
                                  child: Text(
                                    _showSetup ? 'Get started' : 'Next',
                                    style: const TextStyle(
                                      fontFamily: 'Inter',
                                      fontSize: 15,
                                      fontWeight: FontWeight.w500,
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
          ],
        ),
      ),
    );
  }
}

class _SystemCreatingContent extends StatelessWidget {
  const _SystemCreatingContent();

  @override
  Widget build(BuildContext context) {
    return const Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "We're creating your starting system...",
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
        SizedBox(height: 30),
        SizedBox(
          width: 40,
          height: 40,
          child: CircularProgressIndicator(
            strokeWidth: 4,
            color: AppColors.accentColor2,
          ),
        ),
      ],
    );
  }
}

class _LegalOption extends StatelessWidget {
  const _LegalOption({
    required this.value,
    required this.onChanged,
    required this.label,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final Widget label;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => onChanged(!value),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 24,
            height: 24,
            margin: const EdgeInsets.only(top: 1),
            decoration: BoxDecoration(
              color: value
                  ? AppColors.darkButtonBackground
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: AppColors.inputBorder,
                width: 1.5,
              ),
            ),
            child: value
                ? const Icon(
                    Icons.check,
                    size: 18,
                    color: AppColors.textPrimary,
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(child: label),
        ],
      ),
    );
  }
}

class _NameBackgroundPainter extends CustomPainter {
  const _NameBackgroundPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1B2135)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 54
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final upperLoop = Path()
      ..moveTo(size.width * 0.88, -size.height * 0.05)
      ..cubicTo(
        size.width * 0.69,
        size.height * 0.05,
        size.width * 0.50,
        size.height * 0.16,
        size.width * 0.55,
        size.height * 0.22,
      )
      ..cubicTo(
        size.width * 0.61,
        size.height * 0.31,
        size.width * 0.82,
        size.height * 0.22,
        size.width * 1.04,
        size.height * 0.10,
      );
    canvas.drawPath(upperLoop, paint);

    final lowerCurve = Path()
      ..moveTo(size.width * 1.08, size.height * 0.66)
      ..cubicTo(
        size.width * 0.84,
        size.height * 0.68,
        size.width * 0.82,
        size.height * 0.79,
        size.width * 0.82,
        size.height * 1.06,
      );
    canvas.drawPath(lowerCurve, paint);

    final sideCurve = Path()
      ..moveTo(-size.width * 0.12, size.height * 0.64)
      ..cubicTo(
        size.width * 0.08,
        size.height * 0.69,
        size.width * 0.05,
        size.height * 0.79,
        -size.width * 0.07,
        size.height * 0.89,
      );
    canvas.drawPath(sideCurve, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
