import 'package:flutter/material.dart';

/// Implicitly animates numeric metric changes on the Dashboard (e.g. 0 -> 1200 or 0% -> 80%).
class AppAnimatedCounter extends StatelessWidget {
  const AppAnimatedCounter({
    required this.value,
    required this.builder,
    this.duration = const Duration(milliseconds: 600),
    this.curve = Curves.easeOutCubic,
    super.key,
  });

  final Curve curve;
  final Duration duration;
  final double value;
  final Widget Function(BuildContext context, double animatedValue) builder;

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: value),
      duration: duration,
      curve: curve,
      builder: (BuildContext context, double animatedVal, Widget? child) =>
          builder(context, animatedVal),
    );
  }
}
