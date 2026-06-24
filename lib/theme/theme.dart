import 'package:flax/widgets/buttons/button.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'colors.dart';

class AppTheme {
  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      visualDensity: const VisualDensity(vertical: 1, horizontal: 1),
      colorScheme: ColorScheme.fromSeed(
        seedColor: secondaryWidgetColor,
        brightness: Brightness.light,
        primary: secondaryWidgetColor,
      ),
      primaryColorLight: primaryColor,
      primaryColorDark: primaryDarkColor,
      canvasColor: surfaceColor,
      scaffoldBackgroundColor: primaryScaffoldColor,
      expansionTileTheme: ExpansionTileThemeData(
        backgroundColor: Colors.transparent,
        shape: Border.all(color: Colors.transparent, width: 0),
        tilePadding: EdgeInsets.zero,
      ),
      // cardColor: const Color(0xffffffff),
      // dividerColor: const Color(0x1FCBC7D4),
      // focusColor: const Color(0x1AFFE0B4),
      // hoverColor: const Color(0xffDEC29B),
      highlightColor: Colors.grey.shade100.withOpacity(0.2),
      splashColor: Colors.green.shade100.withOpacity(0.4),
      unselectedWidgetColor: Colors.grey.shade400,
      disabledColor: Colors.grey.shade200,
      toggleButtonsTheme: const ToggleButtonsThemeData(
        //toggle button theme
      ),
      // secondaryHeaderColor: Colors.grey,
      // dialogBackgroundColor: Colors.white,
      // indicatorColor: Colors.white,
      // hintColor: Colors.grey,
      primaryTextTheme: GoogleFonts.josefinSansTextTheme(
        Typography.blackMountainView,
      ).apply(
        bodyColor: primaryTextColor,
      ),
      textTheme: GoogleFonts.josefinSansTextTheme(
        Typography.blackMountainView,
      ).apply(
        bodyColor: primaryTextColor,
      ),
      appBarTheme: AppBarTheme(
        surfaceTintColor: primaryScaffoldColor,
        foregroundColor: primaryScaffoldColor,
        elevation: 0,
        shadowColor: Colors.grey.withOpacity(0.2),
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
        //app bar theme
      ),
      bottomAppBarTheme: const BottomAppBarThemeData(
        // bottom app bar theme
      ),
      inputDecorationTheme: InputDecorationTheme(
          isDense: true,
          labelStyle: const TextStyle(color: Colors.black, fontSize: 18),
          hintStyle: const TextStyle(color: Colors.black, fontSize: 18),
          activeIndicatorBorder: const BorderSide(color: Colors.black),
          outlineBorder: const BorderSide(color: Colors.black),
          focusedBorder: UnderlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(color: Colors.black, width: 2),
          ),
          enabledBorder: const UnderlineInputBorder(
            //  borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide(color: Colors.black, width: 1),
          ),
          border: const UnderlineInputBorder(
            borderSide: BorderSide(color: Colors.black, width: 1),
          )

        // default values for InputDecorator, TextField, and TextFormField
      ),
      iconTheme: const IconThemeData(color: primaryIconColor),
      primaryIconTheme: const IconThemeData(color: primaryIconColor),

      sliderTheme: const SliderThemeData(
        // slider themes
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: Colors.white,
        labelPadding: const EdgeInsets.all(0),
        // labelStyle: TextStyle(color: Colors.black),
        unselectedLabelColor: Colors.white70,
        indicator: UnderlineTabIndicator(
          borderRadius: BorderRadius.circular(6),
          insets: const EdgeInsets.symmetric(horizontal: 8),
          borderSide: const BorderSide(width: 2.5, color: Colors.white),
        ),
        indicatorSize: TabBarIndicatorSize.tab,
        // indicatorColor: Colors.white,
        // dividerColor: Colors.transparent,
      ),
      tooltipTheme: const TooltipThemeData(
        // tool tip theme
      ),
      cardTheme: const CardThemeData(
        // card theme
      ),
      chipTheme: const ChipThemeData(
          backgroundColor: Color(0xff936F3E),
          disabledColor: Color(0xaaF5E0C3),
          shape: StadiumBorder(),
          brightness: Brightness.light,
          labelPadding: EdgeInsets.all(8),
          labelStyle: TextStyle(),
          padding: EdgeInsets.all(8),
          secondaryLabelStyle: TextStyle(),
          secondarySelectedColor: Colors.white38,
          selectedColor: Colors.white
        // chip theme
      ),
      platform: TargetPlatform.android,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      applyElevationOverlayColor: true,
      pageTransitionsTheme: const PageTransitionsTheme(
        //page transition theme
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: primaryDarkColor,
        selectionHandleColor: primaryDarkColor,
        selectionColor: primaryWidgetColor
      ),
      snackBarTheme: const SnackBarThemeData(
        // snack bar theme
      ),
      dialogTheme: const DialogThemeData(
        // dialog theme
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        // floating action button theme
      ),
      navigationRailTheme: const NavigationRailThemeData(
        // navigation rail theme
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        selectedItemColor: secondaryWidgetColor,
        backgroundColor: Colors.white,
        unselectedItemColor: Colors.grey,
        elevation: 1,
        type: BottomNavigationBarType.fixed,
        enableFeedback: false,
      ),
      typography: Typography.material2018(),
      cupertinoOverrideTheme: CupertinoThemeData(
        primaryColor: primaryDarkColor,
      ),
      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.transparent,
        elevation: 0,
        //bottom sheet theme
      ),
      popupMenuTheme: const PopupMenuThemeData(
        //pop menu theme
      ),
      bannerTheme: const MaterialBannerThemeData(
        // material banner theme
      ),
      dividerTheme: const DividerThemeData(
        //divider, vertical divider theme
      ),
      fontFamily: 'Haskoy',
      splashFactory: InkSplash.splashFactory,
      buttonTheme: ButtonThemeData(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      filledButtonTheme: FilledButtonThemeData(style: FlaxButton.buttonStyle),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: FlaxButton.buttonStyle.copyWith(
          side: WidgetStateProperty.resolveWith<BorderSide>((Set<WidgetState> states) {
            if (!states.contains(WidgetState.disabled)) {
              return BorderSide(width: 1, color: secondaryWidgetColor);
            }
            return const BorderSide(width: 1, color: Colors.grey);
          }),
          // side: const MaterialStatePropertyAll(BorderSide(width: 1, color: primaryColor)),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(style: FlaxButton.buttonStyle),
      textButtonTheme: TextButtonThemeData(style: FlaxButton.buttonStyle),
    );
  }
}

TextStyle subHeading = const TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.bold,
  color: primaryTextColor,
  letterSpacing: 0.5,
);
TextStyle textInfoStyle = const TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w400,
  color: primaryTextColor,
  letterSpacing: 0.5,
  overflow: TextOverflow.ellipsis,
);
TextStyle textInfoNumericStyle = const TextStyle(
  fontSize: 30,
  fontWeight: FontWeight.w400,
  color: Colors.green,
);
TextStyle subHeadingWarning = const TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w600,
  color: primaryErrorColor,
);
TextStyle textInfoErrorStyle = const TextStyle(
  fontSize: 16,
  fontWeight: FontWeight.w400,
  color: primaryErrorColor,
  letterSpacing: 0.5,
  overflow: TextOverflow.ellipsis,
);
TextStyle subTitleStyle = const TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w800,
  color: primaryTextColor,
  letterSpacing: 0.5,
);
TextStyle dataStyle = const TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w500,
  color: primaryTextColor,
  letterSpacing: 1,
);
TextStyle headingStyle = const TextStyle(
  fontSize: 22,
  fontWeight: FontWeight.bold,
  color: primaryTextColor,
  letterSpacing: 0.5,
);
