import 'dart:io';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flax/features/items/providers/edit_item_provider.dart';
import 'package:flax/models/item_model.dart';
import 'package:flax/theme/colors.dart';
import 'package:flax/theme/theme.dart';
import 'package:flax/utils/pressable.dart';
import 'package:flax/utils/utils.dart';
import 'package:flax/widgets/buttons/button.dart';
import 'package:flax/widgets/media_widgets.dart';
import 'package:flax/widgets/pop_ups.dart';
import 'package:flax/widgets/text_fields.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';

class EditItemScreen extends StatelessWidget {
  final ItemModel item;

  const EditItemScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    final Color borderColor = Colors.grey.shade300;
    return ChangeNotifierProvider(
      create: (_) => EditItemProvider()..init(item),
      child: Consumer<EditItemProvider>(
        builder: (context, provider, child) {
          return Pressable(
            onTap: provider.unfocusAll,
            child: Scaffold(
              backgroundColor: primaryScaffoldColor,
              appBar: AppBar(
                title: const Text("Edit Listing", style: TextStyle(color: primaryDarkColor, fontWeight: FontWeight.bold)),
                centerTitle: true,
                backgroundColor: Colors.transparent,
                elevation: 0,
                leading: IconButton(
                  icon: const Icon(FontAwesomeIcons.chevronLeft, color: primaryDarkColor),
                  onPressed: () => Navigator.pop(context),
                ),
                flexibleSpace: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [primaryColor.withOpacity(0.5), primaryColor.withOpacity(0.001)],
                    ),
                  ),
                ),
              ),
              bottomNavigationBar: _buildCompletionTracker(context, provider),
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSectionHeader("Product Media", context, "Upload up to 5 images and 2 videos of your product. The first image will be the main thumbnail. We recommend using high-quality images with a 4:5 aspect ratio for the best appearance."),
                    const SizedBox(height: 12),
                    _buildMediaList(context, provider),
                    const SizedBox(height: 24),

                    _buildSectionHeader("Core Details", context, "Provide the essential details about your product. The Product Name is crucial for searches. Brand and Origin help customers make informed decisions. The Description should be a concise summary (up to 200 characters)."),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.nameController,
                      focusNode: provider.nameFocus,
                      fieldError: provider.nameError,
                      onChanged: (_) => provider.clearError('name'),
                      title: "Product Name *",
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFieldForm(
                            controller: provider.brandController,
                            focusNode: provider.brandFocus,
                            title: "Brand",
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFieldForm(
                            controller: provider.originController,
                            focusNode: provider.originFocus,
                            title: "Origin",
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.descController,
                      focusNode: provider.descFocus,
                      title: "Description",
                      hintText: "Keep it concise (max 100 chars). You can add multiple information blocks below for detailed specs.",
                      maxLines: 4,
                      maxLength: 200,
                    ),
                    const SizedBox(height: 24),

                    _buildSectionHeader("Pricing & Inventory", context, "Define your pricing strategy. 'Base Price' is the standard price per unit. 'Sale Price' is an optional, lower price for promotions. 'Total Stock' is automatically calculated if you add product variants. You can also set a 'Minimum Order Quantity' (MOQ) and an estimated 'Dispatch Time'."),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.basePriceController,
                      focusNode: provider.basePriceFocus,
                      fieldError: provider.basePriceError,
                      onChanged: (_) => provider.clearError('price'),
                      title: "Base Price *",
                      prefixIcon: const Icon(FontAwesomeIcons.rupeeSign, size: 16, color: Colors.grey),
                      onlyNum: true,
                    ),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.discountPriceController,
                      focusNode: provider.discountPriceFocus,
                      fieldError: provider.discountPriceError,
                      title: "Sale Price",
                      hintText: "Sale Price Per Piece (Optional)",
                      prefixIcon: const Icon(FontAwesomeIcons.tag, size: 16, color: Colors.grey),
                      onlyNum: true,
                    ),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.stockController,
                      focusNode: provider.stockFocus,
                      title: "Total Stock *",
                      isEditable: provider.savedVariantGroups.isEmpty,
                      onlyNum: true,
                    ),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.skuController,
                      focusNode: provider.skuFocus,
                      title: "SKU",
                      isEditable: false,
                      hintText: "Auto-generated",
                    ),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.moqController,
                      focusNode: provider.moqFocus,
                      title: "Minimum Order Quantity",
                      onlyNum: true,
                    ),
                    const SizedBox(height: 12),
                    TextFieldForm(
                      controller: provider.leadTimeController,
                      focusNode: provider.leadTimeFocus,
                      title: "Dispatch Time",
                      onlyNum: true,
                    ),
                    const SizedBox(height: 24),

                    _buildSectionHeader("Wholesale Tiers", context, "Encourage larger orders by offering wholesale pricing. You can set multiple tiers, for example: buy 10 or more for ₹400 each, buy 50 or more for ₹380 each. This is a great way to attract bulk buyers."),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Expanded(child: TextFieldForm(controller: provider.tierQtyController, focusNode: provider.tierQtyFocus, title: "Min Qty", onlyNum: true)),
                              const SizedBox(width: 12),
                              Expanded(child: TextFieldForm(controller: provider.tierPriceController, focusNode: provider.tierPriceFocus, title: "Unit Price", onlyNum: true)),
                            ],
                          ),
                          const SizedBox(height: 12),
                          FlaxButton(size: ButtonSize.small, variant: ButtonVariant.success, onPressed: () => provider.addTempTier(context), child: const Text("Add Tier")),
                        ],
                      ),
                    ),
                    if (provider.savedTiers.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          children: provider.savedTiers.asMap().entries.map((entry) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                children: [
                                  const Icon(FontAwesomeIcons.layerGroup, size: 16, color: Colors.blue),
                                  const SizedBox(width: 12),
                                  Text("Buy ${entry.value.minQuantity}+", style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const Spacer(),
                                  Text("₹${entry.value.pricePerUnit}", style: TextStyle(color: Colors.green.shade700, fontWeight: FontWeight.bold)),
                                  const SizedBox(width: 12),
                                  Pressable(onTap: () => provider.removeTier(entry.key), child: const Icon(FontAwesomeIcons.xmark, size: 18, color: Colors.red))
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 24),

                    _buildSectionHeader("Product Variants *", context, "Manage the different versions of your product. For apparel, this is typically used for colors and sizes. For each color, you can add multiple sizes and specify the stock available for each specific size. The total stock will be calculated automatically based on your variant inventory."),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(12), color: primaryColor.withOpacity(0.04)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TextFieldForm(
                            controller: provider.variantColorController,
                            focusNode: provider.variantColorFocus,
                            title: "Color Name",
                            fieldError: provider.variantColorError,
                          ),
                          const SizedBox(height: 12,),
                          TextFieldForm(
                            controller: provider.variantHexController,
                            focusNode: provider.variantHexFocus,
                            title: "Hex (Optional)",
                            hintText: "#FFFFFF",
                            fieldError: provider.variantHexError,
                          ),
                          const SizedBox(height: 16),
                          ListView.separated(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: provider.tempSizeRows.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 8),
                            itemBuilder: (ctx, index) {
                              final isLast = index == provider.tempSizeRows.length - 1;
                              return Row(
                                children: [
                                  Expanded(flex: 2, child: TextFieldForm(controller: provider.tempSizeRows[index].size, focusNode: provider.tempSizeRows[index].sizeFocus, hintText: "Size")),
                                  const SizedBox(width: 8),
                                  Expanded(flex: 2, child: TextFieldForm(controller: provider.tempSizeRows[index].qty, focusNode: provider.tempSizeRows[index].qtyFocus, hintText: "Qty", onlyNum: true)),
                                  const SizedBox(width: 8),
                                  Expanded(flex: 3, child: TextFieldForm(controller: provider.tempSizeRows[index].sku, focusNode: provider.tempSizeRows[index].skuFocus, hintText: "SKU")),
                                  IconButton(
                                    icon: Icon(isLast ? FontAwesomeIcons.circlePlus : FontAwesomeIcons.circleMinus, color: isLast ? Colors.blue : Colors.red),
                                    onPressed: () => isLast ? provider.addSizeRow() : provider.removeSizeRow(index),
                                  )
                                ],
                              );
                            },
                          ),
                          const SizedBox(height: 16),
                          Align(alignment: Alignment.centerRight, child: FlaxButton(size: ButtonSize.small, variant: ButtonVariant.success, onPressed: () => provider.addVariantGroup(context), child: const Text("Save Group"))),
                        ],
                      ),
                    ),
                    if (provider.savedVariantGroups.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      const Text("Edit Inventory", style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: provider.savedVariantGroups.length,
                        itemBuilder: (context, index) {
                          final group = provider.savedVariantGroups[index];
                          final sortedSizes = List<Map<String, dynamic>>.from(group.sizes)..sort((a, b) => sortSizes(a['size'], b['size']));

                          Color displayColor;
                          if (group.colorHex != null && group.colorHex!.isNotEmpty) {
                            try {
                              String hex = group.colorHex!.replaceAll('#', '');
                              if (hex.length == 6) hex = 'FF$hex';
                              displayColor = Color(int.parse(hex, radix: 16));
                            } catch (e) {
                              displayColor = Colors.grey.shade300;
                            }
                          } else {
                            displayColor = getColorFromName(group.colorName).color;
                          }

                          return Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(border: Border.all(color: Colors.grey.shade200), borderRadius: BorderRadius.circular(12)),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: primaryScaffoldColor,
                                        shape: BoxShape.rectangle,
                                        borderRadius: const BorderRadius.all(Radius.circular(100)),
                                        border: Border.all(color: Colors.grey.shade400, width: 0.75),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          CircleAvatar(backgroundColor: displayColor, radius: 12,),
                                          const SizedBox(width: 6),
                                          Text(group.colorName, style: const TextStyle(fontWeight: FontWeight.bold)),
                                          if (group.colorHex != null && group.colorHex!.isNotEmpty)
                                            Padding(
                                              padding: const EdgeInsets.only(left: 4.0),
                                              child: Text(group.colorHex!, style: TextStyle(fontSize: 11, color: Colors.grey.shade600)),
                                            ),
                                          const SizedBox(width: 8),
                                        ],
                                      ),
                                    ),
                                    const Spacer(),
                                    Pressable(
                                        onTap: ()=>provider.removeVariantGroup(index),
                                        child: const Icon(FontAwesomeIcons.trash, color: Colors.red, size: 16)
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: sortedSizes.map((s) => Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                    decoration: BoxDecoration(
                                        color: primaryColor.withOpacity(0.08),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: primaryColor.withOpacity(0.2))
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text("${s['size']} (${s['qty']})", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                        const SizedBox(width: 8),
                                        Pressable(
                                            onTap: () => provider.removeSpecificVariant(group.colorName, s['size']),
                                            child: const Icon(FontAwesomeIcons.xmark, size: 12, color: Colors.red)
                                        )
                                      ],
                                    ),
                                  )).toList(),
                                )
                              ],
                            ),
                          );
                        },
                      ),
                    ],

                    const SizedBox(height: 24),
                    _buildSectionHeader("Specifications *", context, "Provide technical or specific details about your product. Use key-value pairs to list specifications like 'Material: Cotton', 'Fit: Slim Fit', or 'Weight: 250g'. This information helps customers understand your product better."),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(border: Border.all(color: borderColor), borderRadius: BorderRadius.circular(12)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Expanded(child: TextFieldForm(controller: provider.specKeyController, focusNode: provider.specKeyFocus, title: "Key")),
                              const SizedBox(width: 12),
                              Expanded(child: TextFieldForm(controller: provider.specValueController, focusNode: provider.specValueFocus, title: "Value")),
                            ],
                          ),
                          const SizedBox(height: 12),
                          FlaxButton(size: ButtonSize.small, variant: ButtonVariant.success, onPressed: provider.addTempSpec, child: const Text("Add Spec")),
                        ],
                      ),
                    ),
                    if (provider.savedSpecs.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          children: provider.savedSpecs.asMap().entries.map((entry) {
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                children: [
                                  Text(entry.value.key, style: const TextStyle(fontWeight: FontWeight.bold)),
                                  const Text(" : "),
                                  Text(entry.value.value),
                                  const Spacer(),
                                  Pressable(onTap: () => provider.removeSpec(entry.key), child: const Icon(FontAwesomeIcons.xmark, size: 18, color: Colors.red))
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 24),

                    _buildSectionHeader("Information *", context, "Add rich content sections to your product page. You can create blocks of information with a title, a detailed description, and an optional image. This is perfect for sections like 'About the Brand', 'Care Instructions', or 'Features'."),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(color: borderColor),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                        Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: TextFieldForm(
                              controller: provider.infoTitleController,
                              focusNode: provider.infoTitleFocus,
                              fieldError: provider.infoTitleError,
                              title: "Title",
                              hintText: "e.g. About the Brand",
                            ),
                          ),
                          const SizedBox(width: 12),
                          PressableSplashLess(
                            onTap: provider.pickInfoImage,
                            child: Column(
                              children: [
                                Container(
                                  width: 45,
                                  height: 45,
                                  decoration: BoxDecoration(
                                      color: Colors.grey.shade100,
                                      border: Border.all(color: Colors.grey.shade300),
                                      borderRadius: BorderRadius.circular(8),
                                      image: provider.tempInfoImage != null
                                          ? DecorationImage(image: FileImage(provider.tempInfoImage!), fit: BoxFit.cover)
                                          : null
                                  ),
                                  child: provider.tempInfoImage == null
                                      ? const Icon(FontAwesomeIcons.image, size: 20, color: Colors.grey)
                                      : null,
                                ),
                                if(provider.tempInfoImage != null)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Pressable(
                                      onTap: provider.clearInfoImage,
                                      child: const Text("Clear", style: TextStyle(fontSize: 10, color: Colors.red)),
                                    ),
                                  )
                              ],
                            ),
                          )
                        ],
                      ),
                          const SizedBox(height: 12),
                          TextFieldForm(
                            controller: provider.infoDescController,
                            focusNode: provider.infoDescFocus,
                            fieldError: provider.infoDescError,
                            title: "Description",
                            hintText: "e.g. Zara is a Spanish apparel retailer...",
                            maxLines: 4,
                          ),
                          const SizedBox(height: 12),
                          FlaxButton(
                            size: ButtonSize.small,
                            variant: ButtonVariant.success,
                            onPressed: provider.addTempInfo,
                            child: const Text("Add Information"),
                          ),
                        ],
                      ),
                    ),
                    if (provider.savedInfos.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 12),
                        child: Column(
                          children: provider.savedInfos.asMap().entries.map((entry) {
                            final info = entry.value;
                            return Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              decoration: BoxDecoration(color: Colors.grey.shade50, borderRadius: BorderRadius.circular(8)),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if(info.existingUrl != null)
                                    Container(
                                      width: 40, height: 40,
                                      margin: const EdgeInsets.only(right: 12),
                                      decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(6),
                                          image: DecorationImage(image: CachedNetworkImageProvider(info.existingUrl!), fit: BoxFit.cover)
                                      ),
                                    )
                                  else if(info.newFile != null)
                                    Container(
                                      width: 40, height: 40,
                                      margin: const EdgeInsets.only(right: 12),
                                      decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(6),
                                          image: DecorationImage(image: FileImage(info.newFile!), fit: BoxFit.cover)
                                      ),
                                    ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(info.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                                        const SizedBox(height: 4),
                                        Text(info.content),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Pressable(
                                    onTap: () => provider.removeInfo(entry.key,context),
                                    child: const Icon(FontAwesomeIcons.xmark, size: 18, color: Colors.red),
                                  )
                                ],
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    const SizedBox(height: 16,),
                    _buildDeleteArchiveRow(  context,  provider),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  void _showAddImagesDialog(BuildContext context, EditItemProvider provider) {
    guidancePopUp(
      context,
      title: "Add Product Photos",
      body: "Please select portrait 4:5 (vertical) images for the best look on your product page.",
      onProceed: () => provider.pickImages(context),
      proceedText: "Continue",
    );
  }

  void _showAddVideoDialog(BuildContext context, EditItemProvider provider) {
    guidancePopUp(
      context,
      title: "Add Product Video",
      body: "Please select a portrait (vertical) video for the best look on your product page.",
      onProceed: () => provider.pickVideo(context),
      proceedText: "Continue",
    );
  }

  Widget _buildCompletionTracker(BuildContext context, EditItemProvider provider) {
    final percentage = (provider.completionPercentage * 100).toInt();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))], border: Border(top: BorderSide(color: Colors.grey.shade200))),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [const Text("Progress", style: TextStyle(fontWeight: FontWeight.bold)), const Spacer(), Text("$percentage%", style: TextStyle(fontWeight: FontWeight.bold, color: percentage == 100 ? primarySuccessColor : primaryColor))]),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: provider.completionPercentage, backgroundColor: Colors.grey.shade200, valueColor: AlwaysStoppedAnimation<Color>(percentage == 100 ? primarySuccessColor : primaryColor), minHeight: 6, borderRadius: BorderRadius.circular(3)),
            if (percentage == 100) ...[
              const SizedBox(height: 16),
              SizedBox(width: double.infinity, child: FlaxButton(isLoading: provider.isLoading, variant: ButtonVariant.success, onPressed: () async {
                bool success = await provider.updateItem(context);
                if (success && context.mounted) Navigator.pop(context);
              }, child: const Text("Update Item", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold))))
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildMediaList(BuildContext context, EditItemProvider provider) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- Add Photo ---
          Pressable(
              onTap: () => _showAddImagesDialog(context, provider),
              child: Container(
                  width: 160,
                  height: 200,
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(12)),
                  child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: const [
                        Icon(FontAwesomeIcons.image, color: Colors.grey),
                        SizedBox(height: 4),
                        Text("Photos",
                            style: TextStyle(fontSize: 10, color: Colors.grey))
                      ]))),
          const SizedBox(width: 12),

          // --- Add Video ---
          if (provider.selectedVideos.length < 2) ...[
            Pressable(
                onTap: () => _showAddVideoDialog(context, provider),
                child: Container(
                    width: 160,
                    height: 200,
                    decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey.shade300),
                        borderRadius: BorderRadius.circular(12)),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Icon(FontAwesomeIcons.video, color: Colors.grey),
                          SizedBox(height: 4),
                          Text("Video",
                              style: TextStyle(fontSize: 10, color: Colors.grey))
                        ]))),
            const SizedBox(width: 12),
          ],

          // --- Images ---
          ...provider.selectedImages.asMap().entries.map((entry) {
            final media = entry.value;
            final index = entry.key;
            ImageProvider? img;
            if (media is String) img = CachedNetworkImageProvider(media);
            if (media is File) img = FileImage(media);

            return Stack(
              children: [
                Container(
                    margin: const EdgeInsets.only(right: 12),
                    width: 160,
                    height: 200,
                    decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                        image: img != null
                            ? DecorationImage(image: img, fit: BoxFit.cover)
                            : null,
                        color: Colors.grey.shade100)),
                Positioned(
                    top: 4,
                    right: 16,
                    child: Pressable(
                        onTap: () => provider.removeImage(index, context),
                        child: const CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.white,
                            child: Icon(FontAwesomeIcons.xmark,
                                size: 16, color: Colors.red)))),
                if (index == 0)
                  Positioned(
                      bottom: 0,
                      left: 0,
                      right: 12,
                      child: Container(
                          height: 20,
                          decoration: BoxDecoration(
                              color: Colors.black.withOpacity(0.6),
                              borderRadius: const BorderRadius.vertical(
                                  bottom: Radius.circular(12))),
                          alignment: Alignment.center,
                          child: const Text("MAIN",
                              style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold))))
              ],
            );
          }),

          // --- Videos ---
          ...provider.selectedVideos.asMap().entries.map((entry) {
            final index = entry.key;
            final videoSource = entry.value;

            final String sourceKey = videoSource is File ? videoSource.path : videoSource.toString();

            return Stack(
              key: ValueKey(sourceKey),
              alignment: Alignment.center,
              children: [
                Container(
                  margin: const EdgeInsets.only(right: 12),
                  width: 160,
                  height: 200,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    color: Colors.black,
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      VideoThumbnail(
                          key: ValueKey(sourceKey),
                          source: videoSource,
                          fit: BoxFit.cover
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.4),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(FontAwesomeIcons.play,
                            color: Colors.white, size: 20),
                      ),
                    ],
                  ),
                ),
                Positioned(
                    top: 4,
                    right: 16,
                    child: Pressable(
                        onTap: () => provider.removeVideo(index, context),
                        child: const CircleAvatar(
                            radius: 12,
                            backgroundColor: Colors.white,
                            child: Icon(FontAwesomeIcons.xmark,
                                size: 16, color: Colors.red)))),
              ],
            );
          }),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, BuildContext context, String infoBody) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [Text(title.toUpperCase(), style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: primaryDarkColor.withOpacity(0.7), letterSpacing: 1.1)), const SizedBox(width: 8), InkWell(onTap: () => infoPopUp(context, title, infoBody), child: Icon(FontAwesomeIcons.circleInfo, size: 16, color: Colors.grey.shade400))]),
        const SizedBox(height: 4),
        Container(width: 40, height: 2, color: secondaryColor.withOpacity(0.5)),
      ],
    );
  }

  Widget _buildDeleteArchiveRow(BuildContext context, EditItemProvider provider) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Pressable(
          onTap: () {
            confirmationPopUp(context, proceed:  () => provider.deleteItem(context), title: "Delete Item",
                body: "Permanently delete this item record?");
          },
          child: Row(children: [
            Icon(FontAwesomeIcons.trash,size: 20, color: primaryErrorColor,),const SizedBox(width: 12,),
            Text("Delete", style: subHeadingWarning.copyWith(fontSize: 16)),
          ],),),
        Pressable(
            onTap: () {
              confirmationPopUp(context, proceed:  ()
               {
                provider.archiveItem(context);
              }, title: provider.item.isArchived ? "Unarchive Item" :"Archive Item", body: provider.item.isArchived ? "Item will be visible again." : "Item will be archived and hidden.");
            },
            child: Row(children: [
              Icon(FontAwesomeIcons.boxArchive, size: 20, color: Colors.blue.shade700,),const SizedBox(width: 12,),
              Text(provider.item.isArchived ? "Unarchive": "Archive", style: subHeadingWarning.copyWith(fontSize: 16,color: Colors.blue.shade700,)),
            ],))
      ],
    );
  }
}



