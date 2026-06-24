import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flax/features/category/provider/manage_categories_provider.dart';
import 'package:flax/routes/routesPath.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/logger.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/loader.dart';
import 'package:flax/widgets/pop_ups.dart';
import 'package:flax/widgets/text_fields.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

class CategoryOptionsScreen extends StatelessWidget {
  const CategoryOptionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ManageCategoriesProvider()..initRoot(),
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
              title: const Text(
                  "Chose Category",
                  style: TextStyle(
                    color: primaryDarkColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 20,
                  )
              ),
              centerTitle: true,
              leading: IconButton(
                icon: const Icon(FontAwesomeIcons.chevronLeft, color: primaryDarkColor),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            body: Column(
              children: [
                Expanded(
                  child: provider.isLoading && provider.categories.isEmpty
                      ? const Center(child: Loader())
                      : provider.categories.isEmpty
                      ? _buildEmptyState(context, provider)
                      : _buildCategoryList(provider, context),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCategoryList(ManageCategoriesProvider provider, BuildContext context) {
    return Stack(
      children: [
        ListView.separated(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          itemCount: provider.categories.length,
          separatorBuilder: (context, index) => const SizedBox(height: 16),
          physics: BouncingScrollPhysics(),
          itemBuilder: (context, index) {
            final category = provider.categories[index];
            final bool hasImage = category.imageUrl.isNotEmpty;

            return Container(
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
                          'category': {'id': category.id, 'name': category.name},
                          'parentBreadcrumbs': provider.breadcrumbs,
                        },
                      );
                    },
                    child: SizedBox(
                      height: MediaQuery.sizeOf(context).width / 2.2,
                      width: MediaQuery.sizeOf(context).width,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          hasImage
                              ? CachedNetworkImage(
                            imageUrl: category.imageUrl,
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: Colors.grey.shade100,
                              child: const Center(
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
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
                                  primaryDarkColor,
                                ],
                              ),
                            ),
                            child: Stack(
                              children: [
                                Positioned(
                                  right: -16,
                                  bottom: -16,
                                  child: Icon(
                                    FontAwesomeIcons.layerGroup,
                                    size: 100,
                                    color: Colors.white.withOpacity(0.1),
                                  ),
                                ),
                              ],
                            ),
                          ),

                          if (hasImage)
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
                                        category.name,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 22,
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
                                      width: 40,
                                      height: 40,
                                      margin: const EdgeInsets.only(left: 12),
                                      decoration: BoxDecoration(
                                        color: Colors.white.withOpacity(0.2),
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white.withOpacity(0.4),
                                          width: 1,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.arrow_forward,
                                        color: Colors.white,
                                        size: 20,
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
              ),
            );
          },
        ),
        if (provider.isLoading)
          Container(
            color: Colors.white.withOpacity(0.5),
            child: const Center(child: Loader()),
          ),
      ],
    );
  }

  Widget _buildEmptyState(BuildContext context, ManageCategoriesProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: primaryColor.withOpacity(0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(FontAwesomeIcons.folderOpen, size: 60, color: primaryColor.withOpacity(0.5)),
          ),
          const SizedBox(height: 24),
          const Text("No categories found", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryDarkColor)),
          const SizedBox(height: 8),
          Text(
            "Tap the + button above to create one.",
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }
}
