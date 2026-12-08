import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class PeliMascot extends StatefulWidget {
  final double size;

  final Color backgroundColor;

  final double hopHeight;

  const PeliMascot({
    super.key,
    this.size = 120,
    this.backgroundColor = AppColors.peliBackground,
    this.hopHeight = 6,
  });

  @override
  State<PeliMascot> createState() => _PeliMascotState();
}

class _PeliMascotState extends State<PeliMascot>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scale;
  late Animation<double> _offset;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    _scale = Tween<double>(begin: 1.0, end: 1.04).animate(curve);
    _offset = Tween<double>(begin: 0, end: -widget.hopHeight).animate(curve);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(widget.size * 0.18);

    return SizedBox(
      width: widget.size,
      height: widget.size,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          return Transform.translate(
            offset: Offset(0, _offset.value),
            child: Transform.scale(scale: _scale.value, child: child),
          );
        },
        child: Container(
          decoration: BoxDecoration(
            color: widget.backgroundColor,
            borderRadius: radius,
          ),
          child: ClipRRect(
            borderRadius: radius,
            child: Image.asset(
              'assets/images/peli.png',
              width: widget.size,
              height: widget.size,
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}
