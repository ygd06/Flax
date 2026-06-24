import 'package:firebase_core/firebase_core.dart';
import 'package:flax/core/data/store_provider.dart';
import 'package:flax/core/data/user_provider.dart';
import 'package:flax/features/auth/provider/login_provider.dart';
import 'package:flax/routes/router.dart';
import 'package:flax/shared_preferences.dart';
import 'package:flax/theme/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/data/data_provider.dart';
import 'features/auth/login_screen.dart';
import 'features/category/provider/manage_categories_provider.dart';
import 'features/home/home_screen.dart';
import 'features/home/provider/home_provider.dart';
import 'features/items/providers/catalog_tab_provider.dart';
import 'firebase_options.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  await UserSharedPreferences.init();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LoginProvider()),
        ChangeNotifierProvider(create: (_) => DataProvider()),
        ChangeNotifierProvider(create: (_) => StoreProvider()),
        ChangeNotifierProvider(create: (_) => UserProvider()),
        ChangeNotifierProvider(create: (_) => HomeProvider()),
        ChangeNotifierProvider(create: (_) => ManageCategoriesProvider()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    String? uid = UserSharedPreferences.getUid();

    return MaterialApp(
      onGenerateRoute: generateRoute,
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      home: uid == null ? const LoginScreen() : const HomeScreen(),
    );
  }
}