import 'package:flax/constants.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/utils/utils.dart';
import 'package:flutter/material.dart';
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.pressable = true, this.overlap = false, this.sizeFree = false});
  final bool sizeFree;
  final bool pressable;
  final bool overlap;
  @override
  Widget build(BuildContext context) {
    return Pressable(
      onTap: pressable
          ? () {
              openWebPage(companyWebsiteLink);
            }
          : null,
      child: Container(
        padding: EdgeInsets.all(12),
        clipBehavior: overlap ? Clip.none : Clip.antiAlias,
        decoration: const BoxDecoration(
          gradient: LinearGradient(colors: [Color.fromRGBO(252, 238, 212, 1), Color.fromRGBO(211, 240, 250, 1)]),
          shape: BoxShape.circle,
        ),
        child: Image.asset(width: sizeFree ? null : MediaQuery.sizeOf(context).width * 0.25, height: sizeFree ? null : MediaQuery.sizeOf(context).width * 0.25, fit: BoxFit.contain, "assets/images/app_logo.png"),
      ),
    );
  }
}
