import 'package:animated_text_kit/animated_text_kit.dart';
import 'package:flutter/material.dart';
import 'package:bouncer_qr_app/res/res.dart';
import 'package:simple_gradient_text/simple_gradient_text.dart';

class AnimatedGradientContainer extends StatefulWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final BorderRadius borderRadius;
  final double? height;
  final double? width;
  final LinearGradient? gradient;

  const AnimatedGradientContainer({
    super.key,
    required this.child,
    required this.padding,
    required this.borderRadius,
    this.height,
    this.width,
    this.gradient,
  });

  @override
  State<AnimatedGradientContainer> createState() =>
      _AnimatedGradientContainerState();
}

class _AnimatedGradientContainerState extends State<AnimatedGradientContainer>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();

    _animation = Tween<double>(begin: 0, end: 1).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _animation,
    builder: (context, child) => Container(
      height: widget.height,
      width: widget.width,
      padding: widget.padding,
      decoration: BoxDecoration(
        borderRadius: widget.borderRadius,
        gradient:
            widget.gradient ??
            LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              transform: GradientRotation(_animation.value * 2 * 3.14),
              colors: [
                AppColors.whiteColor.withValues(alpha: 0.1),
                AppColors.primaryColor.withValues(alpha: 0.2),
                AppColors.whiteColor.withValues(alpha: 0.1),
              ],
            ),
      ),
      child: widget.child,
    ),
  );
}

class GradientTextWidget extends StatelessWidget {
  final String text;
  final TextStyle style;
  final List<Color>? colors;

  const GradientTextWidget({
    super.key,
    required this.text,
    required this.style,
    this.colors,
  });

  @override
  Widget build(BuildContext context) => GradientText(
    text,
    style: style,
    colors: colors ?? [AppColors.gradientColor1, AppColors.primaryColor],
  );
}

class AnimatedText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final List<Color>? colors;

  const AnimatedText({
    super.key,
    required this.text,
    required this.style,
    this.colors,
  });

  @override
  Widget build(BuildContext context) => AnimatedTextKit(
    totalRepeatCount: 3000,
    pause: const Duration(milliseconds: 1000),
    animatedTexts: [
      ColorizeAnimatedText(
        text,
        textStyle: style,
        colors:
            colors ??
            [
              AppColors.whiteColor,
              AppColors.color1A1A1A,
              AppColors.primaryColor,
            ],
      ),
    ],
  );
}
