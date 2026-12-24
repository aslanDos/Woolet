import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';
import 'package:woolet/app/router/app_routes.dart';
import 'package:woolet/shared/constants/app_constants.dart';

class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final size = math.min(220.0, MediaQuery.sizeOf(context).shortestSide * .54);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: TweenAnimationBuilder<double>(
              duration: reduceMotion
                  ? Duration.zero
                  : const Duration(milliseconds: 1100),
              tween: Tween(begin: 0.0, end: 1.0),
              onEnd: () {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (context.mounted &&
                      ModalRoute.isCurrentOf(context) == true) {
                    context.go(AppRoutes.home);
                  }
                });
              },
              child: Text(
                'Woolet',
                textScaler: TextScaler.noScaling,
                style: theme.textTheme.headlineLarge!.copyWith(
                  fontSize: size * .24,
                  height: 1.1,
                  letterSpacing: -size * .013,
                ),
              ),
              builder: (context, t, title) {
                final reveal = const Interval(
                  .245,
                  .63,
                  curve: Curves.easeOut,
                ).transform(t);
                return Column(
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacings.space10,
                  children: [
                    SizedBox.square(dimension: size, child: _SplashFox(t)),
                    Opacity(
                      opacity: reveal,
                      child: Transform.translate(
                        offset: Offset(0, 9 * (1 - reveal)),
                        child: title,
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _SplashFox extends StatelessWidget {
  const _SplashFox(this.progress);

  final double progress;

  // One flick with a smaller return swing. Angles are in radians.
  double _swing(double start, double end) {
    final t = Interval(start, end).transform(progress);
    return math.sin(2 * math.pi * t) * math.sin(math.pi * t) * (1 - t) * 1.9;
  }

  @override
  Widget build(BuildContext context) {
    final entry = const Interval(
      0,
      .58,
      curve: Curves.easeOutBack,
    ).transform(progress);
    return Opacity(
      opacity: const Interval(0, .26).transform(progress),
      child: Transform.scale(
        alignment: Alignment.bottomCenter,
        scale: .78 + .22 * entry,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Transform.rotate(
              alignment: const Alignment(-.075, .36),
              angle: -.105 * _swing(.18, .955),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Transform.rotate(
                    alignment: const Alignment(-.46, -.23),
                    angle: -.19 * _swing(.355, .773),
                    child: SvgPicture.asset('assets/mascots/splash_left.svg'),
                  ),
                  Transform.rotate(
                    alignment: const Alignment(.37, -.23),
                    angle: .19 * _swing(.455, .873),
                    child: SvgPicture.asset('assets/mascots/splash_right.svg'),
                  ),
                  SvgPicture.asset('assets/mascots/splash_face.svg'),
                ],
              ),
            ),
            Transform.rotate(
              alignment: const Alignment(-.505, .37),
              angle: -.157 * _swing(.20, .955),
              child: SvgPicture.asset('assets/mascots/splash_tail.svg'),
            ),
          ],
        ),
      ),
    );
  }
}
