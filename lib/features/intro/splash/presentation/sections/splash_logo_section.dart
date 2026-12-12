import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:pic_color/features/intro/splash/presentation/cubit/splash_cubit.dart';
import 'package:pic_color/features/intro/splash/presentation/widgets/splash_logo_mark.dart';

/// Plays the logo reveal, then asks [SplashCubit] for the start destination.
class SplashLogoSection extends StatefulWidget {
  const SplashLogoSection({super.key});

  @override
  State<SplashLogoSection> createState() => _SplashLogoSectionState();
}

class _SplashLogoSectionState extends State<SplashLogoSection>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _opacity = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.0, 0.6, curve: Curves.easeOut),
    );
    // Starts where the native launch screen left the mark, then a small
    // breath, so the hand over does not jump.
    _scale = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 1, end: 1.08), weight: 1),
      TweenSequenceItem(tween: Tween(begin: 1.08, end: 1), weight: 1),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
    _controller.forward().whenComplete(() {
      if (mounted) context.read<SplashCubit>().decideStartDestination();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SplashLogoMark(opacity: _opacity, scale: _scale),
    );
  }
}
