import 'package:flax/features/home/provider/home_provider.dart';
import 'package:flax/features/store/provider/store_tab_provider.dart';
import 'package:flax/features/store/store_setup_screen.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/models/store_model.dart';
import 'package:flax/routes/routesPath.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/utils/utils.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:flax/core/data/store_provider.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/widgets/loader.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flax/widgets/pop_ups.dart';
import 'package:flax/widgets/text_fields.dart';

class StoreTab extends StatelessWidget {
  const StoreTab({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => StoreTabProvider(
        Provider.of<StoreProvider>(context, listen: false),
      ),
      child: Scaffold(
        backgroundColor: primaryScaffoldColor,
        body: Consumer<StoreProvider>(
          builder: (context, storeProvider, child) {
            if (storeProvider.isLoading) {
              return const Center(child: Loader());
            }

            if (storeProvider.store == null) {
              return _buildNoStoreUI(context);
            }

            return Consumer<StoreTabProvider>(
              builder: (context, screenProvider, child) {
                return Stack(
                  children: [
                    CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        _buildAppBar(context, screenProvider),
                        SliverList(
                          delegate: SliverChildListDelegate(
                            [
                              const SizedBox(height: 16),
                              _buildHeader(context, screenProvider),
                              const SizedBox(height: 16),
                              _buildStatsSection(context, screenProvider),
                              const SizedBox(height: 16),
                              _buildShowcaseSection(context, screenProvider),
                              const SizedBox(height: 16),
                              _buildPublishedItems(context, screenProvider),
                              _buildDetailsSection(context, screenProvider),
                              const SizedBox(height: 128),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (screenProvider.isUploading)
                      const Opacity(
                        opacity: 0.4,
                        child: ModalBarrier(dismissible: false, color: Colors.black),
                      ),
                    if (screenProvider.isUploading)
                      const Center(child: Loader()),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }

  Widget _buildNoStoreUI(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(FontAwesomeIcons.store, size: 80, color: Colors.grey.shade400),
            const SizedBox(height: 20),
            const Text(
              "You haven't set up your store yet.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryDarkColor),
            ),
            const SizedBox(height: 12),
            Text(
              "Create your storefront to start selling your products to a wider audience.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 32),
            FlaxButton(
              icon: const Icon(FontAwesomeIcons.plus),
              style: ElevatedButton.styleFrom(
                foregroundColor: Colors.white,
                backgroundColor: primaryColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              ),
              variant: ButtonVariant.themed,
              onPressed: () {
                Navigator.pushNamed(context, RoutePath.storeSetup);
              },
              child: const Text("Create Your Store"),
            ),
          ],
        ),
      ),
    );
  }

  void _showCoverActions(BuildContext context, StoreTabProvider provider) {
    imageActionPopUp(
      context,
      title: "Change Cover Photo",
      hintText: "Upload a 16:9 image for the best fit.",
      allowRemove: provider.store.coverImageUrl.isNotEmpty,
      onReplace: () => provider.pickCoverImage(),
      onRemove: () {
        confirmationPopUp(
          context,
          title: "Remove Cover Photo?",
          body: "Are you sure you want to remove your store's cover photo? This action cannot be undone.",
          proceed: () => provider.removeCoverImage(),
        );
      },
    );
  }

  SliverAppBar _buildAppBar(BuildContext context, StoreTabProvider provider) {
    final store = provider.store;
    final isUploading = provider.isUploading;

    final coverAreaOnTap = isUploading
        ? null
        : store.coverImageUrl.isEmpty
            ? () => provider.pickCoverImage()
            : () => _showCoverActions(context, provider);

    final editButtonOnPressed = isUploading
        ? null
        : store.coverImageUrl.isEmpty
            ? () => provider.pickCoverImage()
            : () => _showCoverActions(context, provider);

    return SliverAppBar(
      expandedHeight: MediaQuery.sizeOf(context).width/3,
      floating: false,
      pinned: false,
      backgroundColor: primaryScaffoldColor,
      scrolledUnderElevation: 0,
      stretch: false,
      elevation: 0,
      flexibleSpace: FlexibleSpaceBar(
        background: Stack(
          fit: StackFit.expand,
          children: [
            store.coverImageUrl.isEmpty
                ? Pressable(
                    onTap: coverAreaOnTap,
                    child: Container(
                      color: Colors.grey.shade200,
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(FontAwesomeIcons.image, size: 40, color: Colors.grey.shade400),
                            const SizedBox(height: 8),
                            Text("Add Cover Photo", style: TextStyle(color: Colors.grey.shade600)),
                          ],
                        ),
                      ),
                    ),
                  )
                : Pressable(
                    onTap: coverAreaOnTap,
                    child: CachedNetworkImage(
                      height: MediaQuery.sizeOf(context).width/3,
                      imageUrl: store.coverImageUrl,
                      fit: BoxFit.cover,
                      placeholder: (context, url) => Container(color: primaryWidgetColor),
                      errorWidget: (context, url, error) => const Icon(FontAwesomeIcons.triangleExclamation),
                    ),
                  ),
            Positioned(
              top: 50,
              right: 16,
              child: FlaxButton(
                size: ButtonSize.small,
                icon: const Icon(FontAwesomeIcons.camera,size: 14, ),
                onPressed: editButtonOnPressed,
                variant: ButtonVariant.neutral,
                child: const Text("Edit Cover"),)
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusChip(BuildContext context, StoreTabProvider provider) {
    final status = provider.store.verificationStatus.toLowerCase();

    Color bgColor;
    Color textColor;
    String label;
    IconData icon;

    // Configure the visual style
    switch (status) {
      case 'verified':
        bgColor = Colors.green.shade100;
        textColor = Colors.green.shade800;
        label = "Verified";
        icon = FontAwesomeIcons.solidCircleCheck;
        break;
      case 'reviewing':
        bgColor = Colors.blue.shade100;
        textColor = Colors.blue.shade800;
        label = "Under Review";
        icon = FontAwesomeIcons.hourglassHalf;
        break;
      case 'suspended':
        bgColor = Colors.red.shade100;
        textColor = Colors.red.shade800;
        label = "Suspended";
        icon = FontAwesomeIcons.gavel;
        break;
      case 'rejected':
        bgColor = Colors.red.shade100;
        textColor = Colors.red.shade800;
        label = "Rejected - Tap to Retry";
        icon = FontAwesomeIcons.circleExclamation;
        break;
      default:
        bgColor = Colors.orange.shade100;
        textColor = Colors.orange.shade800;
        label = "Unverified - Tap to Verify";
        icon = FontAwesomeIcons.circleInfo;
    }

    return Pressable(
      onTap: provider.isUploading ? null : () => _handleStatusTap(context, provider, status),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: textColor.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: textColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(color: textColor, fontWeight: FontWeight.bold, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _handleStatusTap(BuildContext context, StoreTabProvider provider, String status) {
    switch (status) {
      case 'verified':
        infoPopUp(context, "Store Verified",
            "Your store is fully verified. You have the trusted badge and full access to all selling features.");
        break;

      case 'reviewing':
        infoPopUp(context, "Under Review",
            "Your verification request has been received and is currently being reviewed by our team. This usually takes 24-48 hours.");
        break;

      case 'suspended':
        warningPopUp(context, "Account Suspended",
            "Your store has been suspended due to policy violations. Please check your email or contact support for resolution.");
        break;

      case 'rejected':
      default:
        _showVerificationDialog(context, provider, status);
        break;
    }
  }

  void _showVerificationDialog(BuildContext context, StoreTabProvider provider, String currentStatus) {
    confirmationPopUp(
      context,
      title: "Request Verification",
      body: currentStatus == 'rejected'
          ? "Your previous verification was rejected. Please ensure all store details (Legal Name, Address, GST) are accurate before trying again."
          : "Would you like to submit your store for verification? Our team will review your business details.",
      proceed: () => provider.requestVerification(context),
    );
  }

  void _showLogoActions(BuildContext context, StoreTabProvider provider) {
    imageActionPopUp(
      context,
      title: "Change Store Logo",
      hintText: "Upload a 1:1 (square) image for the best fit.",
      allowRemove: provider.store.logoUrl.isNotEmpty,
      onReplace: () => provider.pickLogoImage(),
      onRemove: () {
        confirmationPopUp(
          context,
          title: "Remove Store Logo?",
          body: "Are you sure you want to remove your store's logo? This action cannot be undone.",
          proceed: () => provider.removeLogoImage(),
        );
      },
    );
  }

  void _showEditStoreSheet(BuildContext context, StoreTabProvider provider) {
    provider.removeFocus();
    provider.initEditControllers();
    final businessTypes = ['Manufacturer', 'Wholesaler', 'Retailer'];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return ChangeNotifierProvider.value(
          value: provider,
          child: Padding(
            padding: EdgeInsets.only(bottom: MediaQuery.of(sheetContext).viewInsets.bottom),
            child: Container(
                decoration:
                    const BoxDecoration(color: Colors.white, borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
                constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.85),
                child: SafeArea(child: Stack(
                  children: [
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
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
                                  const Text("Edit Store Details",
                                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                  TextButton(
                                    onPressed: () => Navigator.pop(sheetContext),
                                    child: const Text("Close", style: TextStyle(color: Colors.black)),
                                  )
                                ],
                              ),
                            ],
                          ),
                        ),
                        const Divider(height: 1),
                        Flexible(
                          child: Consumer<StoreTabProvider>(builder: (context, provider, child) {
                            return SingleChildScrollView(
                              padding: const EdgeInsets.all(16),
                              physics: const BouncingScrollPhysics(),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // --- Identity ---
                                  const Text("Identity & Branding",
                                      style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor)),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.storeNameController,
                                      title: "Store Name*",
                                      focusNode: provider.storeNameFocusNode),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.legalNameController,
                                      title: "Legal Name*",
                                      focusNode: provider.legalNameFocusNode),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.sloganController,
                                      title: "Slogan / Tagline",
                                      focusNode: provider.sloganFocusNode),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.descriptionController,
                                      title: "Description",
                                      focusNode: provider.descriptionFocusNode,
                                      maxLines: 3),
                                  const SizedBox(height: 20),

                                  // --- Contact Details ---
                                  const Text("Contact Details",
                                      style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor)),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.primaryEmailController,
                                      title: "Primary Email*",
                                      focusNode: provider.primaryEmailFocusNode),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.primaryPhoneController,
                                      title: "Primary Phone",
                                      focusNode: provider.primaryPhoneFocusNode,
                                      onlyNum: true),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.websiteController,
                                      title: "Website URL",
                                      focusNode: provider.websiteFocusNode),
                                  const SizedBox(height: 20),

                                  // --- Business Info & Address ---
                                  const Text("Business Info & Address",
                                      style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor)),
                                  const SizedBox(height: 12),
                                  DropDownTextField(
                                      controller: provider.businessTypeController,
                                      title: "Business Type",
                                      focusNode: provider.businessTypeFocusNode,
                                      options: businessTypes),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.yearEstablishedController,
                                      title: "Year Established",
                                      focusNode: provider.yearEstablishedFocusNode,
                                      onlyNum: true),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.gstNumberController,
                                      title: "GST Number",
                                      focusNode: provider.gstNumberFocusNode),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.panNumberController,
                                      title: "PAN Number",
                                      focusNode: provider.panNumberFocusNode),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.addressStreetController,
                                      title: "Street Address",
                                      focusNode: provider.addressStreetFocusNode,
                                      maxLines: 2),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.addressCityController,
                                      title: "City",
                                      focusNode: provider.addressCityFocusNode),
                                  const SizedBox(height: 12),
                                  DropDownTextField(
                                      controller: provider.addressStateController,
                                      title: "State",
                                      focusNode: provider.addressStateFocusNode,
                                      options: states),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.addressZipCodeController,
                                      title: "Zip Code",
                                      focusNode: provider.addressZipCodeFocusNode,
                                      onlyNum: true),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.addressCountryController,
                                      title: "Country",
                                      focusNode: provider.addressCountryFocusNode),

                                  // --- Store Policies ---
                                  const Text("Store Policies",
                                      style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor)),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.minOrderQtyController,
                                      title: "Minimum Order Quantity",
                                      focusNode: provider.minOrderQtyFocusNode,
                                      onlyNum: true),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.shippingPolicyController,
                                      title: "Shipping Policy",
                                      focusNode: provider.shippingPolicyFocusNode,
                                      maxLines: 3),
                                  SwitchListTile(
                                    title: const Text("Accept Custom Orders"),
                                    value: provider.acceptCustomOrders,
                                    onChanged: (val) => provider.toggleAcceptCustomOrders(val),
                                    activeColor: primaryColor,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  SwitchListTile(
                                    title: const Text("Accept Returns"),
                                    value: provider.acceptReturns,
                                    onChanged: (val) => provider.toggleAcceptReturns(val),
                                    activeColor: primaryColor,
                                    contentPadding: EdgeInsets.zero,
                                  ),
                                  const SizedBox(height: 20),

                                  // --- Social Links ---
                                  const Text("Social Links",
                                      style: TextStyle(fontWeight: FontWeight.bold, color: primaryColor)),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.instagramController,
                                      title: "Instagram",
                                      focusNode: provider.instagramFocusNode),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.facebookController,
                                      title: "Facebook",
                                      focusNode: provider.facebookFocusNode),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.linkedinController,
                                      title: "LinkedIn",
                                      focusNode: provider.linkedinFocusNode),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.whatsappController,
                                      title: "WhatsApp",
                                      focusNode: provider.whatsappFocusNode),
                                  const SizedBox(height: 12),
                                  TextFieldForm(
                                      controller: provider.xController,
                                      title: "X (Twitter)",
                                      focusNode: provider.xFocusNode),
                                  const SizedBox(height: 24),
                                ],
                              ),
                            );
                          }),
                        ),

                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: FlaxButton(
                              onPressed: provider.isUploading ? null : () => provider.updateStoreDetails(sheetContext),
                              variant: ButtonVariant.themed,
                              child: provider.isUploading
                                  ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                                  : const Text("Save Changes", style: TextStyle(color: Colors.white))),
                        ),
                      ],
                    ),
                    if (provider.isUploading) const Loader()
                  ],
                ))),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, StoreTabProvider provider) {
    final store = provider.store;
    final isUploading = provider.isUploading;

    final logoOnTap = isUploading
        ? null
        : store.logoUrl.isEmpty
            ? () => provider.pickLogoImage()
            : () => _showLogoActions(context, provider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                decoration: const BoxDecoration(shape: BoxShape.circle),
                clipBehavior: Clip.antiAlias,
                child: Pressable(
                    onTap: logoOnTap,
                    child: CircleAvatar(
                      radius: 40,
                      backgroundColor: Colors.grey.shade300,
                      backgroundImage: store.logoUrl.isNotEmpty ? CachedNetworkImageProvider(store.logoUrl) : null,
                      child: store.logoUrl.isEmpty ? const Icon(FontAwesomeIcons.image, size: 30, color: Colors.white70) : null,
                    )),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      store.storeName,
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: primaryDarkColor),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      store.legalName,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500, color: primaryGreyColor),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                       Expanded(child: Wrap(
                         spacing: 8,
                         runSpacing: 8,
                         alignment: WrapAlignment.end,
                         children: [
                           FlaxButton(
                               onPressed: isUploading ? null : () => Navigator.pushNamed(context, RoutePath.storeScreen,arguments: {"storeId": store.id} ),
                               size: ButtonSize.nano,
                               icon: const Icon(FontAwesomeIcons.penToSquare),
                               variant: ButtonVariant.neutral,
                               type: ButtonType.outlined,
                               child: const Text("See Public View")),
                           FlaxButton(
                               onPressed: isUploading ? null : () => _showEditStoreSheet(context, provider),
                               size: ButtonSize.nano,
                               icon: const Icon(FontAwesomeIcons.penToSquare),
                               variant: ButtonVariant.neutral,
                               type: ButtonType.outlined,
                               child: const Text("Edit")),
                         ],
                       ))
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildStatusChip(context, provider),
          const SizedBox(height: 16),
          Text(
            store.description,
            style: TextStyle(fontSize: 14, color: Colors.grey.shade700, height: 1.5),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsSection(BuildContext context, StoreTabProvider provider) {
    final store = provider.store;
    final stats = store.stats;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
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
                      Expanded(
                        child: _buildStatItem("Rating", store.averageRating.toStringAsFixed(1), FontAwesomeIcons.solidStar),
                      ),
                      Expanded(child: _buildStatItem("Total Orders", stats.totalOrders.toString(), FontAwesomeIcons.shoppingBag)),
                    ],
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  Row(
                    children: [
                      Expanded(child: _buildStatItem("Shipped", stats.deliveredOrders.toString(), FontAwesomeIcons.truck)),
                      Expanded(
                          child:
                              _buildStatItem("Revenue", "₹${stats.totalRevenue.toStringAsFixed(0)}", FontAwesomeIcons.rupeeSign)),
                    ],
                  ),
                  const SizedBox(
                    height: 12,
                  ),
                  Row(
                    children: [
                      Expanded(child: _buildStatItem("Products", stats.totalProducts.toString(), FontAwesomeIcons.box)),
                      Expanded(child: _buildStatItem("Views", stats.profileViews.toString(), FontAwesomeIcons.eye)),
                    ],
                  ),
                ],
              ))
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 16, color: secondaryColor),
            const SizedBox(
              width: 6,
            ),
            Text(label, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
          ],
        ),
        const SizedBox(
          height: 6,
        ),
        Text(value, style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.w600, fontSize: 16)),
      ],
    );
  }

  void _showAddShowcaseImagesDialog(BuildContext context, StoreTabProvider provider) {
    guidancePopUp(
      context,
      title: "Add Showcase Images",
      body: "Please select portrait 4:5 (vertical) images for the best look in your showcase.",
      onProceed: () => provider.pickShowcaseImages(),
      proceedText: "Continue",
    );
  }

  Widget _buildShowcaseSection(BuildContext context, StoreTabProvider provider) {
    final isUploading = provider.isUploading;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Showcase Images", style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              FlaxButton(
                onPressed: isUploading ? null : () => _showAddShowcaseImagesDialog(context, provider),
                icon: const Icon(FontAwesomeIcons.plus, size: 18),
                style: OutlinedButton.styleFrom(
                  foregroundColor: primaryColor,
                  side: const BorderSide(color: primaryColor),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                size: ButtonSize.nano,
                variant: ButtonVariant.themed,
                type: ButtonType.outlined,
                child: const Text("Add More Photos"),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 150*1.25,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            physics: const BouncingScrollPhysics(),
            itemCount: provider.store.showcaseImages.length + 1,
            itemBuilder: (context, index) {
              if (index < provider.store.showcaseImages.length) {
                final imageUrl = provider.store.showcaseImages[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Card(
                    clipBehavior: Clip.antiAlias,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    child: SizedBox(
                      width: 150,
                      height: 150*1.25,
                      child: Stack(
                        alignment: AlignmentGeometry.topRight,
                        children: [
                          Positioned.fill(
                            child: CachedNetworkImage(
                              imageUrl: imageUrl,
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: Colors.grey.shade200,
                                child: const Center(child: CircularProgressIndicator()),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: Colors.grey.shade100,
                                child: const Icon(FontAwesomeIcons.triangleExclamation, color: Colors.redAccent),
                              ),
                            ),
                          ),
                          if (!isUploading)
                            Padding(
                              padding: EdgeInsetsGeometry.all(12),
                              child: Pressable(
                                onTap: () {
                                  confirmationPopUp(
                                    context,
                                    title: "Remove Image?",
                                    body: "Are you sure you want to remove this showcase image? This action cannot be undone.",
                                    proceed: () => provider.removeShowcaseImage(imageUrl),
                                  );
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withOpacity(0.6),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(FontAwesomeIcons.xmark, size: 16, color: Colors.white),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              } else {
                if (provider.store.showcaseImages.isEmpty) {
                  return Center(
                    child: Pressable(
                      onTap: isUploading ? null : () => _showAddShowcaseImagesDialog(context, provider),
                      child: Container(
                        width: 120,
                        height: 150,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: primaryColor.withOpacity(0.5)),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(FontAwesomeIcons.images, color: primaryColor),
                            const SizedBox(height: 8),
                            Text("Add Photos", style: TextStyle(fontSize: 12, color: primaryColor)),
                          ],
                        ),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              }
            },
          ),
        ),
      ],
    );
  }

  Widget _buildPublishedItems(BuildContext context, StoreTabProvider provider) {
    final isUploading = provider.isUploading;
    final items = provider.publishedItems;
    final isLoading = provider.isLoadingItems;

    const int maxItemsToShow = 5;
    final displayItems = items.take(maxItemsToShow).toList();
    final bool showViewAll = items.length > maxItemsToShow;

    final homeProvider = Provider.of<HomeProvider>(context, listen: false);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text("Published Items",
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
              ),
              Row(
                children: [
                  if (showViewAll)
                    Padding(
                      padding: const EdgeInsets.only(right: 8.0),
                      child: TextButton(
                        onPressed: () {
                          homeProvider.onChangeTab("Catalog");
                        },
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text("View All",
                            style: TextStyle(
                                decoration: TextDecoration.underline,
                                color: primaryColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                      ),
                    ),
                  FlaxButton(
                    onPressed: isUploading
                        ? null
                        : () {
                              if (provider.store.isVerified) {
                                Navigator.pushNamed(context, RoutePath.categoryOptionsScreen)
                                    .then((_) => provider.refreshItems());
                              } else if (provider.store.verificationStatus == 'reviewing') {
                                infoPopUp(
                                  context,
                                  "Verification Pending",
                                  "Your store is currently under review. You can add products once verification is complete.",
                                );
                              } else {
                                infoPopUp(
                                  context,
                                 "Verification Required",
                                  "Your store is not verified. Please complete your store profile to start adding products.",
                                );
                              }
                          },
                    icon: const Icon(FontAwesomeIcons.plus, size: 16),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryColor,
                      side: const BorderSide(color: primaryColor),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    size: ButtonSize.nano,
                    variant: ButtonVariant.themed,
                    type: ButtonType.outlined,
                    child: const Text("Add New"),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (isLoading)
            const Center(child: Padding(padding: EdgeInsets.all(20), child: Loader()))
          else if (items.isEmpty)
            SizedBox(
                height: 150,
                child: Center(
                  child: Container(
                      margin: const EdgeInsets.only(bottom: 16),
                      width: 120,
                      height: 150,
                      decoration: BoxDecoration(
                        color: primaryWidgetColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: primaryColor.withOpacity(0.5), style: BorderStyle.solid),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Pressable(
                        onTap: isUploading
                            ? null
                            : () {
                                Navigator.pushNamed(context, RoutePath.categoryOptionsScreen)
                                    .then((_) => provider.refreshItems());
                              },
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(FontAwesomeIcons.cartPlus, color: primaryColor),
                            const SizedBox(height: 8),
                            Text("Add First Item", style: TextStyle(fontSize: 12, color: primaryColor)),
                          ],
                        ),
                      )),
                ))
          else
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: displayItems.map((item) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: SizedBox(
                      width: (MediaQuery.of(context).size.width * 0.65),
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
                    ),
                  );
                }).toList(),
              ),
            )
        ],
      ),
    );
  }

  Widget _buildDetailsSection(BuildContext context, StoreTabProvider provider) {
    final store = provider.store;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Store Details", style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: primaryWidgetColor,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: primaryColor.withOpacity(0.1), width: 1.5),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
              child: Column(
                children: [
                  _buildDetailRow(FontAwesomeIcons.envelope, "Support Email", store.primaryEmail),
                  if (store.primaryPhone.isNotEmpty)
                    _buildDetailRow(FontAwesomeIcons.phone, "Support Phone", store.primaryPhone),
                  if (store.website.isNotEmpty) _buildDetailRow(FontAwesomeIcons.globe, "Website", store.website),
                  _buildDetailRow(FontAwesomeIcons.locationDot, "Address",
                      "${store.address.street}, ${store.address.city}, ${store.address.state} - ${store.address.zipCode} - ${store.address.country}"),
                  const Divider(height: 24),
                  _buildDetailRow(FontAwesomeIcons.briefcase, "Business Type", store.businessInfo.businessType),
                  if (store.businessInfo.yearEstablished > 0)
                    _buildDetailRow(
                        FontAwesomeIcons.calendar, "Established In", store.businessInfo.yearEstablished.toString()),
                  if (store.businessInfo.gstNumber.isNotEmpty)
                    _buildDetailRow(FontAwesomeIcons.receipt, "GST Number", store.businessInfo.gstNumber),
                  if (store.businessInfo.panNumber.isNotEmpty)
                    _buildDetailRow(FontAwesomeIcons.idBadge, "PAN Number", store.businessInfo.panNumber),
                  const Divider(height: 24),
                  _buildDetailRow(FontAwesomeIcons.fileContract, "Shipping Policy",
                      store.settings.shippingPolicy.isNotEmpty ? store.settings.shippingPolicy : "Not specified"),
                  _buildDetailRow(FontAwesomeIcons.rightLeft, "Accepts Returns", store.settings.acceptReturns ? "Yes" : "No"),
                  _buildDetailRow(
                      FontAwesomeIcons.screwdriverWrench, "Accepts Custom Orders", store.settings.acceptCustomOrders ? "Yes" : "No"),
                  _buildDetailRow(
                      FontAwesomeIcons.boxOpen, "Min Order Quantity", store.settings.defaultMinQuantityPerOrder.toString()),
                  if(store.socialLinks != null)
                  if (store.socialLinks!.facebook != "" || store.socialLinks!.instagram != "" || store.socialLinks!.linkedin != "" || store.socialLinks!.whatsapp != "" || store.socialLinks!.x != "" ) ...[
                    const Divider(height: 24),
                    _buildSocialLinks(context, store.socialLinks!),
                  ]
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildSocialLinks(BuildContext context, SocialLinks links) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        if (links.instagram.isNotEmpty) _buildSocialIcon(FontAwesomeIcons.instagram, () {}),
        if (links.facebook.isNotEmpty) _buildSocialIcon(FontAwesomeIcons.facebook, () {}),
        if (links.whatsapp.isNotEmpty) _buildSocialIcon(FontAwesomeIcons.whatsapp, () {}),
        if (links.linkedin.isNotEmpty) _buildSocialIcon(FontAwesomeIcons.linkedin, () {}),
        if (links.x.isNotEmpty) _buildSocialIcon(FontAwesomeIcons.xTwitter, () {}),
      ],
    );
  }

  Widget _buildSocialIcon(IconData icon, VoidCallback onPressed) {
    return IconButton(
      icon: Icon(icon, color: primaryColor),
      onPressed: onPressed, // In a real app, this would launch the URL
    );
  }

  Widget _buildDetailRow(IconData icon, String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Icon(icon, size: 16,  color: Colors.grey.shade600),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 2),
                Text(subtitle, style: TextStyle(color: Colors.grey.shade700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProductListTile extends StatelessWidget {
  final ItemModel item;
  final VoidCallback onTap;

  const ProductListTile({super.key, required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    String? discountPercentage;
    if (item.discountedPrice != null && item.basePrice > 0) {
      final double off = ((item.basePrice - item.discountedPrice!) / item.basePrice) * 100;
      discountPercentage = off.toStringAsFixed(0);
    }

    return Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: primaryWidgetColor,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: primaryColor.withOpacity(0.1), width: 1.5),
        ),
        child: Pressable(
            onTap: onTap,
            child: Stack(
              alignment: Alignment.topRight,
              children: [
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AspectRatio(
                          aspectRatio: 4 / 5,
                          child: Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              color: Colors.white,
                              image: item.images.isNotEmpty
                                  ? DecorationImage(
                                image: CachedNetworkImageProvider(item.images.first),
                                fit: BoxFit.cover,
                              )
                                  : null,
                            ),
                            child: item.images.isEmpty
                                ? const Center(child: Icon(FontAwesomeIcons.image, color: Colors.grey, size: 40))
                                : null,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.white,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                item.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: Colors.grey.shade600,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Expanded(
                                    child: Text(
                                      item.brand.isNotEmpty ? item.brand : "Generic",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.black87,
                                        height: 1.2,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          const Icon(FontAwesomeIcons.rupeeSign, size: 11),
                                          Text(
                                            (item.discountedPrice ?? item.basePrice).toStringAsFixed(0),
                                            style: TextStyle(
                                              fontSize: 18,
                                              color: Colors.grey.shade800,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (item.discountedPrice != null)
                                        Padding(
                                          padding: const EdgeInsets.only(top: 4.0),
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.end,
                                            children: [
                                              Text(
                                                "M.R.P: ",
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey.shade500,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              Text(
                                                "₹${item.basePrice.toStringAsFixed(0)}",
                                                style: TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.grey.shade500,
                                                  decoration: TextDecoration.lineThrough,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                              const SizedBox(width: 4),
                                              Text(
                                                "($discountPercentage% off)",
                                                style: const TextStyle(
                                                  fontSize: 10,
                                                  color: Colors.green,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                    ],
                                  )
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                Container(
                    padding: const EdgeInsets.all(12),
                    decoration: const BoxDecoration(
                      color: primaryWidgetColor,
                      borderRadius: BorderRadius.only(bottomLeft: Radius.circular(18)),
                    ),
                    child:   Icon(
                      item.isArchived? FontAwesomeIcons.boxArchive :
                      FontAwesomeIcons.arrowUpRightFromSquare,
                      size: 22,
                      color:item.isArchived? primaryPendingColor :  secondaryColor,
                    )),

              ],
            )));
    }
}