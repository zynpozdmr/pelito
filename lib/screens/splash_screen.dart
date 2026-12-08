import 'dart:math';

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'login_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _idleController;

  late Animation<double> _run;
  late Animation<double> _celebrate;
  late Animation<double> _textFade;
  late Animation<Offset> _textSlide;

  bool _navigated = false;

  static const double _peliHeight = 130;
  static const double _peliWidth = _peliHeight * 458 / 691;
  static const double _acornSize = 88;
  static const double _groundY = 16;

  static const double _stopGap = 14;

  static const double _acornGrowth = _acornSize * (1.16 - 1) / 2;
  static const double _sidePadding = 24;
  static const int _hops = 5;
  static const double _hopHeight = 22;

  @override
  void initState() {
    super.initState();

    _mainController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2500),
    );

    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _run = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.0, 0.78, curve: Curves.easeInOut),
    );

    _celebrate = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.78, 1.0, curve: Curves.easeOut),
    );

    _textFade = CurvedAnimation(
      parent: _mainController,
      curve: const Interval(0.15, 0.55, curve: Curves.easeIn),
    );

    _textSlide = Tween<Offset>(begin: const Offset(0, 0.4), end: Offset.zero).animate(
      CurvedAnimation(
        parent: _mainController,
        curve: const Interval(0.15, 0.6, curve: Curves.easeOutCubic),
      ),
    );

    _mainController.addStatusListener((status) {
      if (status == AnimationStatus.completed) _goToLogin();
    });

    _mainController.forward();
  }

  void _goToLogin() {
    if (_navigated || !mounted) return;
    _navigated = true;

    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 500),
        pageBuilder: (context, animation, secondaryAnimation) => const LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          return FadeTransition(opacity: animation, child: child);
        },
      ),
    );
  }

  @override
  void dispose() {
    _mainController.dispose();
    _idleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.splashBackground,
      body: SafeArea(
        child: Column(
          children: [
            const Spacer(flex: 3),
            SizedBox(
              height: _peliHeight + _hopHeight + 40,
              child: LayoutBuilder(
                builder: (context, constraints) => _buildTrack(constraints.maxWidth),
              ),
            ),
            const Spacer(flex: 2),

            FadeTransition(
              opacity: _textFade,
              child: SlideTransition(
                position: _textSlide,
                child: const Column(
                  children: [
                    Text('Pelito', style: AppTextStyles.displayLarge),
                    SizedBox(height: 6),
                    Text('Find your little joy', style: AppTextStyles.caption),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 56),
          ],
        ),
      ),
    );
  }

  Widget _buildTrack(double width) {
    final maxLeft = width -
        _sidePadding * 2 -
        _acornSize -
        _acornGrowth -
        _stopGap -
        _peliWidth;

    return AnimatedBuilder(
      animation: Listenable.merge([_mainController, _idleController]),
      builder: (context, _) {
        final t = _run.value;
        final c = _celebrate.value;
        final idle = _idleController.value;

        final runHop = sin(t * pi * _hops).abs() * _hopHeight;
        final happyHop = sin(c * pi) * 10;
        final peliLift = (t < 1 ? runHop : 0) + happyHop;
        final peliTilt = t < 1 ? sin(t * pi * _hops * 2) * 0.07 : 0.0;

        final acornJump = sin(c * pi) * 18;
        final acornScale = (0.96 + idle * 0.08) + sin(c * pi) * 0.12;
        final acornSwing = (idle - 0.5) * 0.14 + sin(c * pi * 2) * 0.12;
        final glow = 0.35 + idle * 0.25 + c * 0.4;

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: _sidePadding,
              right: _sidePadding,
              bottom: _groundY - 2,
              child: Container(
                height: 2,
                decoration: BoxDecoration(
                  color: AppColors.outline,
                  borderRadius: BorderRadius.circular(1),
                ),
              ),
            ),

            Positioned(
              right: _sidePadding,
              bottom: _groundY + acornJump,
              child: Transform.rotate(
                angle: acornSwing,
                child: Transform.scale(
                  scale: acornScale,
                  child: _GlowingAcorn(size: _acornSize, glow: glow),
                ),
              ),
            ),

            Positioned(
              left: _sidePadding + maxLeft * t,
              bottom: _groundY + peliLift,
              child: Transform.rotate(
                angle: peliTilt,
                child: Image.asset(
                  'assets/images/peli_transparent.png',
                  height: _peliHeight,
                  width: _peliWidth,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _GlowingAcorn extends StatelessWidget {
  final double size;

  final double glow;

  const _GlowingAcorn({required this.size, required this.glow});

  @override
  Widget build(BuildContext context) {
    final strength = glow.clamp(0.0, 1.0);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: Colors.white, width: 3),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFFFB877).withValues(alpha: 0.55 * strength),
            blurRadius: 14 + 22 * strength,
            spreadRadius: 2 + 8 * strength,
          ),
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.12),
            blurRadius: 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: ClipOval(
        child: Transform.scale(
          scale: 1.35,
          child: Image.asset('assets/images/acorn.jpeg', fit: BoxFit.cover),
        ),
      ),
    );
  }
}
