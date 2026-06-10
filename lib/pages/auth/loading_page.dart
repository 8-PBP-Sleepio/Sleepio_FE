import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../home_page.dart';

class LoadingPage extends StatefulWidget {
  const LoadingPage({
    super.key,
    this.showLoginSuccess = false,
    this.loginSuccessMessage = 'Login successful',
  });

  final bool showLoginSuccess;
  final String loginSuccessMessage;

  @override
  State<LoadingPage> createState() => _LoadingPageState();
}

class _LoadingPageState extends State<LoadingPage>
    with SingleTickerProviderStateMixin {
  static const Color loaderBlue = Color(0xFF315DBB);
  static const Color loaderGrey = Color(0xFFD4D4D4);
  static const double spinnerSize = 34;
  static const Duration loadingAnimationDuration = Duration(milliseconds: 2800);
  static const Duration fullBlueHoldDuration = Duration(milliseconds: 320);

  late final AnimationController _controller;
  late final Animation<double> _arcColorProgress;
  late final Animation<double> _spinnerFadeProgress;
  late final Animation<double> _circleExpansionProgress;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: loadingAnimationDuration,
    );
    _arcColorProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.16, 0.48, curve: Curves.easeInOut),
    );
    _spinnerFadeProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.48, 0.62, curve: Curves.easeOut),
    );
    _circleExpansionProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.48, 0.94, curve: Curves.easeInOutCubic),
    );

    unawaited(_runLoadingSequence());
  }

  Future<void> _runLoadingSequence() async {
    try {
      await _controller.forward().orCancel;
      await Future<void>.delayed(fullBlueHoldDuration);
    } catch (_) {
      return;
    }

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => HomePage(
          showLoginSuccess: widget.showLoginSuccess,
          loginSuccessMessage: widget.loginSuccessMessage,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaSize = MediaQuery.sizeOf(context);
    final fullScreenCircleDiameter =
        math.sqrt(
          (mediaSize.width * mediaSize.width) +
              (mediaSize.height * mediaSize.height),
        ) +
        4;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final circleRadius = Tween<double>(
              begin: spinnerSize / 2,
              end: fullScreenCircleDiameter / 2,
            ).transform(_circleExpansionProgress.value);
            final spinnerOpacity = 1 - _spinnerFadeProgress.value;

            return Stack(
              fit: StackFit.expand,
              children: [
                const ColoredBox(color: Colors.white),
                if (_circleExpansionProgress.value > 0)
                  CustomPaint(
                    painter: _ExpandingCirclePainter(
                      radius: circleRadius,
                      color: loaderBlue,
                    ),
                  ),
                if (spinnerOpacity > 0)
                  Center(
                    child: Opacity(
                      opacity: spinnerOpacity,
                      child: CustomPaint(
                        size: const Size.square(spinnerSize),
                        painter: _LoadingSpinnerPainter(
                          progress: _controller.value,
                          arcColor: Color.lerp(
                            loaderGrey,
                            loaderBlue,
                            _arcColorProgress.value,
                          )!,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ExpandingCirclePainter extends CustomPainter {
  const _ExpandingCirclePainter({required this.radius, required this.color});

  final double radius;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawCircle(size.center(Offset.zero), radius, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _ExpandingCirclePainter oldDelegate) {
    return oldDelegate.radius != radius || oldDelegate.color != color;
  }
}

class _LoadingSpinnerPainter extends CustomPainter {
  const _LoadingSpinnerPainter({
    required this.progress,
    required this.arcColor,
  });

  final double progress;
  final Color arcColor;

  @override
  void paint(Canvas canvas, Size size) {
    final strokeWidth = size.width * 0.11;
    final rect = Offset.zero & size;
    final basePaint = Paint()
      ..color = const Color(0xFFE6E6E6)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;
    final arcPaint = Paint()
      ..color = arcColor
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = strokeWidth;

    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      0,
      math.pi * 2,
      false,
      basePaint,
    );
    canvas.drawArc(
      rect.deflate(strokeWidth / 2),
      -math.pi / 2 + (progress * math.pi * 5.5),
      math.pi * 1.35,
      false,
      arcPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _LoadingSpinnerPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.arcColor != arcColor;
  }
}
