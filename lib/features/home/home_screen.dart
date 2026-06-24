import 'dart:io';
import 'package:flax/constants.dart';
import 'package:flax/core/data/data_provider.dart';
import 'package:flax/core/data/user_provider.dart';
import 'package:flax/features/auth/provider/login_provider.dart';
import 'package:flax/features/home/provider/home_provider.dart';
import 'package:flax/routes/routesPath.dart'; // Ensure RoutesPath is imported
import 'package:flax/shared_preferences.dart'; // Added import for UserSharedPreferences
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/utils/utils.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/loader.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => HomeScreenState();
}

class HomeScreenState extends State<HomeScreen> {
  bool _updateDialogShown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DataProvider>().init();
    });
  }

  @override
  Widget build(BuildContext context) {
    final dataProvider = context.watch<DataProvider>();
    final userProvider = context.watch<UserProvider>();
    final homeProvider = context.watch<HomeProvider>();

    if (dataProvider.versionStatus == VersionStatus.maintenance) {
      return _buildErrorScreen(
          "Under Maintenance",
          "The system is currently undergoing scheduled maintenance. Please check back later.",
          "Close App",
              () => SystemNavigator.pop());
    }

    if (dataProvider.versionStatus == VersionStatus.forceUpdate) {
      return _buildForceUpdateScreen();
    }

    if (dataProvider.versionStatus == VersionStatus.loading || userProvider.isLoading) {
      return const Scaffold(body: Center(child: Loader()));
    }


    if (userProvider.seller == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        await UserSharedPreferences.clear();

        if (context.mounted) {
          Navigator.pushNamedAndRemoveUntil(
              context,
              RoutePath.loginScreen,
                  (route) => false
          );
        }
      });
      return const Scaffold(body: Center(child: Loader()));
    }

    if (userProvider.seller!.status.toLowerCase() != 'active') {
      return _buildErrorScreen(
        "Account Suspended",
        "Your account has been suspended by the administrator. Please contact support.",
        "Logout",() async {
        await context.read<LoginProvider>().logoutUser(context);
      },);
    }

    if (dataProvider.versionStatus == VersionStatus.updateAvailable && !_updateDialogShown) {
      Future.microtask(() {
        if (context.mounted) {
          _showOptionalUpdateDialog(context);
          setState(() => _updateDialogShown = true);
        }
      });
    }

    final List<Map<String, String>> tabs = [
      {'key': 'Dashboard', 'label': 'Dashboard'},
      {'key': 'Orders', 'label': 'Orders'},
      {'key': 'Catalog', 'label': 'Catalog'},
      {'key': 'Store', 'label': 'Store'},
    ];

    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (didPop) return;
        if (homeProvider.currentTab == "Dashboard") {
          _showExitConfirmation(context);
        } else {
          homeProvider.onChangeTab("Dashboard");
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: primaryScaffoldColor,
        body: homeProvider.getSelectedTab(),
        bottomNavigationBar: _buildCustomNavBar(context, homeProvider, tabs),
      ),
    );
  }

  Widget _buildCustomNavBar(BuildContext context, HomeProvider homeProvider, List<Map<String, String>> tabs) {
    final Color selectedColor = secondaryColor;
    final Color unselectedColor = Colors.grey.shade600;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: primaryScaffoldColor,
        border: BoxBorder.all(color: primaryWidgetColor)
      ),
      child: SafeArea(
        minimum: EdgeInsets.all(0),
        child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: tabs.map((tab) {
          bool isSelected = homeProvider.currentTab == tab['key'];

          Widget icon;
          switch (tab['key']) {
            case 'Dashboard':
              icon = Icon(  FontAwesomeIcons.chartPie, color: isSelected ? selectedColor : unselectedColor, size: 22);
              break;
            case 'Orders':
              icon = FaIcon(FontAwesomeIcons.boxOpen, color: isSelected ? selectedColor : unselectedColor, size: 20);
              break;
            case 'Catalog':
              icon = FaIcon(FontAwesomeIcons.grip, color: isSelected ? selectedColor : unselectedColor, size: 20);
              break;
            case 'Store':
              icon = FaIcon(FontAwesomeIcons.store, color: isSelected ? selectedColor : unselectedColor, size: 20);
              break;
            default:
              icon = Icon(CupertinoIcons.circle, color: isSelected ? selectedColor : unselectedColor, size: 24);
          }

          return Expanded(
            child: PressableSplashLess(
              onTap: () => homeProvider.onChangeTab(tab['key']!),

              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  icon,
                  const SizedBox(height: 4),
                  Text(
                    tab['label']!,
                    style: TextStyle(
                      color: isSelected ? selectedColor : unselectedColor,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          );
        }).toList(),
      ),)
    );
  }

  Widget _buildForceUpdateScreen() {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.system_update, size: 80, color: Colors.redAccent),
              const SizedBox(height: 24),
              const Text('Update Required', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 24)),
              const SizedBox(height: 16),
              Text(
                'This version of the app is outdated. Please update to continue using $appName.',
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 14, color: Colors.grey),
              ),
              const SizedBox(height: 32),
              FlaxButton(
                onPressed: _openStore,
                variant: ButtonVariant.success,
                child: const Text('Update Now'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildErrorScreen(String title, String message, String btnText, VoidCallback onPressed) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.lock_outline, size: 80, color: Colors.orange),
              const SizedBox(height: 24),
              Text(title, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              Text(message, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16, color: Colors.grey)),
              const SizedBox(height: 32),
              FlaxButton(
                onPressed: onPressed,
                variant: ButtonVariant.neutral,
                child: Text(btnText),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showOptionalUpdateDialog(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('App Update Available', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700)),
        content: const Text(
          'A new version is available! Update now for the latest features.',
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14),
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          FlaxButton(
            variant: ButtonVariant.neutral,
            onPressed: () => Navigator.pop(context),
            child: const Text('Later'),
          ),
          FlaxButton(
            variant: ButtonVariant.success,
            onPressed: () {
              Navigator.pop(context);
              _openStore();
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  void _showExitConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          title: const Text('Exit $appName?', textAlign: TextAlign.center, style: TextStyle(fontWeight: FontWeight.w700, fontSize: 20)),
          content: const Text('Are you sure you want to leave?', style: TextStyle(fontSize: 14), textAlign: TextAlign.center),
          actionsAlignment: MainAxisAlignment.center,
          actions: <Widget>[
            FlaxButton(
              variant: ButtonVariant.danger,
              onPressed: () => SystemNavigator.pop(),
              child: const Text('Exit'),
            ),
            FlaxButton(
              variant: ButtonVariant.neutral,
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
          ],
        );
      },
    );
  }

  Future<void> _openStore() async {
    final Uri link = Platform.isAndroid ? Uri.parse(playStoreLink) : Uri.parse(appStoreLink);
    await openWebPage(link.toString());
  }
}
