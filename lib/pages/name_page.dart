import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

class NamePage extends StatefulWidget {
  const NamePage({super.key});

  @override
  State<NamePage> createState() => _NamePageState();
}

class _NamePageState extends State<NamePage> {
  final _nameController = TextEditingController();
  bool _hasName = false;

  void _continue() {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;
    Navigator.of(context).pop(name);
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: Color(0xFF181824),
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFF181824),
        body: Stack(
          fit: StackFit.expand,
          children: [
            const CustomPaint(painter: _NameBackgroundPainter()),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 460),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(38, 34, 38, 38),
                    decoration: BoxDecoration(
                      color: const Color(0xFF242332),
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: const [
                        BoxShadow(
                          color: Color(0x660A0A12),
                          blurRadius: 26,
                          offset: Offset(0, 12),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Text(
                          'What should we\ncall you?',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFFF7F6FA),
                            fontFamily: 'Inter',
                            fontSize: 40,
                            fontWeight: FontWeight.w700,
                            height: 1.08,
                            letterSpacing: -1.8,
                          ),
                        ),
                        const SizedBox(height: 26),
                        Container(
                          height: 53,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          decoration: BoxDecoration(
                            color: const Color(0xFF292839),
                            borderRadius: BorderRadius.circular(30),
                            border: Border.all(
                              color: const Color(0xFF3A394C),
                              width: 1.5,
                            ),
                          ),
                          child: TextField(
                            controller: _nameController,
                            textCapitalization: TextCapitalization.words,
                            textInputAction: TextInputAction.done,
                            onChanged: (value) => setState(
                              () => _hasName = value.trim().isNotEmpty,
                            ),
                            onSubmitted: (_) => _continue(),
                            style: const TextStyle(
                              color: Color(0xFFF7F6FA),
                              fontFamily: 'Inter',
                              fontSize: 16,
                            ),
                            cursorColor: const Color(0xFFF7F6FA),
                            decoration: const InputDecoration(
                              hintText: 'Your name',
                              hintStyle: TextStyle(
                                color: Color(0xFF858598),
                                fontFamily: 'Inter',
                                fontSize: 16,
                              ),
                              border: InputBorder.none,
                              isCollapsed: true,
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          height: 44,
                          child: FilledButton(
                            onPressed: _hasName ? _continue : null,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFB8B6C1),
                              disabledBackgroundColor: const Color(0xFF898791),
                              foregroundColor: const Color(0xFF242332),
                              disabledForegroundColor: const Color(0xFF302F3B),
                              shape: const StadiumBorder(),
                              elevation: 0,
                            ),
                            child: const Text(
                              'Next',
                              style: TextStyle(
                                fontFamily: 'Inter',
                                fontSize: 16,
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
