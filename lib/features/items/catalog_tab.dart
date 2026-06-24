import 'package:cached_network_image/cached_network_image.dart';
import 'package:flax/features/home/provider/home_provider.dart';
import 'package:flax/features/items/providers/catalog_tab_provider.dart';
import 'package:flax/features/items/providers/category_provider.dart';
import 'package:flax/features/store/store_tab.dart';
import 'package:flax/models/category_model.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/routes/routesPath.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/loader.dart';
import 'package:flax/widgets/pop_ups.dart';
import 'package:flax/widgets/text_fields.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:flax/core/data/store_provider.dart';

class CatalogTab extends StatelessWidget {
  const CatalogTab({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CategoryProvider()),
        ChangeNotifierProvider(
          create: (context) => CatalogTabProvider(
            Provider.of<StoreProvider>(context, listen: false),
            Provider.of<CategoryProvider>(context, listen: false),
          ),
        ),
      ],
      child: Consumer<StoreProvider>(
        builder: (context, storeProvider, child) {
          if (storeProvider.isLoading) {
            return Scaffold(
              backgroundColor: primaryScaffoldColor,
              body: Center(child: Loader()),
            );
          }

          if (storeProvider.store == null) {
            return Scaffold(
              backgroundColor: primaryScaffoldColor,
              appBar: AppBar(
                backgroundColor: primaryScaffoldColor,
                title: const Text("My Catalog", style: TextStyle(color: primaryDarkColor, fontWeight: FontWeight.bold)),
                centerTitle: false,
                elevation: 0,
              ),
              body: const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    "Please set up your store from the 'Store' tab to manage your catalog.",
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 16, color: primaryGreyColor),
                  ),
                ),
              ),
            );
          }

          return Consumer<CatalogTabProvider>(
            builder: (context, provider, child) {
              return Pressable(
                onTap: (){
                  provider.unfocusAll();
                },
                child: Scaffold(
                    backgroundColor: primaryWidgetColor,
                    resizeToAvoidBottomInset: false,
                    appBar: AppBar(
                      backgroundColor: primaryScaffoldColor,
                      elevation: 0,
                      scrolledUnderElevation: 0,
                      title: const Text("My Catalog", style: TextStyle(color: primaryDarkColor, fontWeight: FontWeight.bold)),
                      centerTitle: false,
                      actions: [
                        Padding(
                          padding: const EdgeInsets.only(right: 16.0),
                          child: FlaxButton(
                            onPressed: () {

                                if (storeProvider.store!.isVerified) {
                                  Navigator.pushNamed(context, RoutePath.categoryOptionsScreen)
                                      .then((_) => context.read<StoreProvider>().refreshStore());
                                } else if (storeProvider.store!.verificationStatus == 'reviewing') {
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
                                      final homeProvider = Provider.of<HomeProvider>(context, listen: false);
                                      homeProvider.onChangeTab("Store");
                                    },
                                  );
                                }

                            },
                            icon: const Icon(FontAwesomeIcons.plus, size: 16),
                            size: ButtonSize.nano,
                            variant: ButtonVariant.themed,
                            type: ButtonType.outlined,
                            child: const Text("Add New"),
                          ),
                        )
                      ],
                    ),
                    body: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Container(
                          padding: const EdgeInsets.fromLTRB(16,0,16,16),
                          decoration: BoxDecoration(
                            color: primaryScaffoldColor,
                            borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
                          ),
                          child: TextFieldForm(
                            controller: provider.searchController,
                            focusNode: provider.searchFocusNode,
                            hintText: "Search your products...",
                            prefixIcon: const Icon(FontAwesomeIcons.magnifyingGlass, color: primaryGreyColor),
                            suffixIcon: provider.searchController.text.isNotEmpty
                                ? IconButton(
                              icon: const Icon(Icons.close, color: primaryGreyColor),
                              onPressed: provider.clearSearch,
                            )
                                : null,
                            maxLines: 1,
                          ),
                        ),
                        const SizedBox(height: 16,),
                        Container(
                          decoration: BoxDecoration(
                              color: primaryScaffoldColor,
                              borderRadius: BorderRadius.vertical(top: Radius.circular(24))
                          ),
                          padding: EdgeInsets.only(top: 16,left: 16,right: 16),
                          child: _buildCategoryFilter(context),
                        ),
                        Expanded(child:

                        Container(
                          decoration: BoxDecoration(
                            color: primaryScaffoldColor,
                          ),
                          padding: EdgeInsets.only(top: 16),
                          child:
                          RefreshIndicator(
                            onRefresh: provider.refreshItems,
                            color: primaryColor,
                            child:

                            SingleChildScrollView(
                              physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                              child:  RefreshIndicator(
                                  onRefresh: provider.refreshItems,
                                  color: primaryColor,
                                  child:  _buildContent(context, provider)
                              ),


                            ),
                          ),
                        )

                        ),
                      ],
                    )
                ),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildCategoryFilter(BuildContext context) {
    return Consumer<CategoryProvider>(
      builder: (context, categoryProvider, child) {
        if (categoryProvider.isLoading) {
          return const SizedBox();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (categoryProvider.breadcrumbs.length > 1)
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: categoryProvider.breadcrumbs.map((crumb) {
                      final isLast = crumb == categoryProvider.breadcrumbs.last;
                      final isRoot = crumb.id == 'root';

                      return Row(
                        children: [
                          Pressable(
                            onTap: () {
                              if(isLast) return;
                              final target = isRoot ? null : crumb;
                              categoryProvider.onBreadcrumbSelected(target);
                              context.read<CatalogTabProvider>().filterItemsByCategory(target?.id);
                            },
                            child: Text(
                              crumb.name,
                              style: TextStyle(
                                color: isLast ? primaryDarkColor : Colors.grey.shade500,
                                fontWeight: isLast ? FontWeight.bold : FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          if (!isLast)
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 6),
                              child: Icon(
                                FontAwesomeIcons.chevronRight,
                                size: 12,
                                color: Colors.grey.shade400,
                              ),
                            ),
                        ],
                      );
                    }).toList(),
                  ),
                ),
              ),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: categoryProvider.displayCategories.map((category) {
                  final isSelected = category.id == categoryProvider.selectedCategory?.id;
                  final isBackButton = category.id == 'all' && category.parentId != null;

                  return Container(
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        color: isSelected ? primaryDarkColor : primaryWidgetColor,
                        borderRadius: const BorderRadius.all(Radius.circular(100)),
                        border: isSelected
                            ? null
                            : Border.all(color: Colors.grey.shade300),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Pressable(
                        onTap: () {
                          if (isBackButton)
                              {
                                categoryProvider.resetToRoot();
                              }
                          categoryProvider.onCategorySelected(category);
                          context.read<CatalogTabProvider>().filterItemsByCategory(category.id);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                          child: Center(
                            child: isBackButton
                                ? Icon(
                              FontAwesomeIcons.arrowLeft,
                              size: 14,
                              color: isSelected ? Colors.white : Colors.black87,
                            )
                                : Text(
                              category.name,
                              style: TextStyle(
                                color: isSelected ? Colors.white : Colors.black87,
                                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                      ));
                }).toList()
                ,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildContent(BuildContext context, CatalogTabProvider provider) {
    if (provider.isLoadingItems && provider.publishedItems.isEmpty) {
      return const Center(child: Padding(
        padding: EdgeInsets.all(32.0),
        child: Loader(),
      ));
    }
    if (provider.publishedItems.isEmpty) {
      return _buildEmptyState(context, provider);
    }
    return _buildItemsList(context, provider);
  }

  Widget _buildEmptyState(BuildContext context, CatalogTabProvider provider) {
    bool isSearching = provider.searchController.text.isNotEmpty;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isSearching ? FontAwesomeIcons.magnifyingGlass : FontAwesomeIcons.boxOpen,
              size: 60,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 20),
            Text(
              isSearching ? "No Results Found" : "Your Catalog is Empty",
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryDarkColor),
            ),
            const SizedBox(height: 8),
            Text(
              isSearching
                  ? "We couldn't find any items matching your search. Try different keywords."
                  : "Add your first product to get started and see it appear here.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemsList(BuildContext context, CatalogTabProvider provider) {
    return ListView.separated(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      itemCount: provider.publishedItems.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      itemBuilder: (context, index) {
        final item = provider.publishedItems[index];
        return SizedBox(
          width: MediaQuery.sizeOf(context).width,
          child: ProductListTile(
            item: item,
            onTap: () {
              Navigator.pushNamed(
                context,
                RoutePath.itemScreen,
                arguments: {'item': item},
              ).then((_) => provider.refreshItems());
            },
          ),
        );
      },
    );
  }
}