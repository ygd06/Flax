import 'package:flax/widgets/loader.dart';
import 'package:flutter/material.dart';

import '../../theme/colors.dart';

enum ButtonType { elevated, filled, outlined, text, tonal }

enum ButtonVariant { themed, themedSecondary, primary, secondary, neutral, success, warning, danger, info }

enum ButtonSize  { nano, ultraSmall, small, medium, large }

const sizes = {ButtonSize.nano: Size(50, 20), ButtonSize.ultraSmall: Size(50, 27), ButtonSize.small: Size(50, 32), ButtonSize.medium: Size(50, 44), ButtonSize.large: Size(50, 58)};

const fontSizes = {ButtonSize.nano: 12.0, ButtonSize.small: 14.0, ButtonSize.medium: 16.0, ButtonSize.large: 20.0};

class FlaxButton extends StatelessWidget {
  const FlaxButton({super.key, required this.child, this.type = ButtonType.filled, this.variant = ButtonVariant.primary, this.size = ButtonSize.medium, this.isLoading = false, this.onPressed, this.icon, this.style});

  final Widget child;
  final ButtonVariant variant;
  final ButtonSize size;
  final ButtonType type;
  final Function()? onPressed;
  final bool isLoading;
  final Widget? icon;
  final ButtonStyle? style;

  static final buttonStyle = ButtonStyle(
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
    textStyle: WidgetStateProperty.all<TextStyle>(const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
    minimumSize: const WidgetStatePropertyAll(Size(50, 44)),
  );

  @override
  Widget build(BuildContext context) {
    var mainColor = primaryTextColor;
    var secondColor = Colors.white;
    var minimumSize = sizes[size];
    var textStyle = TextStyle( fontSize: fontSizes[size], fontWeight: FontWeight.w600);

    switch (variant) {
      case ButtonVariant.primary:
        mainColor = primaryColor;
        secondColor = Colors.black;
        break;

      case ButtonVariant.themedSecondary:
        mainColor = const Color.fromRGBO(245, 229, 255, 1);
        secondColor = const Color.fromRGBO(143, 0, 255, 1);
        break;

      case ButtonVariant.secondary:
        mainColor = secondaryColor;
        secondColor = Colors.white;
        break;

      case ButtonVariant.themed:
        mainColor = primaryColor;
        secondColor = Colors.white;
        break;

      case ButtonVariant.neutral:
        mainColor = Colors.black87;
        secondColor = Colors.white;
        break;

      case ButtonVariant.success:
        mainColor = Colors.green;
        secondColor = Colors.white;
        break;

      case ButtonVariant.warning:
        mainColor = Colors.amber;
        secondColor = Colors.white;
        break;

      case ButtonVariant.danger:
        mainColor = const Color.fromRGBO(239, 18, 18, 1.0);
        secondColor = Colors.white;
        break;

      case ButtonVariant.info:
        mainColor = const Color.fromRGBO(255, 249, 233, 1);
        secondColor = Colors.white;
        break;
    }

    var btnStyle = FilledButton.styleFrom(
      backgroundColor: mainColor,
      foregroundColor: secondColor,
      // disabledBackgroundColor: ,
      // disabledForegroundColor: Colors.grey,
      minimumSize: minimumSize,
      textStyle: textStyle,
    ).merge(style);

    switch (type) {
      case ButtonType.elevated:
        btnStyle = ElevatedButton.styleFrom(elevation: 2, surfaceTintColor: mainColor, foregroundColor: mainColor, shadowColor: mainColor.withOpacity(0.7), minimumSize: minimumSize, textStyle: textStyle).merge(style);
        if (icon != null) {
          return ElevatedButton.icon(onPressed: onPressed, icon: icon!, style: btnStyle, label: makeChild(mainColor));
        } else {
          return ElevatedButton(onPressed: onPressed, style: btnStyle, child: makeChild(mainColor));
        }

      case ButtonType.filled:
        if (icon != null) {
          return FilledButton.icon(onPressed: onPressed, icon: icon!, style: btnStyle, label: makeChild(secondColor));
        } else {
          return FilledButton(onPressed: onPressed, style: btnStyle, child: makeChild(secondColor));
        }

      case ButtonType.outlined:
        btnStyle = OutlinedButton.styleFrom(backgroundColor: Colors.transparent, foregroundColor: mainColor, iconColor: mainColor, minimumSize: minimumSize, textStyle: textStyle)
            .copyWith(
              side: WidgetStateProperty.resolveWith<BorderSide>((Set<WidgetState> states) {
                if (!states.contains(WidgetState.disabled)) {
                  return BorderSide(width: 1, color: mainColor);
                }
                return const BorderSide(width: 1, color: Colors.grey);
              }),
            )
            .merge(style);
        if (icon != null) {
          return OutlinedButton.icon(
            onPressed: onPressed,
            icon: IconTheme(
              data: IconThemeData(color: mainColor,size: fontSizes[size]),
              child: icon!,
            ),
            style: btnStyle,
            label: makeChild(mainColor),
          );
        } else {
          return OutlinedButton(onPressed: onPressed, style: btnStyle, child: makeChild(mainColor));
        }

      case ButtonType.text:
        btnStyle = TextButton.styleFrom(
          alignment: Alignment.center ,
            backgroundColor: secondColor, foregroundColor: mainColor, minimumSize: minimumSize, textStyle: textStyle).merge(style);
        if (icon != null) {
          return TextButton.icon(onPressed: onPressed, icon: icon!, style: btnStyle, label: makeChild(mainColor));
        } else {
          return TextButton(onPressed: onPressed, style: btnStyle, child: makeChild(mainColor));
        }

      case ButtonType.tonal:
        btnStyle = FilledButton.styleFrom(backgroundColor: mainColor.withOpacity(0.2), foregroundColor: mainColor, surfaceTintColor: mainColor, minimumSize: minimumSize, textStyle: textStyle).merge(style);
        if (icon != null) {
          return FilledButton.tonalIcon(onPressed: onPressed, icon: icon!, style: btnStyle, label: makeChild(mainColor));
        } else {
          return FilledButton.tonal(onPressed: onPressed, style: btnStyle, child: makeChild(mainColor));
        }
    }
  }

  Widget makeChild(Color loaderColor) {
    return isLoading ? Container(constraints: const BoxConstraints(maxHeight: 40, minWidth: 50), child: const Loader()) : child;
  }
}
