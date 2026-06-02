import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'home_page.dart';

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

  late final AnimationController _controller;
  late final Animation<double> _arcColorProgress;
  late final Animation<double> _circleProgress;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2300),
    );
    _arcColorProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.18, 0.48, curve: Curves.easeInOut),
    );
    _circleProgress = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.58, 1, curve: Curves.easeInOutCubic),
    );

    _controller.forward();

    Timer(const Duration(milliseconds: 2450), () {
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
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mediaSize = MediaQuery.sizeOf(context);
    final endDiameter =
        math.sqrt(
          mediaSize.width * mediaSize.width +
              mediaSize.height * mediaSize.height,
        ) *
        1.35;

    return Scaffold(
      backgroundColor: Colors.white,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, child) {
            final circleDiameter = Tween<double>(
              begin: 18,
              end: endDiameter,
            ).transform(_circleProgress.value);
            final spinnerOpacity = _circleProgress.value == 0
                ? 1.0
                : (1 - (_circleProgress.value * 3)).clamp(0.0, 1.0);

            return Stack(
              fit: StackFit.expand,
              children: [
                if (_circleProgress.value > 0)
                  Center(
                    child: Container(
                      width: circleDiameter,
                      height: circleDiameter,
                      decoration: const BoxDecoration(
                        color: loaderBlue,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                if (spinnerOpacity > 0)
                  Center(
                    child: Opacity(
                      opacity: spinnerOpacity,
                      child: CustomPaint(
                        size: const Size.square(34),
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
