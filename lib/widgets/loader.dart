import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class Loader extends StatelessWidget {
  final double height;
  final double width;

  const Loader({
    super.key,
    this.height = 50,
    this.width = 50
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: height,
        width: width,
        child: const LoaderLottie(),
      ),
    );
  }
}

class LoaderLottie extends StatelessWidget {
  const LoaderLottie({super.key});

  @override
  Widget build(BuildContext context) {
    return Lottie.asset(
      'assets/animations/loader.json',
      fit: BoxFit.fitHeight,
      frameRate: FrameRate(30),
    );
  }
}