import 'package:cached_network_image/cached_network_image.dart';
import 'package:flax/core/data/store_provider.dart';
import 'package:flax/core/data/user_provider.dart';
import 'package:flax/features/home/provider/dashboard_tab_provider.dart';
import 'package:flax/features/home/provider/home_provider.dart';
import 'package:flax/models/store_model.dart';
import 'package:flax/routes/routesPath.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/utils/utils.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/loader.dart';
import 'package:flax/widgets/pop_ups.dart';
import 'package:flax/widgets/snack_bar.dart';
import 'package:flax/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

class DashboardTab extends StatelessWidget {
  const DashboardTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => DashboardProvider(
        Provider.of<StoreProvider>(context, listen: false),
        Provider.of<UserProvider>(context, listen: false),
      ),
      child: Scaffold(
        backgroundColor: primaryScaffoldColor,
        body: Consumer3<UserProvider, StoreProvider, DashboardProvider>(
          builder: (context, userProvider, storeProvider, dashProvider, child) {

            if (userProvider.isLoading || storeProvider.isLoading) {
              return const Center(child: Loader());
            }

            final seller = userProvider.seller;
            final store = storeProvider.store;

            if (seller == null) return const Center(child: Text("User not found"));

            return RefreshIndicator(
              onRefresh: dashProvider.refreshDashboard,
              color: primaryColor,
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(),
                slivers: [
                  SliverAppBar(
                    floating: true,
                    pinned: true,
                    elevation: 0,
                    scrolledUnderElevation: 0,
                    backgroundColor: primaryScaffoldColor,
                    toolbarHeight: 70,
                    leadingWidth: 70,
                    leading: Padding(
                      padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
                      child: CompanyLogo(pressable: false, size: 0.8),
                    ),
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Welcome back,",
                          style: TextStyle(color: Colors.grey[600], fontSize: 14),
                        ),
                        Text(
                          seller.name,
                          style: const TextStyle(
                            color: primaryDarkColor,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ],
                    ),
                    actions: [
                      Padding(
                        padding: const EdgeInsets.only(right: 16),
                        child: Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.grey.shade200),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.shade100,
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              )
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(FontAwesomeIcons.user, color: secondaryColor, size: 18),
                            onPressed: () {
                              Navigator.pushNamed(context, RoutePath.profileScreen);
                            },
                          ),
                        ),
                      ),
                    ],
                  ),

                  SliverList(
                    delegate: SliverChildListDelegate([


                      if (store == null)
                        _buildSetupStoreCard(context)
                      else
                        _buildStoreOverviewCard(context, store),

                      const SizedBox(height: 16),

                      if (store != null) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16.0),
                          child: Row(
                            children: [
                              const Icon(FontAwesomeIcons.chartPie, size: 16, color: primaryDarkColor),
                              const SizedBox(width: 8),
                              const Text(
                                "Store Overview",
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: primaryDarkColor
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        _buildAnalyticsGrid(context, store),
                      ],

                      const SizedBox(height: 16),

                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16.0),
                        child: Row(
                          children: [
                            const Icon(FontAwesomeIcons.bolt, size: 16, color: primaryDarkColor),
                            const SizedBox(width: 8),
                            const Text(
                              "Quick Actions",
                              style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: primaryDarkColor
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      _buildQuickActions(context, store, seller.role == "Super Admin"),

                      const SizedBox(height: 100),
                    ]),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSetupStoreCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: primaryColor,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: primaryColor.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(FontAwesomeIcons.store, color: Colors.white, size: 24),
              ),
              const SizedBox(width: 16),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Setup Your Store",
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
                    ),
                    Text(
                      "Start selling in minutes",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            "Complete your business profile to list products and receive orders.",
            style: TextStyle(color: Colors.white, height: 1.5),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () {
                Navigator.pushNamed(context, RoutePath.storeSetup);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              child: const Text("Create Store Now", style: TextStyle(fontWeight: FontWeight.bold)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStoreOverviewCard(BuildContext context, StoreModel store) {
    final homeProvider = Provider.of<HomeProvider>(context, listen: false);
    bool isVerified = store.verificationStatus == 'verified';
    bool isPending = store.verificationStatus == 'reviewing';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(color: Colors.grey.shade100, blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Pressable(
          onTap: () {
            homeProvider.onChangeTab("Store");
          },
          child: Column(
        children: [
          Stack(
            alignment: Alignment.bottomLeft,
            children: [
              Container(
                height: MediaQuery.sizeOf(context).width/3,
                width: MediaQuery.sizeOf(context).width,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  image: store.coverImageUrl.isNotEmpty
                      ? DecorationImage(
                    image: CachedNetworkImageProvider(store.coverImageUrl
                    ),
                    fit: BoxFit.cover,
                  )
                      : null,
                ),
              ),
              Container(
                height: 100,
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black.withOpacity(0.3)],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                        image: store.logoUrl.isNotEmpty
                            ? DecorationImage(
                          image: CachedNetworkImageProvider(store.logoUrl),
                          fit: BoxFit.cover,
                        )
                            : null,
                      ),
                      child: store.logoUrl.isEmpty
                          ? const Icon(FontAwesomeIcons.store, color: Colors.grey, size: 20)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            store.storeName,
                            style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                shadows: [Shadow(blurRadius: 2, color: Colors.black45, offset: Offset(0, 1))]
                            ),
                          ),
                          Text(
                            store.businessInfo.businessType,
                            style: const TextStyle(color: Colors.white70, fontSize: 12),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ), 
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: isVerified ? Colors.green.shade50 : (isPending ? Colors.orange.shade50 : Colors.red.shade50),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          isVerified ? FontAwesomeIcons.circleCheck : (isPending ? FontAwesomeIcons.clock : FontAwesomeIcons.circleExclamation),
                          size: 14,
                          color: isVerified ? Colors.green : (isPending ? Colors.orange : Colors.red),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          isVerified ? "Verified Merchant" : (isPending ? "Verification Pending" : "Action Required"),
                          style: TextStyle(
                              color: isVerified ? Colors.green.shade800 : (isPending ? Colors.orange.shade800 : Colors.red.shade800),
                              fontSize: 12,
                              fontWeight: FontWeight.bold
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                FlaxButton(
                    onPressed: () {
                      // Navigate to Store Tab's public preview
                      Navigator.pushNamed(
                        context,
                        RoutePath.storeScreen,
                        arguments: {'storeId': store.id},
                      );
                    },
                    variant: ButtonVariant.neutral,
                    size: ButtonSize.nano,
                    type: ButtonType.text,
                    child: const Row(
                      children: [
                        Text("Preview"),
                        SizedBox(width: 4),
                        Icon(FontAwesomeIcons.arrowUpRightFromSquare, size: 12)
                      ],
                    )
                )
              ],
            ),
          )
        ],
      ))
    );
  }

  Widget _buildAnalyticsGrid(BuildContext context, StoreModel store) {
    String formatCurrency(double amount) {
      if (amount >= 10000000) return "₹${(amount / 10000000).toStringAsFixed(1)}Cr";
      if (amount >= 100000) return "₹${(amount / 100000).toStringAsFixed(1)}L";
      if (amount >= 1000) return "₹${(amount / 1000).toStringAsFixed(1)}K";
      return "₹${amount.toStringAsFixed(0)}";
    }

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2,
      childAspectRatio: 1.6,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      children: [
        _buildStatCard(
          "Total Revenue",
          formatCurrency(store.stats.totalRevenue),
          FontAwesomeIcons.indianRupeeSign,
          Colors.green,
          Colors.green.shade50,
        ),
        _buildStatCard(
          "Total Orders",
          store.stats.totalOrders.toString(),
          FontAwesomeIcons.boxOpen,
          Colors.blue,
          Colors.blue.shade50,
        ),
        _buildStatCard(
          "Products",
          store.stats.totalProducts.toString(),
          FontAwesomeIcons.tags,
          Colors.purple,
          Colors.purple.shade50,
        ),
        _buildStatCard(
          "Store Views",
          store.stats.profileViews.toString(),
          FontAwesomeIcons.eye,
          Colors.orange,
          Colors.orange.shade50,
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color, Color bgColor) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
        boxShadow: [
          BoxShadow(color: Colors.grey.shade50, blurRadius: 4, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: bgColor,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(icon, size: 16, color: color),
              ),
              // Optional: Add a 'trend' indicator here if data exists
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                value,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: primaryDarkColor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(fontSize: 12, color: primaryGreyColor),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions(BuildContext context, StoreModel? store, bool isSuperAdmin) {
    final homeProvider = Provider.of<HomeProvider>(context, listen: false);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          if (store != null)
            Row(
              children: [
                Expanded(
                  child: _buildActionTile(
                    title: "Add Product",
                    subtitle: "List a new item",
                    icon: FontAwesomeIcons.plus,
                    color: primaryColor,
                    onTap: () {
                      if (store.isVerified) {
                        Navigator.pushNamed(context, RoutePath.categoryOptionsScreen)
                            .then((_) => context.read<StoreProvider>().refreshStore());
                      } else if (store.verificationStatus == 'reviewing') {
                        infoPopUp(
                          context,
                          "Verification Pending",
                          "Your store is currently under review. You can add products once verification is complete.",
                        );
                      } else {
                        guidancePopUp(
                          context,
                          title: "Verification Required",
                          body:
                              "Your store is not verified. Please complete your store profile to start adding products.",
                          proceedText: "Complete Profile",
                          cancelText: "Later",
                          onProceed: () {
                            homeProvider.onChangeTab("Store");
                          },
                        );
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActionTile(
                    title: "Manage Catalog",
                    subtitle: "${store.stats.totalProducts} items active",
                    icon: FontAwesomeIcons.list,
                    color: Colors.blueAccent,
                    onTap: () {
                      homeProvider.onChangeTab("Catalog");
                    },
                  ),
                ),
              ],
            ),

          if (store != null) const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _buildActionTile(
                  title: "Store Settings",
                  subtitle: "Edit details",
                  icon: FontAwesomeIcons.gear,
                  color: Colors.grey.shade700,
                  onTap: () {
                    homeProvider.onChangeTab("Store");
                  },
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: isSuperAdmin ? _buildActionTile(
                  title: "Admin Panel",
                  subtitle: "Manage Categories",
                  icon: FontAwesomeIcons.shieldHalved,
                  color: Colors.redAccent,
                  onTap: () {
                    Navigator.pushNamed(context, RoutePath.manageCategoriesScreen);
                  },
                ) : _buildActionTile(
                  title: "Support",
                  subtitle: "Get help",
                  icon: FontAwesomeIcons.headset,
                  color: Colors.teal,
                  onTap: () {
                   openEmail("info@off-look-innovations.com");
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActionTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Container(

        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        clipBehavior: Clip.antiAlias,
        child: Pressable(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: primaryDarkColor),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: const TextStyle(fontSize: 11, color: primaryGreyColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              )
            ],
          ),
          ))
    );
  }
}