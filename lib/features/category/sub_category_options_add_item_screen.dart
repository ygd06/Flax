import 'package:cached_network_image/cached_network_image.dart';
import 'package:flax/features/category/provider/manage_categories_provider.dart';
import 'package:flax/routes/routesPath.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/loader.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

class SubCategoryOptionsScreen extends StatelessWidget {
  final Map<String, String> category;
  final List<Map<String, String?>> parentBreadcrumbs;

  const SubCategoryOptionsScreen({
    super.key,
    required this.category,
    required this.parentBreadcrumbs,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ManageCategoriesProvider()
        ..initSubCategory(category['id']!, category['name']!, parentBreadcrumbs),
      child: Consumer<ManageCategoriesProvider>(
        builder: (context, provider, child) {
          return Scaffold(
            backgroundColor: primaryScaffoldColor,
            appBar: AppBar(
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: Colors.transparent,
              flexibleSpace: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [primaryColor.withOpacity(0.5), primaryColor.withOpacity(0.001)],
                  ),
                ),
              ),
              title: Text(
                category['name']!,
                style: const TextStyle(
                  color: primaryDarkColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 20,
                ),
              ),
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(FontAwesomeIcons.chevronLeft, color: primaryDarkColor),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
                  ),
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: provider.breadcrumbs.map((breadcrumb) {
                        final isLast = breadcrumb == provider.breadcrumbs.last;


                        final  name = (breadcrumb['name'] == 'Root' || breadcrumb['name'] == null)
                            ? 'All Categories'
                            : breadcrumb['name'];

                        return Row(
                          children: [

                            Text(
                              name!,
                              style: TextStyle(
                                color: isLast ? primaryDarkColor : Colors.grey.shade500,
                                fontWeight: isLast ? FontWeight.bold : FontWeight.w500,
                                fontSize: 14,
                              ),
                            ),

                            if (!isLast)
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 6),
                                child: Icon(
                                    FontAwesomeIcons.chevronRight,
                                    size: 16,
                                    color: Colors.grey.shade400
                                ),
                              ),
                          ],
                        );
                      }).toList(),
                    ),
                  ),
                ),
                const SizedBox(height: 16,),
                Expanded(
                  child: provider.isLoading && provider.categories.isEmpty
                      ? const Center(child: Loader())
                      : provider.categories.isEmpty
                      ? _buildEmptyState(context)
                      : _buildCategoryList(provider, context),
                ),
                _buildBottomActionArea(context, provider),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryList(ManageCategoriesProvider provider, BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      itemCount: provider.categories.length,
      separatorBuilder: (context, index) => const SizedBox(height: 16),
      physics: const BouncingScrollPhysics(),
      itemBuilder: (context, index) {
        final subCategory = provider.categories[index];
        return Container(
          height: MediaQuery.of(context).size.width / 2.2,
          width: MediaQuery.of(context).size.width,

          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                offset: const Offset(0, 8),
                blurRadius: 20,
                spreadRadius: -4,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Material(
              color: Colors.white,
              child: Pressable(
                onTap: () {
                  Navigator.pushNamed(
                    context,
                    RoutePath.subCategoryOptionsScreen,
                    arguments: {
                      'category': {'id': subCategory.id, 'name': subCategory.name},
                      'parentBreadcrumbs': provider.breadcrumbs,
                    },
                  );
                },
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    subCategory.imageUrl.isNotEmpty
                        ? CachedNetworkImage(
                      imageUrl: subCategory.imageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(
                        color: Colors.grey.shade100,
                        child: const Center(
                            child: CircularProgressIndicator(strokeWidth: 2)),
                      ),
                      errorWidget: (context, url, error) => Container(
                        color: Colors.grey.shade200,
                        child: Icon(Icons.broken_image, color: Colors.grey.shade400),
                      ),
                    )
                        : Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            primaryColor,
                            primaryDarkColor
                          ],
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned(
                            right: -16,
                            bottom: -16,
                            child: Icon(
                              FontAwesomeIcons.folderOpen,
                              size: 80,
                              color: Colors.white.withOpacity(0.1),
                            ),
                          ),
                        ],
                      ),
                    ),

                    if (subCategory.imageUrl.isNotEmpty)
                      Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.transparent,
                              Colors.black.withOpacity(0.2),
                              Colors.black.withOpacity(0.8),
                            ],
                            stops: const [0.4, 0.7, 1.0],
                          ),
                        ),
                      ),

                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Expanded(
                                child: Text(
                                  subCategory.name,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: -0.5,
                                    shadows: [
                                      Shadow(
                                        offset: Offset(0, 2),
                                        blurRadius: 4,
                                        color: Colors.black26,
                                      ),
                                    ],
                                  ),
                                ),
                              ),

                              Container(
                                width: 36,
                                height: 36,
                                margin: const EdgeInsets.only(left: 16),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color: Colors.white.withOpacity(0.4),
                                    width: 1,
                                  ),
                                ),
                                child: const Icon(
                                  FontAwesomeIcons.chevronRight,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(FontAwesomeIcons.folderOpen, size: 60, color: Colors.grey.shade300),
          const SizedBox(height: 16),
          Text(
            "No sub-categories",
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.grey.shade400),
          ),
          const SizedBox(height: 8),
          Text(
            "This is a leaf category.\nYou can add items here.",
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionArea(BuildContext context, ManageCategoriesProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            offset: const Offset(0, -4),
            blurRadius: 16,
          ),
        ],
      ),
      child: SafeArea(
        child: FlaxButton(
          onPressed: () {
            Navigator.pushNamed(
              context,
              RoutePath.addItemScreen,
              arguments: {
                "primaryCategoryId": category['id']!,
                "parentCategoryIds": provider.getCategoryPathIds(),
                "categoryName": category['name']!,
                "parentBreadcrumbs": provider.breadcrumbs,
              },
            );
          },
          variant: ButtonVariant.themed,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(FontAwesomeIcons.cartPlus, color: Colors.white),
              const SizedBox(width: 8),
              Text(
                "Add Item to ${category['name']}",
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
