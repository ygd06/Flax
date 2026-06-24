import 'package:cached_network_image/cached_network_image.dart';
import 'package:flax/features/items/providers/item_provider.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/routes/routesPath.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/utils/utils.dart'; // For sortSizes and getColorFromName
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/media_widgets.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';

class ItemScreen extends StatelessWidget {
  final ItemModel item;

  const ItemScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => ItemProvider()..init(item),
      child: Consumer<ItemProvider>(
        builder: (context, provider, child) {
          return Scaffold(
              backgroundColor: primaryWidgetColor,
              appBar: AppBar(
                backgroundColor: primaryScaffoldColor,
                elevation: 0,
                scrolledUnderElevation: 0,
                leading: _buildCircleBtn(
                  icon: FontAwesomeIcons.chevronLeft,
                  onTap: () => Navigator.pop(context),
                ),
                title: Text(item.name, style: TextStyle(color: primaryDarkColor, fontWeight: FontWeight.bold)),
                centerTitle: true,
              ),
              body: SafeArea(child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  children: [
                    _buildProductMediaGallery(context, provider),
                    const SizedBox(height: 16,),
                    _buildDetailsSheet(provider),
                  ],
                ),
              ),),
              bottomNavigationBar: SafeArea(child: _buildBottomActionBar(context, provider),)
          );
        },
      ),
    );
  }

  Widget _buildProductMediaGallery(BuildContext context, ItemProvider provider) {
    return ProductMediaCarousel(provider: provider);
  }

  Widget _buildDetailsSheet(ItemProvider provider) {
    final item = provider.item;
    final specs = Map<String, String>.from(item.specifications);
    if (item.sku.isNotEmpty) {
      specs['SKU'] = item.sku;
    }
    if (item.originCountry.isNotEmpty) {
      specs['Country of Origin'] = item.originCountry;
    }
    if (item.leadTimeDays != null) {
      specs['Lead Time'] = '${item.leadTimeDays} days';
    }
    specs['Min Order'] = '${item.minOrderQuantity} units';

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: primaryScaffoldColor,
          borderRadius:
          BorderRadius.only(topRight: Radius.circular(28), topLeft: Radius.circular(28))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeaderInfo(provider),
          const SizedBox(height: 16),
          if (item.hasVariants) ...[
            _buildReadOnlyVariants(provider),
            const SizedBox(height: 16),
          ],
          const Text("Description", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(
            item.description,
            style: TextStyle(color: Colors.grey.shade600, height: 1.5, fontSize: 14),
          ),
          const SizedBox(height: 16),
          if (item.wholesaleTiers.isNotEmpty) ...[
            _buildWholesaleTiers(item.wholesaleTiers),
            const SizedBox(height: 16),
          ],
          if (item.information.isNotEmpty) ...[
            const Text("About this item", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            _buildInformation(item.information),
          ],
          const Text("Item Stats", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          _buildStatsGrid(item.stats),
          const SizedBox(height: 16),
          if (specs.isNotEmpty) ...[
            const Text("Specifications", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            _buildSpecsGrid(specs),
            const SizedBox(height: 16),
          ],
        ],
      ),
    );
  }

  Widget _buildHeaderInfo(ItemProvider provider) {
    final item = provider.item;
    String? discountPercentage;
    if (item.discountedPrice != null && item.basePrice > 0) {
      final double off = ((item.basePrice - item.discountedPrice!) / item.basePrice) * 100;
      discountPercentage = off.toStringAsFixed(0);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                item.name,
                style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, height: 1.2, color: primaryDarkColor),
              ),
            ),
            const SizedBox(width: 12,),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: item.totalStock > 0 ? Colors.green.shade50 : Colors.red.shade50,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                item.totalStock > 0 ? "In Stock" : "Out of Stock",
                style: TextStyle(
                    color: item.totalStock > 0 ? Colors.green.shade700 : Colors.red,
                    fontSize: 12,
                    fontWeight: FontWeight.bold),
              ),
            )
          ],
        ),
        const SizedBox(height: 8),
        Text(
          item.brand.isNotEmpty ? item.brand.toUpperCase() : "GENERIC",
          style: TextStyle(color: Colors.grey.shade500, fontWeight: FontWeight.w600, fontSize: 12, letterSpacing: 1),
        ),
        const SizedBox(height: 12),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text("From: ", style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.8)),
            Text(
              "₹${(item.discountedPrice ?? item.basePrice).toStringAsFixed(0)}",
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: primaryDarkColor),
            ),
            if (item.discountedPrice != null) ...[
              const SizedBox(width: 8),
              Text(
                "₹${item.basePrice.toStringAsFixed(0)}",
                style: TextStyle(
                    fontSize: 14,
                    decoration: TextDecoration.lineThrough,
                    color: Colors.grey.shade400,
                    height: 1.6),
              ),
              const SizedBox(width: 8),
              Container(
                margin: EdgeInsets.only(bottom: 2),
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(4)),
                child: Text(
                  "$discountPercentage% OFF",
                  style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                ),
              )
            ]
          ],
        ),
      ],
    );
  }

  Widget _buildReadOnlyVariants(ItemProvider provider) {
    final availableColors = provider.availableColors;
    final availableSizes = provider.availableSizesForColor;

    availableSizes.sort(sortSizes);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (availableColors.isNotEmpty) ...[
          Text("Available Colors",
              style: TextStyle(
                  color: Colors.grey.shade800, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: availableColors.map((colorName) {
              final isSelected = provider.selectedColor == colorName;

              final variant = provider.item.variants.firstWhere(
                    (v) => v.color == colorName,
                orElse: () => provider.item.variants.first,
              );

              Color displayColor;
              if (variant.colorHex != null && variant.colorHex!.isNotEmpty) {
                try {
                  String hex = variant.colorHex!.replaceAll('#', '');
                  if (hex.length == 6) hex = 'FF$hex';
                  displayColor = Color(int.parse(hex, radix: 16));
                } catch (_) {
                  displayColor = getColorFromName(colorName).color;
                }
              } else {
                displayColor = getColorFromName(colorName).color;
              }

              final displayText = getColorFromName(colorName).parsedText;

              return Pressable(
                onTap: () => provider.selectColor(colorName),
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: BoxDecoration(
                    color: isSelected ? Colors.grey.shade200 : primaryScaffoldColor,
                    shape: BoxShape.rectangle,
                    borderRadius: const BorderRadius.all(Radius.circular(100)),
                    border: Border.all(
                      color: isSelected ? secondaryColor : Colors.grey.shade400,
                      width: isSelected ? 1.5 : 0.75,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircleAvatar(
                        backgroundColor: displayColor,
                        radius: 12,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        displayText,
                        style: TextStyle(
                          fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.normal,
                          color: Colors.black87,
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          const SizedBox(height: 16),
        ],
        if (availableSizes.isNotEmpty) ...[
          Text("Available Sizes",
              style: TextStyle(
                  color: Colors.grey.shade800, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            children: availableSizes.map((size) {
              final isSelected = provider.selectedSize == size;

              return Pressable(
                onTap: () => provider.selectSize(size),
                child: Container(
                  padding:
                  const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                  decoration: BoxDecoration(
                    color: isSelected ?secondaryColor : Colors.white,
                    border: Border.all(
                      color: isSelected ? secondaryColor : Colors.grey.shade300,
                    ),
                    borderRadius: const BorderRadius.all(Radius.circular(8)),
                    shape: BoxShape.rectangle,
                  ),
                  child: Text(
                    size,
                    style: TextStyle(
                      color: isSelected ? Colors.white : Colors.black87,
                      fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.normal,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ]
      ],
    );
  }

  Widget _buildWholesaleTiers(List<WholesaleTier> tiers) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("Wholesale Tiers", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: primaryWidgetColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            children: tiers.asMap().entries.map((entry) {
              final tier = entry.value;
              final isLast = entry.key == tiers.length - 1;
              return Padding(
                padding: EdgeInsets.only(bottom: isLast ? 0 : 8.0),
                child: Row(
                  children: [
                    Icon(FontAwesomeIcons.layerGroup, size: 16, color: Colors.blue.shade700),
                    const SizedBox(width: 12),
                    Text("Buy ${tier.minQuantity}+", style: const TextStyle(fontWeight: FontWeight.bold)),
                    const Spacer(),
                    Text("₹${tier.pricePerUnit.toStringAsFixed(0)}", style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold)),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildInformation(List<ItemInformation> information) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: information.map((info) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (info.title.isNotEmpty)
                Text(
                  info.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                    color: Colors.black87,
                  ),
                ),
              if (info.title.isNotEmpty) const SizedBox(height: 4),

              Text(
                info.content,
                style: TextStyle(
                  color: Colors.grey.shade600,
                  height: 1.5,
                  fontSize: 14,
                ),
              ),

              if (info.imageUrl != null && info.imageUrl!.isNotEmpty) ...[
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    info.imageUrl!,
                    width: double.infinity,
                    fit: BoxFit.fitWidth,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return Container(
                        height: 200,
                        width: double.infinity,
                        color: Colors.grey.shade100,
                        child: Center(
                          child: CircularProgressIndicator(
                            color: primaryColor,
                            strokeWidth: 2,
                            value: loadingProgress.expectedTotalBytes != null
                                ? loadingProgress.cumulativeBytesLoaded /
                                loadingProgress.expectedTotalBytes!
                                : null,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        height: 100,
                        width: double.infinity,
                        color: Colors.grey.shade100,
                        alignment: Alignment.center,
                        child: Icon(Icons.broken_image, color: Colors.grey.shade400),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildStatsGrid(ItemStats stats) {
    return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: primaryWidgetColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(

          children: [
            Row(
              children: [
                Expanded(child: _buildStatItem("Sold", stats.soldCount.toString()),),
                Expanded(child: _buildStatItem("Views", stats.viewCount.toString()),),
              ],
            ),
            const SizedBox(
              height: 12,
            ),
            Row(
              children: [
                Expanded(child:
                _buildStatItem("Revenue", "₹${stats.revenue.toStringAsFixed(0)}"),),
                Expanded(child:
                _buildStatItem("Reviews", "${stats.reviewCount} (${stats.averageRating.toStringAsFixed(1)} ★)"),),
              ],
            ),
          ],
        ));
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
        Text(value, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 15)),
      ],
    );
  }

  Widget _buildSpecsGrid(Map<String, String> specs) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primaryWidgetColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: specs.entries.map((e) {
          final isLast = specs.entries.last.key == e.key;
          return Padding(
            padding: EdgeInsets.only(bottom: isLast ? 0 : 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(e.key, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
                Text(e.value, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 13)),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildBottomActionBar(BuildContext context, ItemProvider provider) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
      ),
      child:
      Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if(provider.item.isArchived)
            Container(
              padding: const EdgeInsets.all(12),
              margin: EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                  color: primaryWidgetColor,
                  borderRadius: BorderRadius.all(Radius.circular(16))
              ),
              child: Row(
                children: [
                  Icon(
                    FontAwesomeIcons.boxArchive ,
                    size: 22,
                    color: primaryPendingColor,
                  ), const SizedBox(width: 16,),Text("This item has been archived")
                ],
              ),
            ),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "Total Stock",
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    Row(
                      children: [
                        Text(
                          "${provider.item.totalStock}",
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: primaryDarkColor),
                        ),
                        const SizedBox(width: 4),
                        const Text("units", style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: FlaxButton(
                  variant: ButtonVariant.neutral,
                  onPressed: () => provider.onEditPressed(context),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(FontAwesomeIcons.penToSquare, color: Colors.white, size: 20),
                      SizedBox(width: 8),
                      Text("Edit Listing", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCircleBtn({required IconData icon, required VoidCallback onTap}) {
    return Container(
        margin: const EdgeInsets.only(left: 16),
        decoration: BoxDecoration(
          color: primaryWidgetColor.withAlpha(204),
          shape: BoxShape.circle,
        ),
        clipBehavior: Clip.antiAlias,
        child: Pressable(
          onTap: onTap,
          child: Center(child: Icon(icon, color: primaryDarkColor),),)
    );
  }
}

class ProductMediaCarousel extends StatefulWidget {
  final ItemProvider provider;

  const ProductMediaCarousel({super.key, required this.provider});

  @override
  State<ProductMediaCarousel> createState() => _ProductMediaCarouselState();
}

class _ProductMediaCarouselState extends State<ProductMediaCarousel> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController =
        PageController(initialPage: widget.provider.selectedImageIndex);
  }

  @override
  void didUpdateWidget(covariant ProductMediaCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.provider.selectedImageIndex != _pageController.page?.round()) {
      _pageController.animateToPage(
        widget.provider.selectedImageIndex,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      );
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = widget.provider;
    final item = provider.item;
    final int imageCount = item.images.length;
    final int videoCount = item.videoUrls.length;
    final int totalCount = imageCount + videoCount;

    return Container(
      width: MediaQuery.sizeOf(context).width,
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(28),
          bottomRight: Radius.circular(28),
        ),
      ),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Container(
            clipBehavior: Clip.antiAlias,
            width: MediaQuery.sizeOf(context).width,
            height: MediaQuery.sizeOf(context).width * 1.25,
            decoration: const BoxDecoration(
              color: primaryWidgetColor,
              borderRadius: BorderRadius.all(Radius.circular(20)),
            ),
            child: totalCount == 0
                ? const Center(
                child: Icon(FontAwesomeIcons.image,
                    size: 50, color: Colors.grey))
                : PageView.builder(
              controller: _pageController,
              itemCount: totalCount,
              onPageChanged: (index) {
                provider.selectImage(index);
              },
              itemBuilder: (context, index) {
                if (index >= imageCount) {
                  final videoIndex = index - imageCount;
                  final videoUrl = item.videoUrls[videoIndex];

                  return Pressable(
                    onTap: () {
                      Navigator.pushNamed(
                          context, RoutePath.mediaGalleryScreen,
                          arguments: {
                            "mediaUrls": [videoUrl],
                            "initialIndex": 0,
                            "type": "video",
                          });
                    },
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        VideoThumbnail(
                          source: videoUrl,
                          fit: BoxFit.cover,
                        ),
                        Container(
                          decoration: const BoxDecoration(
                            color: Colors.black45,
                            shape: BoxShape.circle,
                          ),
                          padding: const EdgeInsets.all(16),
                          child: const Icon(Icons.play_arrow_rounded,
                              color: Colors.white, size: 50),
                        )
                      ],
                    ),
                  );
                }

                return Pressable(
                  onTap: () {
                    Navigator.pushNamed(
                        context, RoutePath.mediaGalleryScreen,
                        arguments: {
                          "mediaUrls": item.images,
                          "initialIndex": index,
                          "type": "jpg",
                        });
                  },
                  child: CachedNetworkImage(
                    imageUrl: item.images[index],
                    fit: BoxFit.cover,
                    placeholder: (context, url) => const Center(
                        child: CupertinoActivityIndicator()),
                    errorWidget: (context, url, error) => const Icon(
                        FontAwesomeIcons.triangleExclamation),
                  ),
                );
              },
            ),
          ),
          if (totalCount > 1)
            SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(left: 12, bottom: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  // Images
                  ...item.images.asMap().entries.map((entry) {
                    final bool isSelected =
                        entry.key == provider.selectedImageIndex;
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: PressableSplashLess(
                        onTap: () {
                          // Tapping thumbnail updates provider -> triggers didUpdateWidget -> animates PageView
                          provider.selectImage(entry.key);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 50,
                          height: 50 * 1.25,
                          decoration: BoxDecoration(
                              color: Colors.white,
                              border: isSelected
                                  ? Border.all(
                                  color: secondaryColor,
                                  width: 2.5)
                                  : Border.all(color: Colors.white, width: 2),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withAlpha(26),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2))
                              ]),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CachedNetworkImage(
                              imageUrl: entry.value,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                  // Videos
                  ...item.videoUrls.asMap().entries.map((entry) {
                    final int globalIndex = imageCount + entry.key;
                    final bool isSelected =
                        globalIndex == provider.selectedImageIndex;
                    return Padding(
                      padding: const EdgeInsets.only(right: 12),
                      child: PressableSplashLess(
                        onTap: () {
                          provider.selectImage(globalIndex);
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 50,
                          height: 50 * 1.25,
                          decoration: BoxDecoration(
                              color: Colors.black12,
                              border: isSelected
                                  ? Border.all(
                                  color: secondaryColor,
                                  width: 2.5)
                                  : Border.all(color: Colors.white, width: 2),
                              borderRadius: BorderRadius.circular(12),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withAlpha(26),
                                    blurRadius: 4,
                                    offset: const Offset(0, 2))
                              ]),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Stack(
                              alignment: Alignment.center,
                              children: [
                                VideoThumbnail(
                                    source: entry.value, fit: BoxFit.cover),
                                const Icon(Icons.play_circle_fill,
                                    color: Colors.white70, size: 20),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
        ],
      ),
    );
  }
}