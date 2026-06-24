import 'package:flax/theme/colors.dart';
import 'package:flutter/material.dart';
class Pressable extends StatelessWidget {
  const Pressable({super.key, this.onTap, this.onHover, this.onLongPress, required this.child, this.onTapDown, this.borderRadius});
  final Widget child;
  final Function()? onTap;
  final Function()? onLongPress;
  final BorderRadius? borderRadius;
  final void Function()? onHover;
  final Function(TapDownDetails)? onTapDown;

  @override
  Widget build(BuildContext context) {
    return onTap != null
        ? Material(
            color: Colors.transparent,
            child: InkWell(splashColor: primaryColorLight, onTap: onTap, onLongPress: onLongPress, onTapDown: onTapDown,
                borderRadius: borderRadius,
                onHover: (onHov) => onHover, child: child),
          )
        : child;
  }
}

class PressableSplashLess extends StatelessWidget {
  const PressableSplashLess({super.key, this.onTap, this.onHover, this.onLongPress, required this.child, this.onTapDown});

  final Widget child;
  final Function()? onTap;
  final Function()? onLongPress;
  final void Function()? onHover;
  final Function(TapDownDetails)? onTapDown;

  @override
  Widget build(BuildContext context) {
    return onTap != null
        ? Material(
            color: Colors.transparent,
            child: InkWell(splashColor: Colors.transparent, hoverColor: Colors.transparent, onTap: onTap, onLongPress: onLongPress, onTapDown: onTapDown, onHover: (onHov) => onHover, child: child),
          )
        : child;
  }
}
