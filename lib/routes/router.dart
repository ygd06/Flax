import 'package:flax/features/auth/forgot_password_screen.dart';
import 'package:flax/features/auth/login_screen.dart';
import 'package:flax/features/auth/sign_up_screen.dart';
import 'package:flax/features/category/category_options_add_item.dart';
import 'package:flax/features/category/manage_categories_screen.dart';
import 'package:flax/features/category/manage_sub_categories_screen.dart';
import 'package:flax/features/category/sub_category_options_add_item_screen.dart';
import 'package:flax/features/home/home_screen.dart';
import 'package:flax/features/items/add_item_screen.dart';
import 'package:flax/features/items/edit_item_screen.dart';
import 'package:flax/features/items/item_screen.dart';
import 'package:flax/features/profile/edit_profile.dart';
import 'package:flax/features/profile/profile_screen.dart';
import 'package:flax/features/store/store_screen.dart';
import 'package:flax/features/store/store_setup_screen.dart';
import 'package:flax/models/attachment_model.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/models/seller_model.dart';
import 'package:flutter/material.dart';

import '../widgets/media_widgets.dart' show MediaGalleryScreen;
import 'custom_page_route.dart';
import 'routesPath.dart';

Route<dynamic> generateRoute(RouteSettings routeSettings) {
  switch (routeSettings.name) {

    case RoutePath.loginScreen:
      return CustomPageRoute(settings: routeSettings, builder: (_) => const LoginScreen());
    case RoutePath.signupScreen:
      return CustomPageRoute(settings: routeSettings, builder: (_) => const SignUpScreen());
    case RoutePath.forgotPasswordScreen:
      return CustomPageRoute(settings: routeSettings, builder: (_) => const ForgotPasswordScreen());

    case RoutePath.homeScreen:
      return CustomPageRoute(settings: routeSettings, builder: (_) => const HomeScreen());

    case RoutePath.manageCategoriesScreen:
      return CustomPageRoute(settings: routeSettings, builder: (_) => const ManageCategoriesScreen());

    case RoutePath.manageSubCategoriesScreen:
      final args = routeSettings.arguments as Map<String, dynamic>;
      final Map<String, String> category = args['category'] as Map<String, String>;

      final List<Map<String, String?>> breadcrumbs =
          (args['parentBreadcrumbs'] as List<dynamic>?)
              ?.map((e) => Map<String, String?>.from(e))
              .toList() ?? [];

      return CustomPageRoute(
          settings: routeSettings,
          builder: (_) => ManageSubCategoriesScreen(
            category: category,
            parentBreadcrumbs: breadcrumbs,
          )
      );
    case RoutePath.categoryOptionsScreen:
      return CustomPageRoute(settings: routeSettings, builder: (_) => const CategoryOptionsScreen());

    case RoutePath.subCategoryOptionsScreen:
      final args = routeSettings.arguments as Map<String, dynamic>;
      final Map<String, String> category = args['category'] as Map<String, String>;

      final List<Map<String, String?>> breadcrumbs =
          (args['parentBreadcrumbs'] as List<dynamic>?)
              ?.map((e) => Map<String, String?>.from(e))
              .toList() ?? [];

      return CustomPageRoute(
          settings: routeSettings,
          builder: (_) => SubCategoryOptionsScreen(
            category: category,
            parentBreadcrumbs: breadcrumbs,
          )
      );

    case RoutePath.addItemScreen:
      final args = routeSettings.arguments as Map<String, dynamic>;
      final String primaryCategoryId = args['primaryCategoryId'] as String;
      final List<String> parentCategoryIds = (args['parentCategoryIds'] as List<dynamic>).cast<String>();
      final String categoryName = args['categoryName'] as String;
      final List<Map<String, String?>> breadcrumbs =
      (args['parentBreadcrumbs'] as List<dynamic>?)
          ?.map((e) => Map<String, String?>.from(e))
          .toList() ?? [];

      return CustomPageRoute(
        settings: routeSettings,
        builder: (_) => AddItemScreen(
          primaryCategoryId: primaryCategoryId,
          parentCategoryIds: parentCategoryIds,
          categoryName: categoryName,
          parentBreadcrumbs: breadcrumbs,
        ),
      );

    case RoutePath.editItemScreen:
      final args = routeSettings.arguments as Map<String, dynamic>;
      final ItemModel item = args['item'] as ItemModel;
      return CustomPageRoute(
        settings: routeSettings,
        builder: (_) => EditItemScreen(item: item),
      );
    case RoutePath.itemScreen:
      final args = routeSettings.arguments as Map<String, dynamic>;
      final ItemModel item = args['item'] as ItemModel;
      return CustomPageRoute(
        settings: routeSettings,
        builder: (_) => ItemScreen(item: item),
      );

    case RoutePath.profileScreen:
      return CustomPageRoute(settings: routeSettings, builder: (_) => const ProfileScreen());

    case RoutePath.editProfileScreen:
      final args = routeSettings.arguments as Map<String, Seller>;
      final Seller seller = args['seller'] as Seller;
      return CustomPageRoute(settings: routeSettings, builder: (_) =>  EditProfileScreen(seller: seller));

    case RoutePath.storeSetup:
      return CustomPageRoute(settings: routeSettings, builder: (_) =>  StoreSetupScreen());
    case RoutePath.storeScreen:
      final args = routeSettings.arguments as Map<String, String>;
      final String storeId = args['storeId'] as String;
      return CustomPageRoute(settings: routeSettings, builder: (_) =>  StoreScreen(
        storeId: storeId,
      ));


    case RoutePath.mediaGalleryScreen:
      final args = routeSettings.arguments as Map<String, dynamic>;
      final List<String> mediaUrls = args['mediaUrls'] as List<String>;
      final int initialIndex = args['initialIndex'] as int;
      final String type = args['type'] as String;
      return CustomPageRoute(settings: routeSettings, builder: (_) => MediaGalleryScreen(mediaUrls: mediaUrls,
        initialIndex: initialIndex, type: type,));
    default:
      return MaterialPageRoute(
        settings: routeSettings,
        builder: (_) => const Scaffold(body: Center(child: Text('Screen does not exist!'))),
      );
  }
}