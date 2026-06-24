import 'package:flax/features/home/dashboard_tab.dart';
import 'package:flax/features/items/catalog_tab.dart';
import 'package:flax/features/profile/profile_screen.dart';
import 'package:flax/features/store/store_tab.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class HomeProvider extends ChangeNotifier {
  String _currentTab = "Dashboard";
  String get currentTab => _currentTab;

  void onChangeTab(String tabKey) {
    if (_currentTab != tabKey) {
      _currentTab = tabKey;
      notifyListeners();
    }
  }

  Widget getSelectedTab() {
    switch (_currentTab) {
      case "Dashboard":
        return const DashboardTab();
      case "Orders":
        return Center(child: _buildEmptyOrdersState( ));
      case "Catalog":
        return const CatalogTab();
      case "Store":
        return const StoreTab();
      default:
        return const Center(child: Text("Unknown Tab"));
    }
  }

  Widget _buildEmptyOrdersState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(FontAwesomeIcons.boxOpen, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            "No Orders Yet",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 8),
          Text(
            "When you receive orders,\nthey will appear here.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
          ),
        ],
      ),
    );
  }
}
