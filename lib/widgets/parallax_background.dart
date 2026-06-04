import 'package:flutter/material.dart';

class ParallaxBackground extends StatelessWidget {
  final double scrollOffset;
  final List<Color> gradient;
  final String icon;

  const ParallaxBackground({
    super.key,
    required this.scrollOffset,
    required this.gradient,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Base Gradient
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: gradient,
            ),
          ),
        ),

        // Far Layer (Slow)
        _buildLayer(
          offset: scrollOffset * 0.2,
          opacity: 0.05,
          size: 150,
          spacing: 300,
        ),

        // Middle Layer
        _buildLayer(
          offset: scrollOffset * 0.5,
          opacity: 0.1,
          size: 100,
          spacing: 200,
        ),

        // Near Layer (Fast)
        _buildLayer(
          offset: scrollOffset * 1.0,
          opacity: 0.15,
          size: 60,
          spacing: 150,
        ),
      ],
    );
  }

  Widget _buildLayer({
    required double offset,
    required double opacity,
    required double size,
    required double spacing,
  }) {
    return Positioned.fill(
      child: Opacity(
        opacity: opacity,
        child: LayoutBuilder(
          builder: (context, constraints) {
            int count = (constraints.maxWidth / spacing).ceil() + 2;
            return Stack(
              children: List.generate(count, (i) {
                double left = (i * spacing + (offset % spacing)) - spacing;
                return Positioned(
                  left: left,
                  top: (i % 3) * (constraints.maxHeight / 3) + 50,
                  child: Text(
                    icon,
                    style: TextStyle(fontSize: size),
                  ),
                );
              }),
            );
          },
        ),
      ),
    );
  }
}
