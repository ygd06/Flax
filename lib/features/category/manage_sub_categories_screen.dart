import 'package:cached_network_image/cached_network_image.dart';
import 'package:flax/features/category/provider/manage_categories_provider.dart';
import 'package:flax/routes/routesPath.dart';
// import 'package:flax/routes/routesPath.dart'; // We use MaterialPageRoute for recursive nav now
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

class ManageSubCategoriesScreen extends StatelessWidget {
  final Map<String, String> category;
  final List<Map<String, String?>> parentBreadcrumbs;

  const ManageSubCategoriesScreen({
    super.key,
    required this.category,
    required this.parentBreadcrumbs,
  });

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ManageCategoriesProvider()
      // CHANGE 2: Pass history to provider so it knows the full path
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
              actions: [
                IconButton(
                  onPressed: () => _showAddCategoryDialog(context, context.read<ManageCategoriesProvider>()),
                  icon: const Icon(FontAwesomeIcons.circlePlus, color: primaryDarkColor, size: 28),
                  tooltip: 'Add Sub-Category',
                ),
                const SizedBox(width: 12),
              ],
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
          separatorBuilder: (context, index) => const SizedBox(height: 12),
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
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Material(
                        color: Colors.white,
                        child: Pressable(
                          onTap: () {
                            Navigator.pushNamed(
                                context,
                                RoutePath.manageSubCategoriesScreen,
                                arguments: {
                                  "category": {'id': subCategory.id, 'name': subCategory.name},
                                  "parentBreadcrumbs": provider.breadcrumbs,
                                }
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
                                  child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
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
                                    colors: [primaryColor, primaryDarkColor],
                                  ),
                                ),
                                child: Stack(
                                  children: [
                                    Positioned(
                                      right: -16,
                                      bottom: -16,
                                      child: Icon(
                                        FontAwesomeIcons.layerGroup,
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
                                                Shadow(offset: Offset(0, 2), blurRadius: 4, color: Colors.black26),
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

                    Positioned(
                      top: 16,
                      right: 16,
                      child: Material(
                        color: Colors.transparent,
                        child: Pressable(
                          onTap: () {
                            confirmationPopUp(
                              context,
                              title: 'Delete ${subCategory.name}?',
                              body: 'This will delete this category and ALL its sub-categories.',
                              proceed: () => provider.deleteCategory(subCategory),
                            );
                          },
                          borderRadius: BorderRadius.circular(30),
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.3),
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white.withOpacity(0.2), width: 1),
                            ),
                            child: const Icon(
                              FontAwesomeIcons.trash,
                              color: Colors.redAccent,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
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
          const Text("No sub-categories yet", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryDarkColor)),
          const SizedBox(height: 8),
          Text(
            "Tap the + button above to create one.",
            style: TextStyle(color: Colors.grey.shade500),
          ),
        ],
      ),
    );
  }

  void _showAddCategoryDialog(BuildContext context, ManageCategoriesProvider provider) {
    // ... (Keep your existing implementation here)
    // Just ensure it calls provider.addCategory() which now handles the logic correctly
    provider.clearAddCategoryState();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
          child: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: ChangeNotifierProvider.value(
              value: provider,
              child: Consumer<ManageCategoriesProvider>(
                builder: (context, provider, child) {
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: Column(
                          children: [
                            Center(
                              child: Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                width: 40,
                                height: 4,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade300,
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text('Add Category to ${provider.currentParentName}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                TextButton(
                                  onPressed: () => Navigator.pop(sheetContext),
                                  child: const Text("Close", style: TextStyle(color: primaryDarkColor)),
                                )
                              ],
                            ),
                          ],
                        ),
                      ),
                      const Divider(height: 1),
                      Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const SizedBox(height: 16),
                            Center(
                              child:  Container(
                                  width: 100,
                                  height: 100,
                                  clipBehavior: Clip.antiAlias,
                                  decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: Colors.grey.shade300),
                                      image: provider.imageFile != null
                                          ? DecorationImage(image: FileImage(provider.imageFile!), fit: BoxFit.cover)
                                          : null
                                  ),
                                  child: Pressable(
                                    onTap: provider.pickImage,
                                    child: provider.imageFile == null
                                        ? const Icon(FontAwesomeIcons.camera, color: Colors.grey, size: 30)
                                        : const SizedBox( ),)
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFieldForm(
                              controller: provider.categoryNameController,
                              title: "Category Name",
                              focusNode: provider.categoryNameFocusNode,
                              fieldError: provider.categoryNameError,
                              onChanged: provider.onCategoryNameChanged,
                            ),
                            const SizedBox(height: 24),
                            FlaxButton(
                              isLoading: provider.isLoading,
                              variant: ButtonVariant.themed,
                              onPressed: provider.isSaveButtonEnabled
                                  ? () async {
                                final success = await provider.addCategory();
                                if (success && sheetContext.mounted) {
                                  Navigator.pop(sheetContext);
                                }
                              }
                                  : null,
                              child: const Text("Save Category", style: TextStyle(color: Colors.white)),
                            ),
                            const SizedBox(height: 16),
                          ],
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
