import 'package:cached_network_image/cached_network_image.dart';
import 'package:flax/features/store/provider/store_screen_provider.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/models/store_model.dart';
import 'package:flax/routes/routesPath.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/loader.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

class StoreScreen extends StatelessWidget {
  final String storeId;

  const StoreScreen({super.key, required this.storeId});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => StoreScreenProvider(storeId),
      child: Scaffold(
        backgroundColor: primaryScaffoldColor,
        body: Consumer<StoreScreenProvider>(
          builder: (context, provider, child) {
            if (provider.isLoading) {
              return const Center(child: Loader());
            } 

            if (provider.errorMessage != null || provider.store == null) {
              return _buildErrorState(context, provider.errorMessage ?? "Store not found");
            }

            return CustomScrollView(
              physics: const BouncingScrollPhysics(),
              slivers: [
                _buildAppBar(context, provider.store!),
                SliverList(
                  delegate: SliverChildListDelegate([
                    _buildHeader(context, provider.store!),

                    _buildShowcaseSection(context, provider.store!),
                    const SizedBox(height: 16),
                    _buildInfoCards(context, provider.store!),
                    const SizedBox(height: 16),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Text(
                        "Products",
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ]),
                ),
                _buildProductList(context, provider),
                _buildLoadMoreButton(context, provider),
                SliverToBoxAdapter(
                  child: _buildFooterDetails(context, provider.store!),
                ),
                const SliverToBoxAdapter(child: SafeArea(child: SizedBox(height: 16))),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildProductList(BuildContext context, StoreScreenProvider provider) {
    if (provider.isLoadingItems) {
      return const SliverToBoxAdapter(
          child: Padding(padding: EdgeInsets.all(16.0), child: Center(child: Loader())));
    }

    if (provider.items.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Icon(FontAwesomeIcons.boxOpen, size: 40, color: Colors.grey.shade300),
              const SizedBox(height: 12),
              Text("No products listed yet.", style: TextStyle(color: Colors.grey.shade500)),
            ],
          ),
        ),
      );
    }

    final int rowCount = (provider.items.length / 2).ceil();

    return SliverList(
      delegate: SliverChildBuilderDelegate(
            (context, index) {
          final int firstIndex = index * 2;
          final int secondIndex = firstIndex + 1;

          final item1 = provider.items[firstIndex];
          final item2 = (secondIndex < provider.items.length) ? provider.items[secondIndex] : null;

          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0,vertical: 8 ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: ProductCardPublic(item: item1)),
                const SizedBox(width: 16),
                Expanded(
                  child: item2 != null
                      ? ProductCardPublic(item: item2)
                      : const SizedBox.shrink(),
                ),
              ],
            )
          );
        },
        childCount: rowCount,
      ),
    );
  }

  Widget _buildErrorState(BuildContext context, String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(FontAwesomeIcons.storeSlash, size: 60, color: Colors.grey.shade400),
          const SizedBox(height: 16),
          Text(message, style: const TextStyle(fontSize: 16, color: Colors.grey)),
          const SizedBox(height: 16),
          FlaxButton(
            onPressed: () => Navigator.pop(context),
            variant: ButtonVariant.neutral,
            child: const Text("Go Back"),
          )
        ],
      ),
    );
  }

  SliverAppBar _buildAppBar(BuildContext context, StoreModel store) {
    return SliverAppBar(
      expandedHeight: MediaQuery.sizeOf(context).width/3,
      floating: false,
      pinned: true,
      backgroundColor: primaryScaffoldColor,
      leading: _buildCircleBtn(icon: FontAwesomeIcons.chevronLeft, onTap: () {
        Navigator.pop(context);
      }),
      flexibleSpace: FlexibleSpaceBar(
        background: store.coverImageUrl.isNotEmpty
            ? CachedNetworkImage(
          imageUrl: store.coverImageUrl,
          fit: BoxFit.cover,
          placeholder: (context, url) => Container(color: Colors.grey.shade200),
          errorWidget: (context, url, error) => Container(color: Colors.grey.shade200),
        )
            : Container(
          color: primaryColor.withOpacity(0.1),
          child: const Center(child: Icon(FontAwesomeIcons.store, size: 50, color: Colors.white)),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, StoreModel store) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 8,),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: primaryScaffoldColor, width: 4),
                ),
                child: CircleAvatar(
                  radius: 40,
                  backgroundColor: Colors.white,
                  backgroundImage: store.logoUrl.isNotEmpty ? CachedNetworkImageProvider(store.logoUrl) : null,
                  child: store.logoUrl.isEmpty
                      ? Text(store.storeName.substring(0, 1).toUpperCase(),
                      style: const TextStyle(fontSize: 30, fontWeight: FontWeight.bold, color: primaryColor))
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 4.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        children: [
                          if (store.verificationStatus == 'verified')
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(color: Colors.green.shade200),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(FontAwesomeIcons.solidCircleCheck, size: 10, color: Colors.green.shade700),
                                  const SizedBox(width: 4),
                                  Text("Verified",
                                      style: TextStyle(
                                          fontSize: 10, fontWeight: FontWeight.bold, color: Colors.green.shade700)),
                                ],
                              ),
                            ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.blue.shade50,
                              borderRadius: BorderRadius.circular(4),
                              border: Border.all(color: Colors.blue.shade200),
                            ),
                            child: Text(store.businessInfo.businessType,
                                style: TextStyle(
                                    fontSize: 10, fontWeight: FontWeight.bold, color: Colors.blue.shade700)),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16,),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                store.storeName,
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryDarkColor),
              ),
              if (store.slogan.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 4.0),
                  child: Text(
                    store.slogan,
                    style: const TextStyle(fontSize: 14, fontStyle: FontStyle.italic, color: primaryGreyColor),
                  ),
                ),
              const SizedBox(height: 16),
              if (store.description.isNotEmpty)...[
                Text(
                  store.description,
                  style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.5),
                ),
                const SizedBox(height: 16),
              ]
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildShowcaseSection(BuildContext context, StoreModel store) {
    if (store.showcaseImages.isEmpty) return const SizedBox.shrink();

    return Container(
      height: 220,
      width: MediaQuery.sizeOf(context).width,
      margin: const EdgeInsets.symmetric(horizontal: 16),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(12), color: primaryWidgetColor),
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: store.showcaseImages.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(right: 0),
            child: ClipRRect(
              child: AspectRatio(
                aspectRatio: 4 / 5,
                child: CachedNetworkImage(
                  imageUrl: store.showcaseImages[index],
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(color: Colors.grey.shade200),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoCards(BuildContext context, StoreModel store) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Row(
        children: [
          Expanded(
            child: _buildInfoCardItem(
              icon: FontAwesomeIcons.solidStar,
              label: "Rating",
              value: store.ratingCount > 0 ? "${store.averageRating.toStringAsFixed(1)} (${store.ratingCount})" : "No Rating Yet",
              color: Colors.amber,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildInfoCardItem(
              icon: FontAwesomeIcons.locationDot,
              label: store.address.country,
              value: store.address.city,
              color: Colors.redAccent,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildInfoCardItem(
              icon: FontAwesomeIcons.calendarCheck,
              label: "Joined",
              value: DateTime.fromMillisecondsSinceEpoch(store.createdAt).year.toString(),
              color: Colors.blueAccent,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCardItem({required IconData icon, required String label, required String value, required Color color}) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(height: 8),
          Text(value,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          Text(label, style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
        ],
      ),
    );
  }

  Widget _buildLoadMoreButton(BuildContext context, StoreScreenProvider provider) {
    if (!provider.hasMore || provider.items.isEmpty) {
      return const SliverToBoxAdapter(child: SizedBox.shrink());
    }

    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Center(
          child: provider.isLoadingMore
              ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2))
              : FlaxButton(
            onPressed: () => provider.loadMoreItems(),
            variant: ButtonVariant.themed,
            type: ButtonType.outlined,
            size: ButtonSize.small,
            child: const Text("View More Products"),
          ),
        ),
      ),
    );
  }

  Widget _buildFooterDetails(BuildContext context, StoreModel store) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8,horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("Store Policies & Details", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const Divider(height: 24),
          _buildPolicyRow(FontAwesomeIcons.truck, "Shipping Policy",
              store.settings.shippingPolicy.isNotEmpty ? store.settings.shippingPolicy : "Standard shipping applies."),
          const SizedBox(height: 16,),
          _buildPolicyRow(
              FontAwesomeIcons.rightLeft, "Returns", store.settings.acceptReturns ? "Returns Accepted" : "No Returns"),
          const SizedBox(height: 16,),
          _buildPolicyRow(FontAwesomeIcons.screwdriverWrench, "Custom Orders",
              store.settings.acceptCustomOrders ? "Accepts Custom Orders" : "Standard Orders Only"),
          const SizedBox(height: 16,),
          _buildPolicyRow(FontAwesomeIcons.box, "Min Order Qty", "${store.settings.defaultMinQuantityPerOrder} Units"),
          if (store.socialLinks != null) ...[
            if (store.socialLinks!.facebook != "" || store.socialLinks!.instagram != "" || store.socialLinks!.linkedin != "" || store.socialLinks!.whatsapp != "" || store.socialLinks!.x != "" )...[
              const SizedBox(height: 16,),
              const Divider(height: 24),
              Center(child: _buildSocialLinks(context, store.socialLinks!)),
            ]
          ]
        ],
      ),
    );
  }

  Widget _buildPolicyRow(IconData icon, String title, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: primaryColor),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
              const SizedBox(height: 2),
              Text(value, style: TextStyle(color: Colors.grey.shade600, fontSize: 13)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSocialLinks(BuildContext context, SocialLinks links) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (links.instagram.isNotEmpty) _buildSocialIcon(FontAwesomeIcons.instagram, links.instagram),
        if (links.facebook.isNotEmpty) _buildSocialIcon(FontAwesomeIcons.facebook, links.facebook),
        if (links.whatsapp.isNotEmpty) _buildSocialIcon(FontAwesomeIcons.whatsapp, "https://wa.me/${links.whatsapp}"),
        if (links.linkedin.isNotEmpty) _buildSocialIcon(FontAwesomeIcons.linkedin, links.linkedin),
        if (links.x.isNotEmpty) _buildSocialIcon(FontAwesomeIcons.xTwitter, links.x),
        if (links.instagram.isEmpty && links.facebook.isEmpty && links.whatsapp.isEmpty)
          const Text("No social links added", style: TextStyle(color: Colors.grey, fontSize: 12)),
      ],
    );
  }

  Widget _buildSocialIcon(IconData icon, String url) {
    return IconButton(
      icon: Icon(icon, color: Colors.grey.shade700, size: 20),
      onPressed: () async {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
      },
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
          child: Center(child: Icon(icon, color: primaryDarkColor),),
        )
    );
  }
}

class ProductCardPublic extends StatelessWidget {
  final ItemModel item;
  const ProductCardPublic({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final double imageWidth = (MediaQuery.sizeOf(context).width/2 ) - 24;
    final double imageHeight = imageWidth * 1.25;

    return Container(
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade100,
              blurRadius: 4,
              offset: const Offset(0, 2),
            )
          ]
      ),
      clipBehavior: Clip.antiAlias,
      child: Pressable(
        onTap: () {
          Navigator.pushNamed(
            context,
            RoutePath.itemScreen,
            arguments: {'item': item},
          );
        },
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: imageWidth,
              height: imageHeight,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  item.images.isNotEmpty
                      ? CachedNetworkImage(
                    imageUrl: item.images.first,
                    fit: BoxFit.cover,
                    width: imageWidth,
                    height: imageHeight,
                    placeholder: (_, __) => Container(color: primaryWidgetColor),
                    errorWidget: (_, __, ___) =>
                    const Center(child: Icon(FontAwesomeIcons.triangleExclamation)),
                  )
                      : Container(
                    color: Colors.grey.shade100,
                    child: const Icon(FontAwesomeIcons.image, color: Colors.grey),
                  ),
                  if (item.discountedPrice != null)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(4)),
                        child: const Text("OFFER",
                            style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ),
                    )
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(item.name,
                      maxLines: 1,
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 4),
                  Text(item.brand.isNotEmpty ? item.brand : "Generic",
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade500)),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(FontAwesomeIcons.rupeeSign, size: 12),
                      Text((item.discountedPrice ?? item.basePrice).toStringAsFixed(0),
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}