import 'package:flutter/material.dart';

class CustomPageRoute<T> extends MaterialPageRoute<T> {
  CustomPageRoute({
    required super.builder,
    required RouteSettings super.settings,
  });

  @override
  Widget buildTransitions(BuildContext context, Animation<double> animation, Animation<double> secondaryAnimation, Widget child) {
    if (settings.name == '/') {
      return child;
    }

    const begin = Offset(1.0, 0.0);
    const end = Offset.zero;
    final curveTween = CurveTween(curve: Curves.easeOutQuart);

    final slideAnimation = Tween(begin: begin, end: end).animate(
      CurvedAnimation(
        parent: animation,
        curve: curveTween.curve,
      ),
    );

    final fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: animation,
        curve: curveTween.curve,
      ),
    );

    return SlideTransition(
      position: slideAnimation,
      child: FadeTransition(
        opacity: fadeAnimation,
        child: child,
      ),
    );
  }
}
