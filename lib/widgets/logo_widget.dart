import 'package:flutter/material.dart';

class LogoWidget extends StatelessWidget {
  const LogoWidget({super.key, this.radius = 40});

  final double radius;

  @override
  Widget build(BuildContext context) {
    final double size = radius * 2;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle, // cercle parfait
        image: const DecorationImage(
          image: AssetImage('assets/images/logo_sikapay_black.png'),
          fit: BoxFit.contain, // couvre tout le cercle, style “boule”
        ),
      ),
    );
  }
}
